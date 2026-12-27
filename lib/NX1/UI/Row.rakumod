# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;
use NX1::Text::Columns;
use NX1::UI::Paint;

#| One row of the text area: what a line shows between two screen columns,
#| with its syntax highlighted and what a search found lit up.
unit class NX1::UI::Row;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::REVERSE as a call when an operator follows it.
my constant REVERSE = NX1::Settings::REVERSE;
my constant PLAIN   = NX1::Settings::PLAIN;
my constant COLOURS = NX1::Settings::HIGHLIGHT-COLOURS;

has Str $.text;         # the line
has Int $.first;        # the first screen column on show
has Int $.last;         # the screen column after the last on show

has @!paints;           # the stretches drawn in a way of their own, in order, none over another

#| colour the line's highlights, each in the colour of its kind
method colour (@highlights) {
    for @highlights -> $highlight {
        my $colour = COLOURS{$highlight.kind};
        next without $colour;                               # a kind with no colour is drawn plain

        my $from = screen-column($!text, $highlight.from);
        my $to   = screen-column($!text, $highlight.to);
        self!add(NX1::UI::Paint.new(:$from, :$to, how => $colour));
    }
}

#| light up the row between two screen columns, over any colour there
method light-up (Int $from, Int $to) {
    self.paint-over($from, $to, REVERSE);
}

#| draw the row between two screen columns in a way of its own, in place
#| of any colour there
method paint-over (Int $from, Int $to, Str $how) {
    my $over = self!on-show(NX1::UI::Paint.new(:$from, :$to, :$how));
    return if $over.is-empty;

    my @before = @!paints.grep({ .from < $over.from }).map({ .ending-by($over.from) });
    my @after  = @!paints.grep({ .to > $over.to }).map({ .starting-from($over.to) });
    @!paints   = (|@before, $over, |@after);
}

#| the row as the terminal is to draw it
method drawn (--> Str) {
    my $drawn = '';
    my $at    = $!first;
    for @!paints -> $paint {
        $drawn ~= drawn-between($!text, $at, $paint.from)
                ~ $paint.how ~ drawn-between($!text, $paint.from, $paint.to) ~ PLAIN;
        $at = $paint.to;
    }
    return $drawn ~ drawn-between($!text, $at, $!last);
}

#| keep the part of a paint that is on show, if any of it is
method !add (NX1::UI::Paint $paint) {
    my $on-show = self!on-show($paint);
    @!paints.push($on-show) unless $on-show.is-empty;
}

#| the part of a paint between the row's first and last columns
method !on-show (NX1::UI::Paint $paint) {
    return $paint.starting-from($!first).ending-by($!last);
}
