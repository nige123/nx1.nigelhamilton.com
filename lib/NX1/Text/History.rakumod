# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Change;

#| The changes made to the text, in order, so each can be taken back and
#| made again. It also knows whether the text has changed since it was last
#| saved: that is what "Modified" in the title bar means.
unit class NX1::Text::History;

has @!made;                     # changes that can be taken back, oldest first
has @!taken-back;               # changes that can be made again
has Int $!last-serial  = 0;     # every change gets the next number
has Int $!saved-serial = 0;     # the newest change when the text was saved; 0 is "none yet"
has @!changed-earlier;          # places changed before this sitting began, as the text stood when it was read

#| Remember a change. One that carries on the run before it (more typing on
#| the same line) joins that change, so a run is undone in one go.
method remember (NX1::Text::Change $change, Bool :$carries-on = False) {
    @!taken-back = ();

    my $kept = $change;
    $kept = @!made.pop.followed-by($change) if $carries-on and self!can-join($change);
    $kept.serial = ++$!last-serial;
    @!made.push($kept);
}

#| the newest change, handed back to be undone; none when there is none
method take-back {
    return NX1::Text::Change unless @!made.elems;

    my $change = @!made.pop;
    @!taken-back.push($change);
    return $change;
}

#| the change most recently undone, handed back to be made again
method make-again {
    return NX1::Text::Change unless @!taken-back.elems;

    my $change = @!taken-back.pop;
    @!made.push($change);
    return $change;
}

#| the text came already changed at these places: they count as changed
method begin-with-places (@places) {
    @!changed-earlier = @places;
}

#| The places the text stands changed at, where each is now: a later
#| change above a place moves it down or up, and a later change to its
#| own line takes its place. A change that was undone left no place.
method places-changed {
    my @places = @!changed-earlier;
    for @!made -> $change {
        @places = @places.map({ $change.where-it-leaves($_) }).grep({ .defined });
        @places.push($change.cursor-after);
    }
    return @places.List;
}

#| Which of the places the text came changed at is on a line now: its
#| number among them, the latest made first. None when none is there.
method earlier-place-on (Int $line) {
    for @!changed-earlier.keys.reverse -> $number {
        my $now = self!where-now(@!changed-earlier[$number]);
        return $number if $now.defined and $now.line == $line;
    }
    return Int;
}

#| where a place the text came with is now, after every change made
#| since; no place when one of them took its line
method !where-now ($place) {
    my $now = $place;
    for @!made -> $change {
        $now = $change.where-it-leaves($now);
        return $now without $now;
    }
    return $now;
}

#| the text as it stands now is what is on disk
method mark-saved {
    $!saved-serial = self!newest-serial;
}

#| has the text changed since it was saved?
method has-unsaved-changes (--> Bool) {
    return self!newest-serial != $!saved-serial;
}

#| the number of the newest change still made; 0 when there is none
method !newest-serial (--> Int) {
    return 0 unless @!made.elems;
    return @!made[@!made.end].serial;
}

#| May this change join the one before it? Both must keep to the same one
#| line, and the one before must not be what was saved: joining it would
#| lose the saved text as a point to undo back to.
method !can-join (NX1::Text::Change $change --> Bool) {
    return False unless @!made.elems;

    my $last = @!made[@!made.end];
    return False if $last.serial == $!saved-serial;
    return False unless $last.line == $change.line;
    return False unless $last.keeps-to-one-line;
    return $change.keeps-to-one-line;
}
