# Copyright Nige Ltd. Author: Nigel Hamilton.

#| nx1's texticon: its name in letters built of blocks. A cursor types the
#| n and the x, and then stays on as the 1: the one is where you are. The
#| left half of the x is an arrow that points on to the next one. Each is
#| rows of text, all of one height, and a space in a row is a gap that
#| nothing is drawn in.
unit module NX1::Welcome::Texticon;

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

# the cursor, and so the 1
my constant THE-ONE = (
    '██',
    '██',
    '██',
    '██',
);

# the gap between one letter and the next, and before the cursor, in columns
my constant LETTER-GAP = 1;

# the arrow is the left half of the x: which letter that is, counted from
# 0, and how many of its columns
my constant ARROW-LETTER = 1;
my constant ARROW-WIDTH  = 4;

#| the letters the cursor types, in order
sub texticon-letters is export {
    return (LETTER-N, LETTER-X);
}

#| the cursor that stands after the letters typed so far, and is the 1
#| once they are all typed
sub texticon-cursor is export {
    return THE-ONE;
}

#| how many rows high the texticon is
sub texticon-height (--> Int) is export {
    return LETTER-N.elems;
}

#| how many columns wide it is, with every letter typed and the 1 after them
sub texticon-width (--> Int) is export {
    return cursor-column-after(texticon-letters().elems) + THE-ONE[0].chars;
}

#| the column each letter starts at, counted from the texticon's left edge
sub letter-columns is export {
    my @columns;
    my $at = 0;
    for texticon-letters() -> $letter {
        @columns.push($at);
        $at += $letter[0].chars + LETTER-GAP;
    }
    return @columns.List;
}

#| the column the cursor stands at once so many letters have been typed
sub cursor-column-after (Int $typed --> Int) is export {
    return 0 if $typed == 0;

    my $last = $typed - 1;
    return letter-columns()[$last] + texticon-letters()[$last][0].chars + LETTER-GAP;
}

#| is this column of a letter part of the arrow that points on to the next one?
sub is-in-the-arrow (Int $letter, Int $column --> Bool) is export {
    return False unless $letter == ARROW-LETTER;
    return $column < ARROW-WIDTH;
}
