# Copyright Nige Ltd. Author: Nigel Hamilton.

#| nx1's texticon: an arrow that points on, and then its name in letters
#| built of blocks: > nx1. The arrow is the next one; the letters are an
#| n, an x and a 1. Each is rows of text, all of one height, and a space
#| in a row is a gap that nothing is drawn in.
unit module NX1::Welcome::Texticon;

my constant THE-ARROW = (
    '█▄  ',
    ' ▀█▄',
    ' ▄█▀',
    '█▀  ',
);

my constant LETTER-N = (
    '████▄ ',
    '██  ██',
    '██  ██',
    '██  ██',
);

my constant LETTER-X = (
    '██▄ ▄██',
    ' ▀███▀ ',
    ' ▄███▄ ',
    '██▀ ▀██',
);

my constant LETTER-ONE = (
    '▄██ ',
    ' ██ ',
    ' ██ ',
    '▄██▄',
);

# the gap between the arrow and the name, and between one letter and the
# next, in columns
my constant ARROW-GAP  = 2;
my constant LETTER-GAP = 1;

#| The texticon in one row, for the title bar: nx1's name, spelled out,
#| so that it reads as the name at a glance.
my constant IN-A-ROW = 'nx1';

sub texticon-in-a-row (--> Str) is export {
    return IN-A-ROW;
}

#| the arrow that stands before the name
sub texticon-arrow is export {
    return THE-ARROW;
}

#| the letters of the name, in order
sub texticon-letters is export {
    return (LETTER-N, LETTER-X, LETTER-ONE);
}

#| how many rows high the texticon is
sub texticon-height (--> Int) is export {
    return LETTER-N.elems;
}

#| how many columns wide it is, the arrow and every letter
sub texticon-width (--> Int) is export {
    return letter-columns().tail + LETTER-ONE[0].chars;
}

#| the column each letter starts at, counted from the texticon's left
#| edge, where the arrow stands
sub letter-columns is export {
    my @columns;
    my $at = THE-ARROW[0].chars + ARROW-GAP;
    for texticon-letters() -> $letter {
        @columns.push($at);
        $at += $letter[0].chars + LETTER-GAP;
    }
    return @columns.List;
}
