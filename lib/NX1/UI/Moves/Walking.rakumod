# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Editor;
use NX1::Text::Place;
use NX1::Text::Search;
use NX1::Text::Span;
use NX1::Text::Track;
use NX1::UI::Moves::Reviewing;
use NX1::UI::Moves::Steps;
use NX1::UI::Screen;
use NX1::Words;

#| The moves that track a track: on to the next one, and back to the one
#| before. The track in hand is the matches of the last search or, with
#| nothing searched for, the changes made; a key puts one down and takes
#| up the other. Matches lie ahead, and the next one is further down the
#| text. Changes lie behind, and stepping back goes to the latest, then
#| the one made before it. After each step the status line says which
#| step this is, of how many, and where the step after it leads. A track
#| the person has added is a third thing to take up: its steps are
#| walked by NX1::UI::Moves::Steps, across files.
unit class NX1::UI::Moves::Walking;

my constant Place = NX1::Text::Place;
my constant Track = NX1::Text::Track;

has NX1::Editor     $.editor;       # the text, and the cursor in it
has NX1::UI::Screen $.screen;       # where a match is lit and remarks made
has NX1::UI::Moves::Steps $.steps;  # walks the steps of a track the person added
has NX1::UI::Moves::Reviewing $.reviewing;  # shows a change made while the person was away

has Str  $!needle        = '';      # what the matches are of; '' before any search
has Bool $!walks-matches = False;   # is the track in hand the matches? If not, the changes
has Bool $!walks-steps   = False;   # ... or is a track's steps in hand in place of either?

#| a search was made: its matches are the track in hand from now on
method take-up-matches-of (Str $needle) {
    $!needle = $needle;
    self!take-up('matches');
}

#| a track's steps were listed: they are in hand from now on, and the
#| first step is taken to the first of them
method take-up-steps (Str $name, @steps) {
    $!steps.take-up($name, @steps);
    self!take-up('steps');
    self.next-one;
}

#| on to the next one, or back to the one before, round and round
method next-one {
    return $!steps.step(1) if $!walks-steps;
    self!step(&onwards);
}

method previous-one {
    return $!steps.step(-1) if $!walks-steps;
    self!step(&backwards);
}

#| put what is in hand down and take up the next thing there is to
#| walk: the changes, the matches, a track's steps, and round again
method other-track {
    my @kinds = self!kinds-to-walk;
    return $!screen.remark(phrase('remark.only-changes-to-walk')) if @kinds.elems == 1;

    my $now = @kinds.first({ $_ eq self!kind-in-hand }, :k);
    self!take-up(@kinds[($now + 1) % @kinds.elems]);
    self!say-what-is-in-hand;
}

#| what there is to walk: the changes always, the matches once there
#| has been a search, a track's steps once one has been taken up
method !kinds-to-walk {
    my @kinds = 'changes';
    @kinds.push('matches') if $!needle ne '';
    @kinds.push('steps')   if $!steps.has-some;
    return @kinds;
}

method !kind-in-hand (--> Str) {
    return 'steps'   if $!walks-steps;
    return 'matches' if $!walks-matches;
    return 'changes';
}

method !take-up (Str $kind) {
    $!walks-steps   = $kind eq 'steps';
    $!walks-matches = $kind eq 'matches';
}

method !say-what-is-in-hand {
    given self!kind-in-hand {
        when 'steps'   { $!screen.remark(phrase-counting('remark.walking-steps', $!steps.count, name => $!steps.name)) }
        when 'matches' { $!screen.remark(phrase-counting('remark.walking-matches', self!track.length, needle => $!needle)) }
        default        { $!screen.remark(phrase-counting('remark.walking-changes', self!track.length)) }
    }
}

#| take one step along the track in hand, and say where that is
method !step (&direction) {
    my $track = self!track;
    return self!say-there-are-none if $track.is-empty;

    my $step = direction($track, $!editor.cursor);
    $!editor.go-to($step);
    $!screen.light-up(NX1::Text::Span.along($step, $!needle.chars)) if $!walks-matches;
    return if self!shows-a-change-at($track, $step);

    $!screen.remark(phrase(self!words-at($track, $step),
        number => $track.number-of($step),
        count  => $track.length,
        line   => self!leads-from($track, $step).line + 1,
    ));
}

#| on the track of changes, a step at one made while the person was
#| away is shown for review in place of the usual words
method !shows-a-change-at (Track $track, Place $step --> Bool) {
    return False if $!walks-matches;
    return $!reviewing.shows-change-at($step,
        number => $track.number-of($step),
        count  => $track.length,
    );
}

#| the track in hand, as the text stands now
method !track {
    return Track.through(every-match($!editor.buffer, $!needle)) if $!walks-matches;
    return Track.as-made($!editor.places-changed);
}

#| where a step leads: matches on to the next one, changes back to the
#| one made before
method !leads-from (Track $track, Place $step) {
    return $track.step-after($step) if $!walks-matches;
    return $track.step-before($step);
}

method !say-there-are-none {
    return $!screen.remark(phrase('remark.not-found', needle => $!needle)) if $!walks-matches;
    $!screen.remark(phrase('remark.no-changes'));
}

#| the key to the words for a step: the only one, the one at the end of
#| its track, or one with more to come
method !words-at (Track $track, Place $step --> Str) {
    return words-at-a-match($track, $step) if $!walks-matches;
    return 'remark.only-change'     if $track.length == 1;
    return 'remark.at-first-change' if $track.starts-at($step);
    return 'remark.at-change';
}

sub words-at-a-match (Track $track, Place $step --> Str) {
    return 'remark.only-match'    if $track.length == 1;
    return 'remark.at-last-match' if $track.ends-at($step);
    return 'remark.at-match';
}

#| the two ways along a track from a place
sub onwards   (Track $track, Place $from) { return $track.step-after($from) }
sub backwards (Track $track, Place $from) { return $track.step-before($from) }
