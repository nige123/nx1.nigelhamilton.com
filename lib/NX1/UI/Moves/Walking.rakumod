# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Editor;
use NX1::Text::Place;
use NX1::Text::Search;
use NX1::Text::Span;
use NX1::Text::Trail;
use NX1::UI::Screen;
use NX1::Words;

#| The moves that walk a trail: on to the next one, and back to the one
#| before. The trail in hand is the matches of the last search or, with
#| nothing searched for, the places the text has been changed; a key puts
#| one down and takes up the other. After each step the status line says
#| which stop this is, of how many, and where the next one is.
unit class NX1::UI::Moves::Walking;

my constant Place = NX1::Text::Place;
my constant Trail = NX1::Text::Trail;

has NX1::Editor     $.editor;       # the text, and the cursor in it
has NX1::UI::Screen $.screen;       # where a match is lit and remarks made

has Str  $!needle        = '';      # what the matches are of; '' before any search
has Bool $!walks-matches = False;   # is the trail in hand the matches? If not, the changes

#| a search was made: its matches are the trail in hand from now on
method take-up-matches-of (Str $needle) {
    $!needle        = $needle;
    $!walks-matches = True;
}

#| on to the next one, or back to the one before, round and round
method next-one     { self!step(&onwards) }
method previous-one { self!step(&backwards) }

#| put the trail in hand down and take up the other one
method other-trail {
    return $!screen.remark(phrase('remark.only-changes-to-walk')) if $!needle eq '';

    $!walks-matches = not $!walks-matches;
    my $count = self!trail.length;
    return $!screen.remark(phrase-counting('remark.walking-matches', $count, needle => $!needle)) if $!walks-matches;
    $!screen.remark(phrase-counting('remark.walking-changes', $count));
}

#| take one step along the trail in hand, and say where that is
method !step (&direction) {
    my $trail = self!trail;
    return self!say-there-are-none if $trail.is-empty;

    my $stop = direction($trail, $!editor.cursor);
    $!editor.go-to($stop);
    $!screen.light-up(NX1::Text::Span.along($stop, $!needle.chars)) if $!walks-matches;
    $!screen.remark(phrase(self!words-at($trail, $stop),
        number => $trail.number-of($stop),
        count  => $trail.length,
        line   => $trail.stop-after($stop).line + 1,
    ));
}

#| the trail in hand, as the text stands now
method !trail {
    return Trail.through(every-match($!editor.buffer, $!needle)) if $!walks-matches;
    return Trail.through($!editor.places-changed);
}

method !say-there-are-none {
    return $!screen.remark(phrase('remark.not-found', needle => $!needle)) if $!walks-matches;
    $!screen.remark(phrase('remark.no-changes'));
}

#| the key to the words for a stop: the only one, the last one, or one
#| with more after it
method !words-at (Trail $trail, Place $stop --> Str) {
    my $kind = $!walks-matches ?? 'match' !! 'change';
    return 'remark.only-' ~ $kind    if $trail.length == 1;
    return 'remark.at-last-' ~ $kind if $trail.ends-at($stop);
    return 'remark.at-' ~ $kind;
}

#| the two ways along a trail from a place
sub onwards   (Trail $trail, Place $from) { return $trail.stop-after($from) }
sub backwards (Trail $trail, Place $from) { return $trail.stop-before($from) }
