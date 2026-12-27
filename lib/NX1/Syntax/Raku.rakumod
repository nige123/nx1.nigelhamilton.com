# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Syntax::Ends;
use NX1::Syntax::Highlight;
use NX1::Syntax::Raku::Ends;
use NX1::Syntax::Raku::Lexicon;

#| One line of Raku, read for what to highlight in it: comments, pod,
#| strings, regexes, values, keywords and the names of types.
#|
#| A line is read alone, given the state it starts in, and it says the
#| state it leaves for the next line. The states are '' for code,
#| 'pod 2' inside two `=begin` blocks, 'paragraph' in a pod block that
#| ends at a blank line, 'finish' after `=finish`, and 'heredoc' with the
#| end marks still awaited. A string or regex left open on a line is
#| highlighted to the line's end and does not run on to the next.
#|
#| This is a reading by eye, not a parse: `/` and `<` are judged by
#| whether a term came before them.
unit class NX1::Syntax::Raku;

my constant Highlight = NX1::Syntax::Highlight;

# a heredoc's state: this word, then each end mark awaited, with this between
my constant HEREDOC   = 'heredoc';
my constant SEPARATOR = "\x01";

# a pod state inside `=begin` blocks: this word, then how many deep
my constant POD = 'pod ';

has Str $.text;                     # the line
has Str $.state-before = '';        # what the line starts inside
has Str $.state-after  = '';        # what it leaves the next line inside
has @.highlights;                   # what to highlight, in order along the line

has Int  $!at         = 0;          # how far along the line the reading has got
has Bool $!after-term = False;      # was the last thing a term? then / divides and < compares
has @!heredocs;                     # the end marks of the heredocs this line opens

#| read the line, as the state it starts in says to
submethod TWEAK {
    return self!read-code        if $!state-before eq '';
    return self!read-after-finish if $!state-before eq 'finish';
    return self!read-paragraph   if $!state-before eq 'paragraph';
    return self!read-in-pod      if $!state-before.starts-with(POD);
    self!read-in-heredoc;
}

#| The state a line leaves, without reading the whole of it where a glance
#| will do: most lines of code open nothing that runs on.
method state-left-by (Str $text, Str $state-before --> Str) {
    return 'finish' if $state-before eq 'finish';
    return '' if $state-before eq '' and not may-open-a-state($text);
    return self.new(:$text, :$state-before).state-after;
}

# ----------------------------------------------------------- whole lines

#| a line of code: a pod directive takes the whole line, and anything
#| else is read a thing at a time
method !read-code {
    return self!read-pod-directive if is-pod-directive($!text);

    self!read-next-thing while $!at < $!text.chars;
    $!state-after = heredoc-state(@!heredocs);
}

#| `=begin`, `=head1` and the rest: the line is pod, and so is what follows
method !read-pod-directive {
    self!highlight-the-line('pod');
    $!state-after = state-opened-by(pod-directive-of($!text));
}

#| a line inside `=begin` blocks, which nest
method !read-in-pod {
    self!highlight-the-line('pod');
    my $depth = $!state-before.substr(POD.chars).Int + depth-change-of($!text);
    $!state-after = $depth > 0 ?? POD ~ $depth !! '';
}

#| a line of a pod block that a blank line ends
method !read-paragraph {
    return if $!text.trim eq '';
    return self!read-pod-directive if is-pod-directive($!text);

    self!highlight-the-line('pod');
    $!state-after = 'paragraph';
}

#| everything after `=finish` is pod
method !read-after-finish {
    self!highlight-the-line('pod');
    $!state-after = 'finish';
}

#| a line of a heredoc: a string, up to and including the line of its end mark
method !read-in-heredoc {
    self!highlight-the-line('string');

    my @awaited = $!state-before.split(SEPARATOR);
    @awaited.shift;                                         # the word that says heredoc
    @awaited.shift if $!text.trim eq @awaited[0];
    $!state-after = heredoc-state(@awaited);
}

# ------------------------------------------------------ a thing at a time

#| read whatever starts here, by its first character
method !read-next-thing {
    my $character = $!text.substr($!at, 1);
    given $character {
        when ' '  { $!at++ }
        when "\t" { $!at++ }
        when '#'  { self!read-comment }
        when '"'  { self!read-to(end-of-double-quoted($!text, $!at), 'string') }
        when "'"  { self!read-to(end-after-closer($!text, $!at + 1, "'"), 'string') }
        when '｢'  { self!read-to(end-after-closer($!text, $!at + 1, '｣'), 'string') }
        when '/'  { self!read-slash }
        when '<'  { self!read-angle }
        default   { self!read-by-kind-of($character) }
    }
}

#| a variable, a number, a word, or else a mark of punctuation
method !read-by-kind-of (Str $character) {
    return self!read-variable if $character eq '$' | '@' | '%' | '&';
    return self!read-number   if $character ~~ /\d/;
    return self!read-word     if $character ~~ /\w/;
    self!read-mark($character);
}

#| a comment runs to the end of the line, unless it is an embedded one,
#| which ends at its closing bracket; code may follow that
method !read-comment {
    my $end = opens-embedded-comment($!text, $!at)
        ?? end-of-bracketed($!text, $!at + 2)
        !! $!text.chars;
    self!highlight($!at, $end, 'comment');
    $!at = $end;
}

#| a variable is a term and is left plain; a sigil alone is an operator
method !read-variable {
    my $variable = variable-at($!text.substr($!at));
    return self!read-mark($variable) if $variable.chars == 1;

    $!at        += $variable.chars;
    $!after-term = True;
}

method !read-number {
    my $number = number-at($!text.substr($!at));
    self!read-to($!at + $number.chars, 'value');
}

