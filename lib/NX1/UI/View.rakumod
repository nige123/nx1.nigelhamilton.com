# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;
use NX1::Syntax::Highlight;
use NX1::Text::Buffer;
use NX1::Text::Columns;
use NX1::Text::Place;
use NX1::UI::Folds;
use NX1::UI::Row;
use NX1::Words;

#| The window on the text: which line is at the top, and what each row
#| shows. It follows the cursor, moving no further than it must. A line too
#| long for the screen is shown a stretch at a time, and only the cursor's
#| line slides sideways: the others stay put. Sections
#| that are folded away take no rows: the line that opens one says how
#| many lines it hides.
unit class NX1::UI::View;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::REVERSE as a call when an operator follows it.
my constant SIDEWAYS-OVERLAP = NX1::Settings::SIDEWAYS-OVERLAP;
my constant CARRIES-ON-LEFT  = NX1::Settings::CARRIES-ON-LEFT;
my constant CARRIES-ON-RIGHT = NX1::Settings::CARRIES-ON-RIGHT;
my constant REVERSE          = NX1::Settings::REVERSE;
my constant PLAIN            = NX1::Settings::PLAIN;
my constant OFFERED          = NX1::Settings::OFFERED;
my constant FOLD-GAP         = NX1::Settings::FOLD-GAP;
my constant BLANK-WHEN-LIT   = NX1::Settings::BLANK-WHEN-LIT;

has Int $.top  = 0;     # the first line on show
has Int $.left = 0;     # the first screen column on show of the cursor's line

#| the sections of the text that are folded away
has NX1::UI::Folds $.folds = NX1::UI::Folds.new;

#| move the window so the cursor is in it
method follow (NX1::Text::Buffer $buffer, NX1::Text::Place $cursor, Int $rows, Int $columns) {
    $!folds.look-at($buffer);
    $!top  = $!folds.line-on(top-that-shows($!folds.row-of($cursor.line), $!folds.row-of($!top), $rows));
    $!left = left-that-shows(self!cursor-screen-column($buffer, $cursor), $columns);
}

#| What each row of the text area shows: a search's find is lit up, the
#| syntax is highlighted when there is a highlighter for the text, and
#| the rest of a word on offer is shown ahead of the cursor.
method rows-of (NX1::Text::Buffer $buffer, NX1::Text::Place $cursor, Int $rows, Int $columns, :$lit, :$highlighter, Str :$offer = '') {
    my $top-row = $!folds.row-of($!top);
    return (^$rows).map(-> $row {
        self!row-of($buffer, $!folds.line-on($top-row + $row), $cursor, $columns, :$lit, :$highlighter, :$offer)
    }).List;
}

#| the row of the text area the cursor is on, counted from 0
method cursor-row (NX1::Text::Place $cursor --> Int) {
    return $!folds.row-of($cursor.line) - $!folds.row-of($!top);
}

#| the column of the screen the cursor is at, counted from 0
method cursor-column (NX1::Text::Buffer $buffer, NX1::Text::Place $cursor --> Int) {
    return self!cursor-screen-column($buffer, $cursor) - $!left;
}

method !cursor-screen-column (NX1::Text::Buffer $buffer, NX1::Text::Place $cursor --> Int) {
    return screen-column($buffer.line($cursor.line), $cursor.column);
}

