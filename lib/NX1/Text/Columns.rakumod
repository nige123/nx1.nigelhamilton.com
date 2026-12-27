# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;

#| How wide text is on the screen. A place in a line counts characters; the
#| screen counts columns, and the two part company where a tab runs to the
#| next stop, a wide character takes two columns, or a control character is
#| drawn as ^X. Everything that turns one into the other is here.
unit module NX1::Text::Columns;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::REVERSE as a call when an operator follows it.
my constant TAB-WIDTH = NX1::Settings::TAB-WIDTH;
my constant SHAPELESS = NX1::Settings::SHAPELESS;
my constant CTRL-MARK = NX1::Settings::CTRL-MARK;

# the codes of the characters that are drawn in a way of their own
my constant TAB    = 9;
my constant SPACE  = 32;
my constant DELETE = 127;

# the control characters are those below a space, and from delete up to here
my constant FIRST-AFTER-CONTROLS = 160;

# A control character's letter is this far above it: Ctrl-A is 1 and A is
# 65. It wraps round within ASCII, so that delete comes out as ?
my constant LETTER-ABOVE-CONTROL = 64;
my constant ASCII-CODES          = 128;

# no character below this one is wide: Hangul Jamo is where they begin
my constant FIRST-WIDE-CHARACTER = 0x1100;

#| Is every character of this text one column wide and drawn as itself?
#| Most lines of most files are, and they can then be cut up by counting.
sub is-plain (Str $text --> Bool) is export {
    return so $text ~~ /^ <[\x20..\x7e]>* $/;
}

#| how many columns a character takes when it starts at a screen column
sub width-of (Str $character, Int $at --> Int) is export {
    my $code = $character.ord;
    return 1 if is-usual($code);                            # most characters, so asked first
    return TAB-WIDTH - $at % TAB-WIDTH if $code == TAB;     # a tab runs to the next stop
    return CTRL-MARK.chars + 1 if is-control($code);        # drawn as ^X
    return 1 if $code < FIRST-WIDE-CHARACTER;
    return is-wide($character) ?? 2 !! 1;
}

#| what is drawn for a character that starts at a screen column
sub drawn (Str $character, Int $at --> Str) is export {
    my $code = $character.ord;
    return $character if is-usual($code);
    return ' ' x width-of($character, $at) if $code == TAB;
    return CTRL-MARK ~ letter-of-control($code) if is-control($code);
    return SHAPELESS if is-shapeless($character);
    return $character;
}

#| the screen column a line's character column falls at
sub screen-column (Str $line, Int $column --> Int) is export {
    return min($column, $line.chars) if is-plain($line);

    my $at = 0;
    for $line.substr(0, $column).comb -> $character {
        $at += width-of($character, $at);
    }
    return $at;
}

#| how many screen columns a whole line takes
sub screen-width (Str $line --> Int) is export {
    return screen-column($line, $line.chars);
}

#| The character column that a screen column falls on. A screen column in
#| the middle of a tab or a wide character belongs to that character, and
#| one past the end of the line is the end of the line.
sub text-column (Str $line, Int $screen-column --> Int) is export {
    return min($screen-column, $line.chars) if is-plain($line);

    my $at     = 0;
    my $column = 0;
    for $line.comb -> $character {
        $at += width-of($character, $at);
        last if $at > $screen-column;
        $column++;
    }
    return $column;
}

#| what a line shows between two screen columns: from the first up to, and
#| not including, the second
sub drawn-between (Str $line, Int $from, Int $to --> Str) is export {
    return '' if $to <= $from;
    return plain-between($line, $from, $to) if is-plain($line);

    my $at    = 0;
    my $shown = '';
    for $line.comb -> $character {
        last if $at >= $to;
        my $start = $at;
        $at += width-of($character, $start);
        next if $at <= $from;                               # wholly off to the left
        $shown ~= part-in-view($character, $start, $at, $from, $to);
    }
    return $shown;
}

#| a plain line is cut by counting characters
sub plain-between (Str $line, Int $from, Int $to --> Str) {
    return '' if $from >= $line.chars;
    return $line.substr($from, $to - $from);
}

#| What shows of one character that an edge of the view may cut through.
#| A cut tab or ^X shows the columns that are in view; a wide character
#| cannot be drawn by halves, so a space stands where its half would be.
sub part-in-view (Str $character, Int $start, Int $end, Int $from, Int $to --> Str) {
    my $text       = drawn($character, $start);
    my $first-seen = max($start, $from);
    my $seen       = min($end, $to) - $first-seen;
    return $text if $seen == $end - $start;                 # all of it is in view
    return ' ' x $seen if $text.chars != $end - $start;     # half a wide character
    return $text.substr($first-seen - $start, $seen);
}

#| the usual character: a letter, digit or mark of ASCII, one column wide
#| and drawn as itself
sub is-usual (Int $code --> Bool) {
    return SPACE <= $code < DELETE;
}

#| the letter a control character is written with: A for Ctrl-A, and ? for
#| delete, which is how terminals have always written them
sub letter-of-control (Int $code --> Str) {
    return chr(($code + LETTER-ABOVE-CONTROL) % ASCII-CODES);
}

#| a control character: one the terminal would obey instead of drawing
sub is-control (Int $code --> Bool) {
    return True if $code < SPACE;
    return DELETE <= $code < FIRST-AFTER-CONTROLS;
}

#| does the character take two columns, as Chinese, Japanese and Korean
#| writing and most emoji do?
sub is-wide (Str $character --> Bool) {
    return so $character.uniprop('East_Asian_Width') eq 'W' | 'F';
}

#| has the character no shape of its own: a byte order mark, a zero-width
#| space, an accent with no letter under it?
sub is-shapeless (Str $character --> Bool) {
    return so $character.uniprop('General_Category') eq 'Cf' | 'Mn' | 'Me';
}
