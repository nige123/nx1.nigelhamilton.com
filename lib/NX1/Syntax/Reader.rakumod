# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Syntax::Highlight;

#| What every reader of a line shares. A line is read alone, given the
#| state it starts in ('' is the language's plain state), and it says what
#| to highlight in it and the state it leaves for the next line. The
#| highlights are in order along the line, and none lies over another.
unit role NX1::Syntax::Reader;

has Str $.text;                     # the line
has Str $.state-before = '';        # what the line starts inside
has Str $.state-after  = '';        # what it leaves the next line inside
has @.highlights;                   # what to highlight, in order along the line

#| the state a line leaves: a reader may answer this at a glance
method state-left-by (Str $text, Str $state-before --> Str) {
    return self.new(:$text, :$state-before).state-after;
}

#| a stretch of the line is a kind of thing
method highlight (Int $from, Int $to, Str $kind) {
    return if $to <= $from;
    @!highlights.push(NX1::Syntax::Highlight.new(:$from, :$to, :$kind));
}

#| the whole line is a kind of thing
method highlight-the-line (Str $kind) {
    self.highlight(0, $!text.chars, $kind);
}

#| the line from a place on; '' past its end
method rest-from (Int $at --> Str) {
    return '' if $at >= $!text.chars;
    return $!text.substr($at);
}

#| how far the line is indented, in characters
method indent (--> Int) {
    return $!text.chars - $!text.trim-leading.chars;
}