#| One row. A line that carries on past an edge gives up a column there
#| to the mark that says so. On the cursor's line, what is on offer is
#| shown as if it were in the text, just after the cursor.
method !row-of (NX1::Text::Buffer $buffer, Int $line, NX1::Text::Place $cursor, Int $columns, :$lit, :$highlighter, Str :$offer) {
    return '' if $line >= $buffer.line-count;

    my $offered = $line == $cursor.line ?? $offer !! '';
    my $shown   = with-offer($buffer.line($line), $cursor.column, $offered);
    my $text    = $shown ~ self!fold-mark-for($line);
    $text       = BLANK-WHEN-LIT if is-blank-and-lit($text, $lit, $line);
    my $first   = $line == $cursor.line ?? $!left !! 0;
    my $last    = $first + $columns;
    my $carries-on-left  = $first > 0;
    my $carries-on-right = screen-width($text) > $last;

    $first++ if $carries-on-left;
    $last--  if $carries-on-right;

    my $row = NX1::UI::Row.new(:$text, :$first, :$last);
    my @lit = lit-columns($lit, $line, $text);
    $row.colour(making-room(@($highlighter.highlights-of($buffer, $line)), $cursor.column, $offered.chars)) with $highlighter;
    $row.light-up(@lit[0], @lit[1]) if @lit.elems;
    $row.paint-over(|offer-columns($text, $cursor.column, $offered.chars), OFFERED) if $offered ne '';
    $row.light-up(screen-width($shown) + FOLD-GAP.chars, screen-width($text)) if $text.chars > $shown.chars;

    return mark(CARRIES-ON-LEFT, $carries-on-left)
         ~ $row.drawn
         ~ mark(CARRIES-ON-RIGHT, $carries-on-right);
}

#| what a line that hides a folded section says after its text: how many
#| lines it hides; nothing for any other line
method !fold-mark-for (Int $line --> Str) {
    my $hidden = $!folds.hidden-under($line);
    return '' if $hidden == 0;
    return FOLD-GAP ~ phrase-counting('fold.hides', $hidden);
}

#| a line with what is on offer put in at a column
sub with-offer (Str $text, Int $column, Str $offer --> Str) {
    return $text if $offer eq '';
    return $text.substr(0, $column) ~ $offer ~ $text.substr($column);
}

#| a line's highlights, moved along to make room for so many characters
#| on offer at a column
sub making-room (@highlights, Int $column, Int $room) {
    return @highlights if $room == 0;

    return @highlights.map(-> $highlight {
        NX1::Syntax::Highlight.new(
            from => $highlight.from >= $column ?? $highlight.from + $room !! $highlight.from,
            to   => $highlight.to   >  $column ?? $highlight.to   + $room !! $highlight.to,
            kind => $highlight.kind,
        )
    }).List;
}

#| the screen columns that what is on offer takes up, as a pair
sub offer-columns (Str $text, Int $column, Int $room) {
    return (screen-column($text, $column), screen-column($text, $column + $room));
}

#| The top line that keeps a line on show. A line just off the screen is
#| scrolled to; one far away is put in the middle, with its surroundings.
sub top-that-shows (Int $line, Int $top, Int $rows --> Int) {
    return $top if $top <= $line < $top + $rows;                    # on show already

    my $is-near = $top - $rows <= $line < $top + 2 * $rows;
    return max(0, $line - $rows div 2) unless $is-near;
    return $line if $line < $top;
    return $line - $rows + 1;
}

#| The first screen column to show so that a column is in view. A line
#| that fits is shown from its start. A longer one is shown in stretches
#| that overlap by a few columns, and the column is never under a mark.
sub left-that-shows (Int $column, Int $columns --> Int) {
    return 0 if $column < $columns - 1;

    my $stretch = max(1, $columns - SIDEWAYS-OVERLAP);
    return ($column - 1) div $stretch * $stretch;
}

#| the mark for a line that carries on, or nothing
sub mark (Str $mark, Bool $is-needed --> Str) {
    return '' unless $is-needed;
    return REVERSE ~ $mark ~ PLAIN;
}

#| is this a blank line that the lit stretch runs through, line break and all?
sub is-blank-and-lit (Str $text, $lit, Int $line --> Bool) {
    return False if $text ne '';
    return False without $lit;
    return False unless $lit.touches($line);
    return $lit.runs-past($line);
}

#| the screen columns of a line that are lit, as a pair; none when the lit
#| stretch of the text does not touch this line
sub lit-columns ($lit, Int $line, Str $text) {
    return () without $lit;
    return () unless $lit.touches($line);

    return (
        screen-column($text, $lit.first-column-on($line)),
        screen-column($text, $lit.last-column-on($line, $text.chars)),
    );
}
