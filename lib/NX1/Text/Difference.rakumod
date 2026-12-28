# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Change;
use NX1::Text::Place;

#| The difference between a text before and after: the one change that
#| turns the first into the second, kept to the fewest lines. The lines
#| that are the same at the start and at the end are left out of it.
unit module NX1::Text::Difference;

#| the change from some lines to others; no change when they are the same
sub change-between (@was, @now) is export {
    my $shorter       = min(@was.elems, @now.elems);
    my $same-at-start = same-from-the-start(@was, @now, $shorter);
    return NX1::Text::Change if $same-at-start == @was.elems == @now.elems;

    my $same-at-end = same-from-the-end(@was, @now, $shorter - $same-at-start);
    my $at          = NX1::Text::Place.at($same-at-start, 0);
    return NX1::Text::Change.new(
        line          => $same-at-start,
        before        => middle-of(@was, $same-at-start, $same-at-end),
        after         => middle-of(@now, $same-at-start, $same-at-end),
        cursor-before => $at,
        cursor-after  => $at,
    );
}

#| how many lines two texts open with that are the same, up to a limit
sub same-from-the-start (@was, @now, Int $limit --> Int) {
    my $count = 0;
    $count++ while $count < $limit and @was[$count] eq @now[$count];
    return $count;
}

#| how many lines two texts close with that are the same, up to a limit
sub same-from-the-end (@was, @now, Int $limit --> Int) {
    my $count = 0;
    $count++ while $count < $limit and @was[@was.end - $count] eq @now[@now.end - $count];
    return $count;
}

#| some lines without so many at the start and so many at the end
sub middle-of (@lines, Int $skipped, Int $left-off) {
    my @middle = @lines[$skipped .. @lines.end - $left-off];
    return @middle;
}
