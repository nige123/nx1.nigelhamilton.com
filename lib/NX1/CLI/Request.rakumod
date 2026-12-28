# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Move::Shelf;
use NX1::Text::Place;
use NX1::Text::Stretch;
use NX1::Words;

#| What the command line asked for: to edit a file (perhaps starting at a
#| line); a move done on a file by name (show, find, replace, undo, or
#| one the person has added); the help, the version, the welcome, an
#| update, the list of moves, the moves served as tools. A command line
#| that makes no sense asks for nothing, and carries the complaint to
#| make about it.
unit class NX1::CLI::Request;

my constant Stretch = NX1::Text::Stretch;

# the words nx1 takes as commands that work on no file, and the moves by
# name that are its own
my constant COMMANDS-ALONE = <help version welcome update moves mcp>;
my constant WALK           = 'walk';     # the command that takes a track's name, and no file
my constant MOVES-BUILT-IN = <show find replace undo track>;
my constant HELP-PAGES     = <moves tracks mcp>;

#| 'edit'; 'show', 'find', 'replace', 'undo', 'track' or 'added' for a move by
#| name; 'walk' to walk a track by its name; 'help', 'help-moves', 'help-tracks',
#| 'help-mcp', 'version', 'welcome', 'update', 'moves', 'mcp'; or
#| 'nothing' when the command made no sense
has Str $.wants = 'edit';

#| the file to edit, or to do a move on; '' for a new buffer
has Str $.path = '';

#| where to start in the file, as a Place; none means the top
has $.place;

#| the move asked for by name, and the lines it is to work on, as a
#| Stretch; none means all of them
has Str $.move = '';
has     $.stretch;

#| the words after the file: what is looked for, for find; the text to
#| go and to come, for replace; an added move's own words
has @.words;

has Bool $.as-json    = False;      # --json: the answer is for a program to read
has Bool $.everywhere = False;      # --all: replace it wherever it is
has Bool $.as-pattern = False;      # --regex: what is looked for is a Raku regex
has Bool $.is-a-try   = False;      # --try: only say what would change
has Str  $.by         = '';         # --by=...: who is making the change
has Str  $.because    = '';         # --because=...: and why
has Str  $.section    = '';         # --section=...: the section to work on, by words on its first line
has Str  $.stamp      = '';         # --stamp=...: only if the file is still as it was read

#| what to tell the person when nothing can be done
has Str $.complaint = '';

#| the request in a command line's arguments
method from (@args) {
    my @words = @args.map({ .Str });
    my $first = @words[0] // '';
    return self.new(wants => 'help')    if @words.elems == 1 and $first eq '--help' | '-h';
    return self.new(wants => 'version') if @words.elems == 1 and $first eq '--version';

    return asked-by-name(@words) if starts-with-a-name(@words);
    return asked-to-edit(@words);
}

# ---------------------------------------------------------------- editing

