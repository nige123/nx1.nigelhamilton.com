# Copyright Nige Ltd. Author: Nigel Hamilton.

#| A place in the text: a line and a column, both counted from 0. The column
#| counts characters, so it can sit after the last one, where typing goes on.
unit class NX1::Text::Place;

has Int $.line   = 0;
has Int $.column = 0;

#| the place at a line and a column
method at (Int $line, Int $column) {
    return self.new(:$line, :$column);
}

#| The place a person names: `12`, `12,5` or `12 5`, counted from 1 the way
#| people count. Words that name no place give back no place.
method named-by (Str $words) {
    return NX1::Text::Place unless $words ~~ /^ \s* (\d+) [ <[\s,]>+ (\d+) ]? \s* $/;

    my $line   = +$0;
    my $column = $1.defined ?? +$1 !! 1;
    return self.at(max(0, $line - 1), max(0, $column - 1));
}

#| does this place come earlier in the text than another?
method is-before (NX1::Text::Place $other --> Bool) {
    return $!column < $other.column if $!line == $other.line;
    return $!line < $other.line;
}

#| is this the same place as another?
method is-at (NX1::Text::Place $other --> Bool) {
    return False unless $!line == $other.line;
    return $!column == $other.column;
}

#| as a person reads it: line:column, counted from 1
method Str {
    return ($!line + 1) ~ ':' ~ ($!column + 1);
}
