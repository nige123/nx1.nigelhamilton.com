# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;

#| The title bar: nx1's texticon on the left, the file's name in the
#| middle, and "Modified" on the right once the text has changed.
unit module NX1::UI::Title;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::REVERSE as a call when an operator follows it.
my constant REVERSE = NX1::Settings::REVERSE;
my constant PLAIN   = NX1::Settings::PLAIN;
my constant MARGIN    = NX1::Settings::TITLE-MARGIN;
my constant CUT-SHORT = NX1::Settings::CUT-SHORT;

#| The title bar, as wide as the screen. The word for "changed" takes its
#| room on the right whether or not it is said, so the name does not jump
#| sideways when the text is first changed.
sub title-bar (Str :$program, Str :$name, Str :$changed-word, Bool :$is-changed, Int :$columns, Str :$drawn-in = REVERSE --> Str) is export {
    my $left  = MARGIN ~ $program;
    my $right = ($is-changed ?? $changed-word !! ' ' x $changed-word.chars) ~ MARGIN;
    my $room  = $columns - $left.chars - $right.chars;
    my $bar   = $left ~ centred(shortened($name, $room - 2), $room) ~ $right;
    return $drawn-in ~ cut-to($bar, $columns) ~ PLAIN;
}

#| a name too long for its room keeps its end, where the file's own name is
sub shortened (Str $name, Int $room --> Str) {
    return $name if $name.chars <= $room;
    return '' if $room <= CUT-SHORT.chars;          # no room for the mark and any of the name

    my $kept = $room - CUT-SHORT.chars;
    return CUT-SHORT ~ $name.substr($name.chars - $kept);
}

#| words in the middle of so many columns
sub centred (Str $words, Int $columns --> Str) {
    my $spare = max(0, $columns - $words.chars);
    my $left  = $spare div 2;
    return ' ' x $left ~ $words ~ ' ' x ($spare - $left);
}

#| exactly so many columns: cut short, or filled out with spaces
sub cut-to (Str $text, Int $columns --> Str) {
    return ($text ~ ' ' x $columns).substr(0, max(0, $columns));
}
