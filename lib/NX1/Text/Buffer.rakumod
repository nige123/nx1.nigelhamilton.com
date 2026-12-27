# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Place;

#| The text being edited, held as its lines. There is always at least one
#| line, and a line never holds its own line break: a break is the gap
#| between two lines. Text going in or out says a break as "\n".
unit class NX1::Text::Buffer;

my constant Place = NX1::Text::Place;

has @.lines;

# The first line changed since anyone last asked, and no line once they
# have. A new text is all change, so it starts at the top.
has $!first-change = 0;

submethod TWEAK {
    @!lines.push('') unless @!lines.elems;
}

method line-count (--> Int) {
    return @!lines.elems;
}

#| The first line changed since this was last asked, for whoever keeps
#| something worked out from the lines above; no line when none has.
method take-first-change {
    my $line = $!first-change;
    $!first-change = Int;
    return $line;
}

method !changed-from (Int $line) {
    $!first-change = $line without $!first-change;
    $!first-change = min($!first-change, $line);
}

#| the text of one line
method line (Int $line --> Str) {
    return @!lines[$line];
}

#| a copy of the lines from one to another, both included
method lines-between (Int $first, Int $last) {
    my @copy = @!lines[$first .. $last];
    return @copy;
}

#| the very start of the text
method start {
    return Place.at(0, 0);
}

#| the very end of the text
method end {
    return self.end-of-line(@!lines.end);
}

#| the place after the last character of a line
method end-of-line (Int $line) {
    return Place.at($line, @!lines[$line].chars);
}

#| the real place nearest to a line and column that may be off the text
method nearest-to (Int $line, Int $column) {
    my $real-line = min(max($line, 0), @!lines.end);
    return Place.at($real-line, min(max($column, 0), @!lines[$real-line].chars));
}

#| the place one character back, crossing to the line above at a line's
#| start; the start of the text is its own neighbour
method place-before (Place $place) {
    return Place.at($place.line, $place.column - 1) if $place.column > 0;
    return $place if $place.line == 0;
    return self.end-of-line($place.line - 1);
}

#| the place one character on, crossing to the line below at a line's end;
#| the end of the text is its own neighbour
method place-after (Place $place) {
    return Place.at($place.line, $place.column + 1) if $place.column < @!lines[$place.line].chars;
    return $place if $place.line == @!lines.end;
    return Place.at($place.line + 1, 0);
}

#| the text from one place up to another
method text-between (Place $from, Place $to --> Str) {
    my $first = @!lines[$from.line];
    return $first.substr($from.column, $to.column - $from.column) if $from.line == $to.line;

    my @parts = $first.substr($from.column);
    @parts.append(@!lines[$from.line + 1 .. $to.line - 1]);
    @parts.push(@!lines[$to.line].substr(0, $to.column));
    return @parts.join("\n");
}

#| Put text in at a place, and say where it ends. The end is measured from
#| the line as it now stands: an accent typed after a letter joins it, and
#| the line grows by no characters at all.
method insert (Place $at, Str $text) {
    my $line   = @!lines[$at.line];
    my @pieces = $text.split("\n");
    @pieces[0] = $line.substr(0, $at.column) ~ @pieces[0];

    my $end = Place.at($at.line + @pieces.end, @pieces[@pieces.end].chars);
    @pieces[@pieces.end] ~= $line.substr($at.column);
    @!lines.splice($at.line, 1, @pieces);
    self!changed-from($at.line);
    return $end;
}

#| take out the text from one place up to another, and hand it back
method remove (Place $from, Place $to --> Str) {
    my $removed = self.text-between($from, $to);
    my $joined  = @!lines[$from.line].substr(0, $from.column) ~ @!lines[$to.line].substr($to.column);
    @!lines.splice($from.line, $to.line - $from.line + 1, $joined);
    self!changed-from($from.line);
    return $removed;
}

#| swap a run of whole lines for others: how a change is taken back
method replace-lines (Int $first, Int $count, @with) {
    @!lines.splice($first, $count, @with);
    self!changed-from($first);
}