#| A word: a name and no more where it is a method, a key or a colon
#| pair; otherwise a quote or regex opener, a keyword, a value, a type's
#| name, or else a plain name.
method !read-word {
    my $word = word-at($!text.substr($!at));
    my $end  = $!at + $word.chars;
    return self!read-name-to($end)          if self!is-only-a-name($end);
    return self!read-quote($word, $end)     if opens-a-quote($word, $!text.substr($end));
    return self!read-keyword-to($end)       if is-keyword($word);
    return self!read-to($end, 'value')      if is-named-value($word);
    return self!read-to($end, 'type')       if is-type-name($word);
    self!read-name-to($end);
}

#| Is the word here only a name, whatever it spells? It is after a `.`,
#| `!` or `:` (a method called, a colon pair) and before a `=>` (a key).
method !is-only-a-name (Int $end --> Bool) {
    return True if $!at > 0 and $!text.substr($!at - 1, 1) eq '.' | '!' | ':';
    return so $!text.substr($end) ~~ /^ \s* '=>' /;
}

#| `q[...]`, `qq:to/END/`, `m/.../`, `s/this/that/`: the word, its adverbs
#| and what it quotes are one string or one regex
method !read-quote (Str $word, Int $word-end) {
    my $adverbs = adverbs-at($!text.substr($word-end));
    my $open-at = $word-end + $adverbs.chars;
    my $end     = end-of-quote($!text, $open-at, has-two-parts => has-two-parts($word));

    self!await-heredoc($open-at, $end) if names-a-heredoc($adverbs);
    self!read-to($end, opens-a-regex($word) ?? 'regex' !! 'string');
}

#| the quote names a heredoc's end mark: the heredoc starts on the next line
method !await-heredoc (Int $open-at, Int $end) {
    my $end-mark = $!text.substr($open-at + 1, $end - $open-at - 2).trim;
    @!heredocs.push($end-mark) if $end-mark ne '';
}

#| `/` after a term divides. Anywhere else it opens a regex, when there
#| is a `/` further along the line to close it.
method !read-slash {
    return self!read-mark('/') if $!after-term;
    return self!read-mark('//') if $!text.substr($!at, 2) eq '//';

    my $end = end-of-regex($!text, $!at);
    return self!read-mark('/') without $end;
    self!read-to($end, 'regex');
}

#| `<` opens quoted words (`<a b c>`, `%h<key>`) or else it compares
method !read-angle {
    my $words = self!may-quote-words ?? quoted-words-at($!text.substr($!at)) !! '';
    return self!read-mark('<') if $words eq '';
    self!read-to($!at + $words.chars, 'string');
}

#| May a `<` here open quoted words? Yes where a term is wanted, and yes
#| hard against the thing it is a key of (`%h<key>`, `$/<name>`); after a
#| space it compares.
method !may-quote-words (--> Bool) {
    return True unless $!after-term;
    return so $!text.substr($!at - 1, 1) ~~ /<[\w\]\})>\/]>/;
}

#| a keyword is highlighted, and a term is wanted after it
method !read-keyword-to (Int $end) {
    self!highlight($!at, $end, 'keyword');
    $!at         = $end;
    $!after-term = False;
}

#| a plain name is a term, and is not highlighted
method !read-name-to (Int $end) {
    $!at         = $end;
    $!after-term = True;
}

#| punctuation: only a closing bracket leaves a term behind it
method !read-mark (Str $mark) {
    $!at        += $mark.chars;
    $!after-term = so $mark eq ')' | ']' | '}';
}

#| highlight from here to an end as a kind of term, and carry on from there
method !read-to (Int $end, Str $kind) {
    self!highlight($!at, $end, $kind);
    $!at         = $end;
    $!after-term = True;
}

method !highlight (Int $from, Int $to, Str $kind) {
    @!highlights.push(Highlight.new(:$from, :$to, :$kind));
}

method !highlight-the-line (Str $kind) {
    self!highlight(0, $!text.chars, $kind) if $!text.chars > 0;
}

# ------------------------------------------------------------- the states

#| could this line of code open something that runs on to the next line?
sub may-open-a-state (Str $text --> Bool) {
    return True if $text.contains(':to');
    return True if $text.contains(':heredoc');
    return is-pod-directive($text);
}

#| the state that awaits these heredoc end marks; code when there are none
sub heredoc-state (@end-marks --> Str) {
    return '' unless @end-marks.elems;
    return (HEREDOC, |@end-marks).join(SEPARATOR);
}

#| is the line a pod directive: `=begin`, `=head1`, `=finish`?
sub is-pod-directive (Str $text --> Bool) {
    return False unless $text.trim-leading.starts-with('=');       # the quick answer, for nearly every line
    return so $text ~~ /^ \s* '=' <[a..zA..Z]> /;
}

#| the word of a pod directive: `begin` for `=begin pod`
sub pod-directive-of (Str $text --> Str) {
    my $directive = $text ~~ /^ \s* '=' (\w+) /;
    return ~$directive[0];
}

#| the state a pod directive leaves the next line in
sub state-opened-by (Str $directive --> Str) {
    given $directive {
        when 'begin'  { return POD ~ 1 }
        when 'finish' { return 'finish' }
        when 'end'    { return '' }
        default       { return 'paragraph' }
    }
}

#| how a line inside pod changes how many `=begin` blocks deep it is
sub depth-change-of (Str $text --> Int) {
    return 0 unless is-pod-directive($text);
    given pod-directive-of($text) {
        when 'begin' { return 1 }
        when 'end'   { return -1 }
        default      { return 0 }
    }
}
