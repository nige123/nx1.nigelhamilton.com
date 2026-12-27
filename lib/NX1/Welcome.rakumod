# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;
use NX1::UI::Help;
use NX1::Welcome::Canvas;
use NX1::Welcome::Texticon;
use NX1::Words;

#| The welcome: what a person sees the first time nx1 runs. A cursor types
#| nx1's name in letters built of blocks and stays on as its 1, then what
#| nx1 is, in a line; then the few keys to know and the first step are
#| shown, and the name rides a wave with colours running through it until
#| a key is pressed. The 1 and the arrow in the x are lit: the next one.
#|
#| A frame is worked out from the time since the welcome began and from
#| nothing else: no clock, no keys, no disk. So a slow terminal drops
#| frames and never falls behind, and a test can ask for any moment.
unit class NX1::Welcome;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::REVERSE as a call when an operator follows it.
my constant TYPING-STARTS   = NX1::Settings::WELCOME-TYPING-STARTS;
my constant LETTER-EVERY    = NX1::Settings::WELCOME-LETTER-EVERY;
my constant STRAPLINE-AT    = NX1::Settings::WELCOME-STRAPLINE-AT;
my constant CHARACTER-EVERY = NX1::Settings::WELCOME-CHARACTER-EVERY;
my constant KEYS-AT         = NX1::Settings::WELCOME-KEYS-AT;
my constant ENDS-AT         = NX1::Settings::WELCOME-ENDS-AT;
my constant STILL           = NX1::Settings::WELCOME-STILL;
my constant WAVE-PERIOD     = NX1::Settings::WAVE-PERIOD;
my constant WAVE-LAG        = NX1::Settings::WAVE-LAG;
my constant ONE-BEATS       = NX1::Settings::ONE-BEATS;
my constant LIT             = NX1::Settings::WELCOME-LIT;
my constant RAINBOW         = NX1::Settings::RAINBOW;
my constant RAINBOW-BAND    = NX1::Settings::RAINBOW-BAND;
my constant RAINBOW-STEP    = NX1::Settings::RAINBOW-STEP;
my constant FEWEST-ROWS     = NX1::Settings::WELCOME-FEWEST-ROWS;
my constant FEWEST-COLUMNS  = NX1::Settings::WELCOME-FEWEST-COLUMNS;
my constant DEEDS           = NX1::Settings::WELCOME-DEEDS;
my constant KEY-COLUMN      = NX1::Settings::WELCOME-KEY-COLUMN;
my constant REVERSE         = NX1::Settings::REVERSE;

# The rows of the welcome, counted from its top. The name has a row above
# and a row below it to ride the wave in.
my constant NAME-ROW       = 1;
my constant STRAPLINE-ROW  = 7;
my constant KEYS-ROW       = 9;
my constant FIRST-STEP-ROW = 12;
my constant HEIGHT         = 13;

has Int  $.rows;                    # the size of the window it is drawn in
has Int  $.columns;
has Bool $.uses-colour = True;      # do colours run through the name?
has Bool $.less-motion = False;     # is it shown whole and still?

has $!canvas;                       # what the frame in hand is drawn on
has Int $!ms = 0;                   # the moment the frame in hand shows

#| is the window big enough to show the welcome as it is meant?
method fits (--> Bool) {
    return False if $!rows < FEWEST-ROWS;
    return $!columns >= FEWEST-COLUMNS;
}

#| how long the welcome runs by itself, in milliseconds
method length (--> Int) {
    return $!less-motion ?? STILL !! ENDS-AT;
}

#| the rows of the screen at a moment, in milliseconds from the start
method frame-at (Int $ms) {
    self!start-a-frame($ms);
    self!draw-the-name;
    self!draw-the-strapline;
    self!draw-the-keys;
    self!draw-the-first-step;
    return $!canvas.drawn;
}

#| Where the terminal's own cursor sits at a moment, as a row and a
#| column: at the end of the strapline as it is typed, and then after the
#| first step, where an answer would go.
method cursor-at (Int $ms) {
    self!start-a-frame($ms);
    return self!after-the-first-step if $!ms >= KEYS-AT;

    my $words = phrase('welcome.strapline');
    return (self!top + STRAPLINE-ROW, self!left-of($words.chars) + self!characters-typed($words));
}

# -------------------------------------------------------------- the parts

#| a clean canvas, and the moment to draw: with less motion, the end
method !start-a-frame (Int $ms) {
    $!canvas = NX1::Welcome::Canvas.new(
        rows    => $!rows,
        columns => $!columns,
    );
    $!ms     = $!less-motion ?? ENDS-AT !! $ms;
}

#| the letters typed so far, each where the wave has lifted it, and the
#| cursor that types them, which stays on as the 1
method !draw-the-name {
    my @columns = letter-columns();
    my $typed   = self!letters-typed;
    my $left    = self!left-of(texticon-width());
    my $row     = self!top + NAME-ROW;

    for ^$typed -> $index {
        self!draw-letter($index, $row + self!lift-of($index), $left + @columns[$index]);
    }
    self!draw-the-one($row + self!lift-of(texticon-letters().elems), $left + cursor-column-after($typed));
}