sub asked-to-edit (@words) {
    my @options = @words.grep({ .starts-with('-') });
    return complaining(phrase('cli.no-such-option', option => @options[0])) if @options.elems;

    my @files = @words.grep({ not names-a-place($_) });
    return complaining(phrase('cli.one-file')) if @files.elems > 1;

    my @places = @words.grep({ names-a-place($_) });
    return NX1::CLI::Request.new(
        path  => (@files[0] // '').Str,
        place => place-named-by(@places),
    );
}

#| does an argument say where to start: +12, or +12,5?
sub names-a-place ($argument --> Bool) {
    return so $argument ~~ /^ '+' \d+ [ ',' \d+ ]? $/;
}

#| the place the last such argument names; no place when there is none
sub place-named-by (@places) {
    return NX1::Text::Place unless @places.elems;
    return NX1::Text::Place.named-by(@places[@places.end].substr(1));
}

# ---------------------------------------------------------------- by name

#| Does a command line start with a name nx1 answers to? One of its own
#| always does. A move the person added does when a file follows it, so
#| that a file of the same name can still be edited.
sub starts-with-a-name (@words --> Bool) {
    my $first = @words[0] // '';
    return True if is-one-of($first, COMMANDS-ALONE) or is-one-of($first, MOVES-BUILT-IN);
    return True if $first eq WALK;
    return False if @words.elems < 2;
    return added-move-named($first).defined;
}

sub asked-by-name (@words) {
    my $name    = @words[0];
    my @after   = @words[1 .. @words.end];
    my @rest    = words-in(@after);
    my %options = options-in(@after);

    return asked-alone($name, @rest, %options) if is-one-of($name, COMMANDS-ALONE);
    return asked-to-walk(@rest, %options) if $name eq WALK;
    return complaining(phrase('cli.needs-a-file', move => $name, usage => usage-of($name))) unless @rest.elems;

    given $name {
        when 'show'    { return asked-to-show(@rest, %options) }
        when 'find'    { return asked-to-find(@rest, %options) }
        when 'replace' { return asked-to-replace(@rest, %options) }
        when 'undo'    { return asked-to-undo(@rest, %options) }
        when 'track'   { return asked-for-the-track(@rest, %options) }
        default        { return asked-for-an-added-move($name, @rest, %options) }
    }
}

#| a command that works on no file: the help (or a page of it), the
#| version, the welcome, an update, the moves
sub asked-alone (Str $name, @rest, %options) {
    return NX1::CLI::Request.new(wants => $name, |%options) unless @rest.elems;
    return complaining(phrase('cli.too-many-words', move => $name, usage => 'nx1 ' ~ $name)) if $name ne 'help';
    return NX1::CLI::Request.new(wants => 'help-' ~ @rest[0]) if is-one-of(@rest[0], HELP-PAGES);
    return complaining(phrase('cli.no-such-page', page => @rest[0]));
}

#| a track is asked for by its name, with words of its own after it
sub asked-to-walk (@rest, %options) {
    return complaining(phrase('cli.walk-needs-a-name')) unless @rest.elems;
    return NX1::CLI::Request.new(
        wants => WALK,
        move  => @rest[0],
        words => @rest[1 .. @rest.end],
        |%options,
    );
}

sub asked-to-find (@rest, %options) {
    return complaining(phrase('cli.find-needs-words')) unless @rest.elems == 2;
    return by-name('find', 'find', @rest[0], %options, words => (@rest[1],));
}

sub asked-to-show (@rest, %options) {
    return complaining(phrase('cli.too-many-words', move => 'show', usage => usage-of('show'))) if @rest.elems > 2;
    return by-name('show', 'show', @rest[0], %options) if @rest.elems == 1;

    my $stretch = Stretch.named-by(@rest[1]);
    return complaining(phrase('cli.no-such-lines', move => 'show', words => @rest[1])) without $stretch;
    return by-name('show', 'show', @rest[0], %options, :$stretch);
}

sub asked-to-replace (@rest, %options) {
    return complaining(phrase('cli.replace-needs-both')) unless @rest.elems == 3;
    return by-name('replace', 'replace', @rest[0], %options, words => @rest[1, 2]);
}

sub asked-to-undo (@rest, %options) {
    return complaining(phrase('cli.too-many-words', move => 'undo', usage => usage-of('undo'))) if @rest.elems > 1;
    return by-name('undo', 'undo', @rest[0], %options);
}

sub asked-for-the-track (@rest, %options) {
    return complaining(phrase('cli.too-many-words', move => 'track', usage => usage-of('track'))) if @rest.elems > 1;
    return by-name('track', 'track', @rest[0], %options);
}

#| A move the person added: the file, then the lines when the next word
#| names some, then the move's own words.
sub asked-for-an-added-move (Str $name, @rest, %options) {
    my $stretch = Stretch.named-by(@rest[1] // '');
    my $skipped = $stretch.defined ?? 2 !! 1;
    my @words   = @rest[$skipped .. @rest.end];
    return by-name('added', $name, @rest[0], %options, :$stretch, :@words);
}

sub by-name (Str $wants, Str $move, Str $path, %options, *%more) {
    return NX1::CLI::Request.new(:$wants, :$move, :$path, |%options, |%more);
}

#| how a move is asked for, to say when it was asked for wrongly
sub usage-of (Str $name --> Str) {
    return phrase('moves.usage.' ~ $name) if has-phrase('moves.usage.' ~ $name);
    return phrase('moves.usage.added', :$name);
}

# ------------------------------------------------- options, and the rest

# nx1's own options for a move by name. Only words before a `--` are
# looked at, so that text which starts with a hyphen can be given after it.
my constant END-OF-OPTIONS = '--';
my constant JSON-OPTION    = '--json';
my constant ALL-OPTION     = '--all';
my constant REGEX-OPTION   = '--regex';
my constant STAMP-OPTION   = '--stamp=';
my constant TRY-OPTION     = '--try';
my constant BY-OPTION      = '--by=';
my constant BECAUSE-OPTION = '--because=';
my constant SECTION-OPTION = '--section=';

# the options that are a word alone, and the ones that carry words after an =
my constant OPTIONS-ALONE    = (JSON-OPTION, ALL-OPTION, REGEX-OPTION, TRY-OPTION);
my constant OPTIONS-CARRYING = (STAMP-OPTION, BY-OPTION, BECAUSE-OPTION, SECTION-OPTION);

sub is-an-option (Str $word --> Bool) {
    return True if is-one-of($word, OPTIONS-ALONE);
    return so OPTIONS-CARRYING.grep({ $word.starts-with($_) });
}

#| the options among some words, as what a request is made with
sub options-in (@words) {
    my @options = before-the-bar(@words).grep({ is-an-option($_) });
    return %(
        as-json    => is-one-of(JSON-OPTION, @options),
        everywhere => is-one-of(ALL-OPTION, @options),
        as-pattern => is-one-of(REGEX-OPTION, @options),
        is-a-try   => is-one-of(TRY-OPTION, @options),
        stamp      => carried-by(STAMP-OPTION, @options),
        by         => carried-by(BY-OPTION, @options),
        because    => carried-by(BECAUSE-OPTION, @options),
        section    => carried-by(SECTION-OPTION, @options),
    );
}

#| the words an option carries after its =; '' when it was not given
sub carried-by (Str $option, @options --> Str) {
    my $given = @options.first({ .starts-with($option) }) // $option;
    return $given.substr($option.chars);
}

#| the words that are not options: those before a `--` that are not, and
#| every word after it
sub words-in (@words) {
    my @plain = before-the-bar(@words).grep({ not is-an-option($_) });
    return (|@plain, |after-the-bar(@words)).Array;
}

sub before-the-bar (@words) {
    my $bar = @words.first({ $_ eq END-OF-OPTIONS }, :k);
    return @words without $bar;
    return @words[0 ..^ $bar];
}

sub after-the-bar (@words) {
    my $bar = @words.first({ $_ eq END-OF-OPTIONS }, :k);
    return () without $bar;
    return @words[$bar ^.. @words.end];
}

sub is-one-of (Str $word, @words --> Bool) {
    return so @words.grep({ $_ eq $word });
}

sub complaining (Str $complaint) {
    return NX1::CLI::Request.new(wants => 'nothing', :$complaint);
}
