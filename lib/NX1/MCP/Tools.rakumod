# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::CLI::Moves;
use NX1::CLI::Receipt;
use NX1::Move::Added;
use NX1::Move::Find;
use NX1::Move::OnAFile;
use NX1::Move::Outcome;
use NX1::Move::Replace;
use NX1::Move::Shelf;
use NX1::Move::Show;
use NX1::Move::Track;
use NX1::Text::Stretch;
use NX1::Words;

#| nx1's moves as tools a program can call: show, find, replace, undo,
#| track, moves, and every move the person has added, each under its own name.
#| A tool says what it takes, and when called answers with the same line
#| of JSON the command line prints with --json. A call that cannot be
#| done answers with the one-line complaint, and changes nothing.
unit module NX1::MCP::Tools;

my constant Stretch = NX1::Text::Stretch;

# nx1's own tools: what each takes, and which of those it cannot do without
my constant BUILT-IN = <show find replace undo track moves>;
my constant TAKES    = %(
    show    => <file lines section>,
    find    => <file sought regex>,
    replace => <file old new all regex section stamp try because>,
    undo    => ('file',),
    track   => ('file',),
    moves   => (),
);
my constant NEEDS    = %(
    show    => ('file',),
    find    => <file sought>,
    replace => <file old new>,
    undo    => ('file',),
    track   => ('file',),
    moves   => (),
);

# what a tool added by the person takes
my constant ADDED-TAKES = <file lines section words stamp try because>;
my constant ADDED-NEEDS = ('file',);

# the kind of thing each is, as JSON Schema names kinds
my constant KIND-OF = %(
    file   => 'string',
    lines  => 'string',
    sought => 'string',
    old    => 'string',
    new    => 'string',
    stamp  => 'string',
    because => 'string',
    section => 'string',
    regex   => 'boolean',
    all     => 'boolean',
    try     => 'boolean',
    words   => 'array',
);

# ---------------------------------------------------------------- offered

#| every tool nx1 offers: its name, what it does, and what it takes
sub tools-offered is export {
    return (
        |BUILT-IN.map({ tool-of($_, phrase('mcp.about.' ~ $_), TAKES{$_}, NEEDS{$_}) }),
        |added-moves().map({ tool-of(.name, about-an-added($_), ADDED-TAKES, ADDED-NEEDS) }),
    ).List;
}

#| is there a tool of this name?
sub has-tool (Str $name --> Bool) is export {
    return True if is-built-in($name);
    return added-move-named($name).defined;
}

sub is-built-in (Str $name --> Bool) {
    return so BUILT-IN.grep({ $_ eq $name });
}

sub tool-of (Str $name, Str $description, @takes, @needs) {
    return %(
        :$name,
        :$description,
        inputSchema => %(
            type       => 'object',
            properties => %( @takes.map({ Pair.new($_, what-is-taken-as($_)) }) ),
            required   => @needs.List,
        ),
    );
}

sub what-is-taken-as (Str $name) {
    my %taken =
        type        => KIND-OF{$name},
        description => phrase('mcp.takes.' ~ $name);
    %taken<items> = %( type => 'string' ) if KIND-OF{$name} eq 'array';
    return %taken;
}

#| what a move the person added does, in its own words, and how it is done
sub about-an-added (NX1::Move::Added $move --> Str) {
    return phrase('mcp.about.added-unsaid') if $move.about eq '';
    return phrase('mcp.about.added', about => $move.about);
}

# ----------------------------------------------------------------- called

#| Call a tool with what it was given. The answer is what it said paired
#| with whether it failed: a line of JSON when it was done, the one-line
#| complaint when it could not be.
sub call-tool (Str $name, $given, Str :$by = '') is export {
    my $said = try answer-of($name, $given, $by);
    return Pair.new($!.message, True) without $said;
    return Pair.new($said, False);
}

#| what a tool says once done; dies with the complaint when it cannot be
sub answer-of (Str $name, $given, Str $by --> Str) {
    given $name {
        when 'moves'   { return moves-as-json() }
        when 'show'    { return shown($given) }
        when 'find'    { return found($given) }
        when 'track'   { return NX1::Move::Track.new(path => text-needed($given, 'file')).look.as-json }
        when 'undo'    { return told-of(on-the-file($given, :$by).undo) }
        when 'replace' { return told-of(on-the-file($given, :$by).do(replace-given($given))) }
        default        { return told-of(on-the-file($given, :$by, words => words-given($given)).do(added-move-named($name))) }
    }
}

sub shown ($given --> Str) {
    my $show = NX1::Move::Show.new(
        path    => text-needed($given, 'file'),
        stretch => stretch-given($given),
        section => text-if-given($given, 'section'),
    );
    return on-its-file('show', $show);
}

sub found ($given --> Str) {
    my $find = NX1::Move::Find.new(
        path       => text-needed($given, 'file'),
        words      => text-needed($given, 'sought'),
        is-pattern => is-asked-for($given, 'regex'),
    );
    return on-its-file('find', $find);
}

#| a move that only looks: what it saw, or the complaint as the command
#| line makes it, with the move and the file named
sub on-its-file (Str $move, $looking --> Str) {
    my $looked = try $looking.look;
    die phrase('on-a-file.failed', :$move, path => $looking.path, complaint => $!.message) without $looked;
    return $looking.as-json;
}

#| the file a tool is to change, with who is calling, and why when they say
sub on-the-file ($given, Str :$by = '', :@words) {
    return NX1::Move::OnAFile.new(
        :$by,
        path     => text-needed($given, 'file'),
        stretch  => stretch-given($given),
        section  => text-if-given($given, 'section'),
        stamp    => text-if-given($given, 'stamp'),
        because  => text-if-given($given, 'because'),
        is-a-try => is-asked-for($given, 'try'),
        words    => @words,
    );
}

sub replace-given ($given) {
    return NX1::Move::Replace.new(
        old        => text-needed($given, 'old'),
        with       => text-needed($given, 'new'),
        everywhere => is-asked-for($given, 'all'),
        is-pattern => is-asked-for($given, 'regex'),
    );
}

#| the receipt of a move that changes a file, or its complaint
sub told-of (NX1::Move::Outcome $outcome --> Str) {
    return receipt-as-json($outcome) unless $outcome.has-failed;
    die phrase('on-a-file.failed',
        move      => $outcome.move,
        path      => $outcome.path,
        complaint => $outcome.complaint,
    );
}

# ------------------------------------------------- what a call was given

sub text-needed ($given, Str $name --> Str) {
    my $text = $given{$name};
    die phrase('mcp.needs-text', :$name) unless $text ~~ Str;
    return $text;
}

sub text-if-given ($given, Str $name --> Str) {
    my $text = $given{$name};
    return '' unless $text ~~ Str;
    return $text;
}

sub is-asked-for ($given, Str $name --> Bool) {
    my $asked = $given{$name};
    return False unless $asked ~~ Bool;
    return $asked;
}

#| the lines a call names, as "12" or "10-40"; none for all of them
sub stretch-given ($given) {
    my $lines = $given<lines>;
    return Stretch without $lines;

    my $stretch = Stretch.named-by($lines.Str);
    die phrase('mcp.no-such-lines', words => $lines.Str) without $stretch;
    return $stretch;
}

sub words-given ($given) {
    my $words = $given<words>;
    return [] unless $words ~~ Positional;
    return $words.map({ .Str }).Array;
}
