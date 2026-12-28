# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Place;

#| A trail: places in the text, walked a stop at a time, on or back, and
#| round again at either end. There are two kinds. Places to be worked
#| down, such as the matches of a search, are in the order they come in
#| the text, and the next one is the one further on. Places left behind,
#| such as the changes made, are in the order they were made, and
#| stepping back goes to the one made before: the latest first.
unit class NX1::Text::Trail;

my constant Place = NX1::Text::Place;

has @.stops;                        # the places: in the order of the text, or the order made
has Bool $.is-as-made = False;      # are they in the order they were made?

#| the trail through some places, in the order they come in the text
method through (@places) {
    my @stops = @places.sort(-> $a, $b { $a.line <=> $b.line || $a.column <=> $b.column });
    return self.new(:@stops);
}

#| the trail some places make in the order they were made, oldest first
method as-made (@places) {
    return self.new(
        stops      => @places,
        is-as-made => True,
    );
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
    return self!made-after($from) if $!is-as-made;
    return @!stops.first({ $from.is-before($_) }) // @!stops[0];
}

#| the stop back from a place: the last one before it, or round to the
#| last of all
method stop-before (Place $from) {
    return Place if self.is-empty;
    return self!made-before($from) if $!is-as-made;
    return @!stops.reverse.first({ .is-before($from) }) // @!stops[@!stops.end];
}

#| On a trail as made, the stop made before the one a place is at.
#| From a place off the trail it is the latest, and from the oldest it
#| is round to the latest again.
method !made-before (Place $from) {
    my $number = self.number-of($from);
    return @!stops[@!stops.end] if $number < 2;
    return @!stops[$number - 2];
}

#| ... and the stop made after it: from a place off the trail the
#| oldest, and from the latest round to the oldest again
method !made-after (Place $from) {
    my $number = self.number-of($from);
    return @!stops[0] if $number == @!stops.elems;
    return @!stops[$number];
}

#| which stop a place is, counted from 1; 0 for a place that is not a stop
method number-of (Place $place --> Int) {
    for @!stops.kv -> $index, $stop {
        return $index + 1 if $stop.is-at($place);
    }
    return 0;
}

#| is this place the first stop, with only the way round before it?
method starts-at (Place $place --> Bool) {
    return False if self.is-empty;
    return @!stops[0].is-at($place);
}

#| is this place the last stop, with only the way round after it?
method ends-at (Place $place --> Bool) {
    return False if self.is-empty;
    return @!stops[@!stops.end].is-at($place);
}
