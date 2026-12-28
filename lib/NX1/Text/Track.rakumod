# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Place;

#| A track: places in the text, walked a step at a time, on or back, and
#| round again at either end. There are two kinds. Places to be worked
#| down, such as the matches of a search, are in the order they come in
#| the text, and the next one is the one further on. Places left behind,
#| such as the changes made, are in the order they were made, and
#| stepping back goes to the one made before: the latest first.
unit class NX1::Text::Track;

my constant Place = NX1::Text::Place;

has @.steps;                        # the places: in the order of the text, or the order made
has Bool $.is-as-made = False;      # are they in the order they were made?

#| the track through some places, in the order they come in the text
method through (@places) {
    my @steps = @places.sort(-> $a, $b { $a.line <=> $b.line || $a.column <=> $b.column });
    return self.new(:@steps);
}

#| the track some places make in the order they were made, oldest first
method as-made (@places) {
    return self.new(
        steps      => @places,
        is-as-made => True,
    );
}

#| has it no steps at all?
method is-empty (--> Bool) {
    return @!steps.elems == 0;
}

#| how many steps it has
method length (--> Int) {
    return @!steps.elems;
}

#| the next step on from a place: the first one after it, or round to the
#| first of all; no place on an empty track
method step-after (Place $from) {
    return Place if self.is-empty;
    return self!made-after($from) if $!is-as-made;
    return @!steps.first({ $from.is-before($_) }) // @!steps[0];
}

#| the step back from a place: the last one before it, or round to the
#| last of all
method step-before (Place $from) {
    return Place if self.is-empty;
    return self!made-before($from) if $!is-as-made;
    return @!steps.reverse.first({ .is-before($from) }) // @!steps[@!steps.end];
}

#| On a track as made, the step made before the one a place is at.
#| From a place off the track it is the latest, and from the oldest it
#| is round to the latest again.
method !made-before (Place $from) {
    my $number = self.number-of($from);
    return @!steps[@!steps.end] if $number < 2;
    return @!steps[$number - 2];
}

#| ... and the step made after it: from a place off the track the
#| oldest, and from the latest round to the oldest again
method !made-after (Place $from) {
    my $number = self.number-of($from);
    return @!steps[0] if $number == @!steps.elems;
    return @!steps[$number];
}

#| which step a place is, counted from 1; 0 for a place that is not a step
method number-of (Place $place --> Int) {
    for @!steps.kv -> $index, $step {
        return $index + 1 if $step.is-at($place);
    }
    return 0;
}

#| is this place the first step, with only the way round before it?
method starts-at (Place $place --> Bool) {
    return False if self.is-empty;
    return @!steps[0].is-at($place);
}

#| is this place the last step, with only the way round after it?
method ends-at (Place $place --> Bool) {
    return False if self.is-empty;
    return @!steps[@!steps.end].is-at($place);
}