#| what nx1 is, in a line, typed a character at a time
method !draw-the-strapline {
    my $words = phrase('welcome.strapline');
    my $typed = $words.substr(0, self!characters-typed($words));
    $!canvas.put(self!top + STRAPLINE-ROW, self!left-of($words.chars), $typed);
}

#| the keys to know first, two to a row, as the hints at the foot write them
method !draw-the-keys {
    return if $!ms < KEYS-AT;

    my $left = self!left-of(2 * KEY-COLUMN);
    for hints-for(DEEDS).kv -> $index, $hint {
        self!draw-key($hint, self!top + KEYS-ROW + $index div 2, $left + $index % 2 * KEY-COLUMN);
    }
}

method !draw-key ($hint, Int $row, Int $column) {
    $!canvas.put($row, $column, $hint.key, REVERSE);
    $!canvas.put($row, $column + $hint.key.chars + 1, $hint.value);
}

#| the first small step: what to do now
method !draw-the-first-step {
    return if $!ms < KEYS-AT;

    my $words = phrase('welcome.first-step');
    $!canvas.put(self!top + FIRST-STEP-ROW, self!left-of($words.chars), $words);
}

#| a letter, with the colours of the moment running through it; the
#| arrow in the x is lit
method !draw-letter (Int $letter, Int $row, Int $column) {
    for texticon-letters()[$letter].kv -> $line, $blocks {
        self!draw-blocks($blocks, $row + $line, $column, :$letter);
    }
}

#| the cursor, which is the 1: lit, or in the colours of the moment
method !draw-the-one (Int $row, Int $column) {
    my $is-lit = self!one-is-lit;
    for texticon-cursor().kv -> $line, $blocks {
        self!draw-blocks($blocks, $row + $line, $column, :$is-lit);
    }
}

#| One row of a letter or of the 1: each block lit, or in the colour of
#| its column. A space is a gap. The letter is said so that its arrow, if
#| it has one, is lit.
method !draw-blocks (Str $blocks, Int $row, Int $column, Bool :$is-lit = False, Int :$letter = -1) {
    for $blocks.comb.kv -> $index, $block {
        next if $block eq ' ';

        my $lit = ($is-lit or is-in-the-arrow($letter, $index));
        $!canvas.put($row, $column + $index, $block, self!colour-at($column + $index, :$lit));
    }
}

# ------------------------------------------------------------- the moment

#| how many letters of the name have been typed
method !letters-typed (--> Int) {
    return 0 if $!ms < TYPING-STARTS;
    return min(texticon-letters().elems, 1 + ($!ms - TYPING-STARTS) div LETTER-EVERY);
}

#| how many characters of the strapline have been typed
method !characters-typed (Str $words --> Int) {
    return 0 if $!ms < STRAPLINE-AT;
    return min($words.chars, ($!ms - STRAPLINE-AT) div CHARACTER-EVERY);
}

#| How far the wave has lifted a letter: a row up, a row down, or not at
#| all. The name is still while it is typed, and each letter joins the
#| wave a little after the one before it.
method !lift-of (Int $index --> Int) {
    return 0 if $!less-motion;

    my $riding = $!ms - STRAPLINE-AT - $index * WAVE-LAG * WAVE-PERIOD;
    return 0 if $riding < 0;
    return sin(2 * pi * $riding / WAVE-PERIOD).round.Int;
}

#| The 1 is lit while it is the cursor typing the name, and when the
#| welcome is still. After that it beats: lit, then in the colours of the
#| moment. It never goes out, so the name always reads nx1.
method !one-is-lit (--> Bool) {
    return True if $!less-motion;
    return True if $!ms < STRAPLINE-AT;
    return $!ms div ONE-BEATS %% 2;
}

#| the colour of a block: lit, or the colour running through its column
#| at this moment; none where colour is not wanted
method !colour-at (Int $column, Bool :$lit = False --> Str) {
    return '' unless $!uses-colour;
    return LIT if $lit;

    my $band = ($column + $!ms div RAINBOW-STEP) div RAINBOW-BAND;
    return RAINBOW[$band % RAINBOW.elems];
}

# -------------------------------------------------------------- the places

#| the row the welcome starts at, so that it sits in the middle of the window
method !top (--> Int) {
    return max(0, ($!rows - HEIGHT) div 2);
}

#| the column something so wide starts at to sit in the middle
method !left-of (Int $width --> Int) {
    return max(0, ($!columns - $width) div 2);
}

method !after-the-first-step {
    my $words = phrase('welcome.first-step');
    return (self!top + FIRST-STEP-ROW, self!left-of($words.chars) + $words.chars + 1);
}
