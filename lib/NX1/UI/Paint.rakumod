# Copyright Nige Ltd. Author: Nigel Hamilton.

#| A paint: a stretch of a row, between two screen columns, that is drawn
#| in a way of its own: a colour, or lit up.
unit class NX1::UI::Paint;

has Int $.from;     # its first screen column
has Int $.to;       # the screen column after its last
has Str $.how;      # what the terminal is told before it is drawn

#| is there nothing of it to draw?
method is-empty (--> Bool) {
    return $!to <= $!from;
}

#| the part of it before a column
method ending-by (Int $column) {
    return self.new(
        from => $!from,
        to   => min($!to, $column),
        how  => $!how,
    );
}

#| the part of it from a column on
method starting-from (Int $column) {
    return self.new(
        from => max($!from, $column),
        to   => $!to,
        how  => $!how,
    );
}
