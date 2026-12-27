# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Syntax::Ends;
use NX1::Syntax::Perl::Lexicon;
use NX1::Syntax::Reader;

#| One line of Perl, read for what to highlight in it: comments, pod,
#| strings, regexes, values, keywords and the names of packages.
#|
#| The states a line can start in are '' for code, 'pod' from a line that
#| opens with `=` to `=cut`, 'end' after `__END__` or `__DATA__` (where
#| only pod is highlighted, as 'end pod'), and 'heredoc' with the end
#| marks still awaited. A string or regex left open on a line is
#| highlighted to the line's end and does not run on to the next.
#|
#| This is a reading by eye, not a parse: `/` is judged by whether a term
#| came before it.
unit class NX1::Syntax::Perl does NX1::Syntax::Reader;

# a heredoc's state: this word, then each end mark awaited, with this between
my constant HEREDOC   = 'heredoc';
my constant SEPARATOR = "\x01";

has Int  $!at         = 0;          # how far along the line the reading has got
has Bool $!after-term = False;      # was the last thing a term? then / divides
has @!heredocs;                     # the end marks of the heredocs this line opens

#| read the line, as the state it starts in says to
submethod TWEAK {
    return self!read-code      if $!state-before eq '';
    return self!read-in-pod    if $!state-before.ends-with('pod');
    return self!read-after-end if $!state-before eq 'end';
    self!read-in-heredoc;
}

#| most lines of code open nothing that runs on: only pod, a heredoc or
#| `__END__` can
method state-left-by (Str $text, Str $state-before --> Str) {
    return '' if $state-before eq '' and not may-open-a-state($text);
    return self.new(:$text, :$state-before).state-after;
}

# ----------------------------------------------------------- whole lines

#| a line of code: pod and `__END__` take the whole line, and anything
#| else is read a thing at a time
method !read-code {
    return self!read-pod-opening('pod') if is-pod-directive($!text);
    return self!read-end-mark           if is-end-mark($!text);

    self!read-next-thing while $!at < $!text.chars;
    $!state-after = heredoc-state(@!heredocs);
}

#| a line that opens with `=` starts pod, which runs to `=cut`
method !read-pod-opening (Str $pod-state) {
    self.highlight-the-line('pod');
    $!state-after = $pod-state;
}

#| a line of pod: `=cut` ends it, and the lines after go back to what
#| they were, code or what follows `__END__`
method !read-in-pod {
    self.highlight-the-line('pod');

    my $ends-it   = $!text.starts-with('=cut');
    my $back-to   = $!state-before eq 'pod' ?? '' !! 'end';
    $!state-after = $ends-it ?? $back-to !! $!state-before;
}

#| `__END__` or `__DATA__`: nothing after it is code
method !read-end-mark {
    self.highlight-the-line('keyword');
    $!state-after = 'end';
}

#| a line after `__END__`: plain, unless it starts pod
method !read-after-end {
    return self!read-pod-opening('end pod') if is-pod-directive($!text);
    $!state-after = 'end';
}

#| a line of a heredoc: a string, up to and including the line of its end mark
method !read-in-heredoc {
    self.highlight-the-line('string');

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
        when ' ' | "\t" { $!at++ }
        when '#'  { self!read-to($!text.chars, 'comment') }
        when '"' | "'" | '`' { self!read-to(end-after-closer($!text, $!at + 1, $character), 'string') }
        when '/'  { self!read-slash }
        when '<'  { self!read-angle }
        default   { self!read-by-kind-of($character) }
    }
}

#| a variable, a number, a word, or else a mark of punctuation
method !read-by-kind-of (Str $character) {
    return self!read-variable if $character eq '$' | '@' | '%' | '&';
    return self!read-to($!at + perl-number-at(self.rest-from($!at)).chars, 'value') if $character ~~ /\d/;
    return self!read-word     if $character ~~ /\w/;
    self!read-mark($character);
}

#| a variable is a term and is left plain; a sigil alone is an operator
method !read-variable {
    my $variable = perl-variable-at(self.rest-from($!at));
    return self!read-mark($variable) if $variable.chars == 1;

    $!at        += $variable.chars;
    $!after-term = True;
}

#| A word: a name and no more where it is a method or a key; otherwise a
#| quote or regex opener, a keyword, a value, a package's name, or else a
#| plain name.
method !read-word {
    my $word = perl-word-at(self.rest-from($!at));
    my $end  = $!at + $word.chars;
    return self!read-name-to($end)      if self!is-only-a-name($end);
    return self!read-quote($word, $end) if self!opens-a-quote($word, $end);
    return self!read-keyword-to($end)   if is-perl-keyword($word);
    return self!read-to($end, 'value')  if is-perl-value($word);
    return self!read-to($end, 'type')   if $word.contains('::');
    self!read-name-to($end);
}

