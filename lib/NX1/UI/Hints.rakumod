# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;

#| The key hints at the foot of the screen: two rows of "^X Exit". A hint
#| is a pair, the key's label and a word or two for what it does. They are
#| laid out in columns, two hints to a column, and as many columns as fit.
unit module NX1::UI::Hints;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::REVERSE as a call when an operator follows it.
my constant NARROWEST-HINT = NX1::Settings::NARROWEST-HINT;
my constant REVERSE        = NX1::Settings::REVERSE;
my constant PLAIN          = NX1::Settings::PLAIN;

#| the two rows of hints, for a screen so many columns wide
sub hint-rows (@hints, Int $columns, Str :$keys-drawn-in = REVERSE) is export {
    my $pairs-of-hints = (@hints.elems + 1) div 2;
    my $shown          = max(1, min($pairs-of-hints, $columns div NARROWEST-HINT));
    my $width          = $columns div $shown;

    return (0, 1).map(-> $row {
        (^$shown).map(-> $column { hint-cell(@hints[$column * 2 + $row], $width, $keys-drawn-in) }).join
    }).List;
}

#| two rows of notes in place of the hints: each cut or filled out to
#| the screen's width, with a tab shown as a space
sub note-rows (@notes, Int $columns) is export {
    return (0, 1).map(-> $row {
        ((@notes[$row] // '').subst("\t", ' ', :g) ~ ' ' x $columns).substr(0, $columns)
    }).List;
}

#| one hint, cut or filled out to its width; a gap where there is no hint
sub hint-cell ($hint, Int $width, Str $key-drawn-in --> Str) {
    return ' ' x $width without $hint;

    my $label = $hint.key.substr(0, $width);
    my $words = (' ' ~ $hint.value ~ ' ' x $width).substr(0, $width - $label.chars);
    return $key-drawn-in ~ $label ~ PLAIN ~ $words;
}
