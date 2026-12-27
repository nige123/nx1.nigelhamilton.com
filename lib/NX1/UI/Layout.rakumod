# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;

#| How the terminal's rows are shared out, from the top: the title bar, the
#| text, the status line, then the key hints. A short terminal drops the
#| hints and keeps the text.
unit class NX1::UI::Layout;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::REVERSE as a call when an operator follows it.
my constant FEWEST-ROWS-WITH-HINTS = NX1::Settings::FEWEST-ROWS-WITH-HINTS;
my constant HINT-ROWS              = NX1::Settings::HINT-ROWS;
my constant TITLE-ROWS             = NX1::Settings::TITLE-ROWS;
my constant STATUS-ROWS            = NX1::Settings::STATUS-ROWS;

has Int $.rows;
has Int $.columns;

#| the rows of key hints: none when the terminal is short
method hint-rows (--> Int) {
    return 0 if $!rows < FEWEST-ROWS-WITH-HINTS;
    return HINT-ROWS;
}

#| the rows left for the text: always at least one
method text-rows (--> Int) {
    my $taken = TITLE-ROWS + STATUS-ROWS + self.hint-rows;
    return max(1, $!rows - $taken);
}

#| the row the text starts on, counted from 0
method first-text-row (--> Int) {
    return TITLE-ROWS;
}

#| the row of the status line, where nx1 speaks and asks
method status-row (--> Int) {
    return self.first-text-row + self.text-rows;
}