#| Is the word here only a name, whatever it spells? It is after `->`
#| (a method called), before `=>` (a key), and alone in braces (a key).
method !is-only-a-name (Int $end --> Bool) {
    return True if $!at > 1 and $!text.substr($!at - 2, 2) eq '->';
    return True if self.rest-from($end) ~~ /^ \s* '=>' /;
    return False if $!at == 0;
    return False if $!text.substr($!at - 1, 1) ne '{';
    return self.rest-from($end).starts-with('}');
}

#| does a quoting word here open a quote?
method !opens-a-quote (Str $word, Int $end --> Bool) {
    return False if kind-quoted-by($word) eq '';
    return may-open-a-quote(self.rest-from($end));
}

#| `q{...}`, `qw(...)`, `m/.../`, `s/this/that/g`: the word, what it
#| quotes and any letters after are one string or one regex
method !read-quote (Str $word, Int $word-end) {
    my $spaces  = self.rest-from($word-end) ~~ /^ \s* /;
    my $open-at = $word-end + $spaces.chars;
    my $end     = end-of-delimited($!text, $open-at);
    $end = self!end-of-second-part($open-at, $end) if quotes-two-parts($word);

    my $kind = kind-quoted-by($word);
    $end = self!end-of-letters($end) if $kind eq 'regex';
    self!read-to($end, $kind);
}

#| Where the second part of `s/this/that/` ends. Between brackets it is
#| a stretch of its own, `s{this}{that}`; otherwise it closes with the
#| same mark that closed the first.
method !end-of-second-part (Int $open-at, Int $first-end --> Int) {
    my $opener = $!text.substr($open-at, 1);
    return end-after-closer($!text, $first-end, $opener) unless is-opening-bracket($opener);

    my $spaces = self.rest-from($first-end) ~~ /^ \s* /;
    my $second = $first-end + $spaces.chars;
    return $first-end unless is-opening-bracket(self.rest-from($second).substr(0, 1));
    return end-of-bracketed($!text, $second);
}

#| past the letters that follow a regex and say how it is read: /gix
method !end-of-letters (Int $from --> Int) {
    my $letters = self.rest-from($from) ~~ /^ <[a..z]>* /;
    return $from + $letters.chars;
}

#| `/` after a term divides. Anywhere else it opens a regex, when there
#| is a `/` further along the line to close it.
method !read-slash {
    return self!read-mark('/')  if $!after-term;
    return self!read-mark('//') if self.rest-from($!at).starts-with('//');
    return self!read-mark('/')  unless self.rest-from($!at + 1).contains('/');

    self!read-to(self!end-of-letters(end-after-closer($!text, $!at + 1, '/')), 'regex');
}

#| `<<"END"`, `<<'END'`, `<<END` and `<<~END` open a heredoc on the next
#| line; any other `<` is a mark
method !read-angle {
    my $opener = self.rest-from($!at) ~~ /^ '<<' '~'? [ '"' <-["]>+ '"' | "'" <-[']>+ "'" | <[A..Z_]> \w* ] /;
    return self!read-mark('<') unless $opener;

    @!heredocs.push($opener.Str.subst(/ <[<~"']> /, '', :g));
    self!read-to($!at + $opener.chars, 'string');
}

#| a keyword is highlighted, and a term is wanted after it
method !read-keyword-to (Int $end) {
    self.highlight($!at, $end, 'keyword');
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
    self.highlight($!at, $end, $kind);
    $!at         = $end;
    $!after-term = True;
}

# ------------------------------------------------------------- the states

#| could this line of code open something that runs on to the next line?
sub may-open-a-state (Str $text --> Bool) {
    return True if $text.contains('<<');
    return True if is-pod-directive($text);
    return is-end-mark($text);
}

#| the state that awaits these heredoc end marks; code when there are none
sub heredoc-state (@end-marks --> Str) {
    return '' unless @end-marks.elems;
    return (HEREDOC, |@end-marks).join(SEPARATOR);
}

#| does the line open pod: `=head1`, `=pod`, `=over`? Pod starts hard
#| against the left edge.
sub is-pod-directive (Str $text --> Bool) {
    return False unless $text.starts-with('=');            # the quick answer, for nearly every line
    return so $text ~~ /^ '=' <[a..zA..Z]> /;
}

#| is the line `__END__` or `__DATA__`?
sub is-end-mark (Str $text --> Bool) {
    return False unless $text.starts-with('__');
    return so $text ~~ /^ '__' [ 'END' | 'DATA' ] '__' \s* $/;
}
