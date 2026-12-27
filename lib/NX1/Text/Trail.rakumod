# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Place;

#| A trail: places in the text to be worked down, in the order they come
#| in it. It is walked a stop at a time, on or back, and it goes round:
#| after the last stop comes the first.
unit class NX1::Text::Trail;

my constant Place = NX1::Text::Place;

has @.stops;        # the places, in the order they come in the text

#| the trail through some places, whatever order they are given in
method through (@places) {
    my @stops = @places.sort(-> $a, $b { $a.line <=> $b.line || $a.column <=> $b.column });
    return self.new(:@stops);
}

#| has it no stops at all?
method is-empty (--> Bool) {
    return @!stops.elems == 0;
}

#| how many stops it has
method length (--> Int) {
    return @!stops.elems;
}

#| the next stop on from a place: the first one after it, or round to the
#| first of all; no place on an empty trail
method stop-after (Place $from) {
    return Place if self.is-empty;
    return @!stops.first({ $from.is-before($_) }) // @!stops[0];
}

#| the stop back from a place: the last one before it, or round to the
#| last of all
method stop-before (Place $from) {
    return Place if self.is-empty;
    return @!stops.reverse.first({ .is-before($from) }) // @!stops[@!stops.end];
}

#| which stop a place is, counted from 1; 0 for a place that is not a stop
method number-of (Place $place --> Int) {
    for @!stops.kv -> $index, $stop {
        return $index + 1 if $stop.is-at($place);
    }
    return 0;
}

#| is this place the last stop, with only the way round after it?
method ends-at (Place $place --> Bool) {
    return False if self.is-empty;
    return @!stops[@!stops.end].is-at($place);
}
