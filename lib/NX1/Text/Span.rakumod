# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Place;

#| A stretch of the text between two places: what a search found, lit up on
#| the screen. It may run over several lines.
unit class NX1::Text::Span;

has NX1::Text::Place $.from;
has NX1::Text::Place $.to;

#| a stretch of one line: so many characters from a place
method along (NX1::Text::Place $from, Int $characters) {
    return self.new(:$from, to => NX1::Text::Place.at($from.line, $from.column + $characters));
}

#| does any of it lie on this line?
method touches (Int $line --> Bool) {
    return False if $line < $!from.line;
    return $line <= $!to.line;
}

#| does it run on past the end of this line, taking in its line break?
method runs-past (Int $line --> Bool) {
    return $!to.line > $line;
}

#| the column it starts at on a line it touches
method first-column-on (Int $line --> Int) {
    return $line == $!from.line ?? $!from.column !! 0;
}

#| the column it stops before on a line it touches; a line it runs past
#| is covered to its end
method last-column-on (Int $line, Int $line-length --> Int) {
    return $line == $!to.line ?? $!to.column !! $line-length;
}
