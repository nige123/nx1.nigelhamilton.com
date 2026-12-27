# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Editor;
use NX1::Text::Place;
use NX1::Text::Search;

#| A walk through every match of some words, once each: on from the cursor
#| to the end of the text, then round from the top to where it began. At
#| each match the caller says whether to replace it or pass it by.
unit class NX1::Editor::Replacement;

my constant Place = NX1::Text::Place;

has NX1::Editor $.editor;
has Str $.needle;               # the words looked for
has Str $.with;                 # what replaces them

has Int $.replaced = 0;         # how many have been replaced so far
has $.match;                    # where the match being asked about starts

has $!look-from;                # where the next look begins
has $!began-at;                 # where the walk began: reaching it again ends the walk
has Bool $!has-gone-round = False;

submethod TWEAK {
    $!look-from = $!editor.cursor;
    $!began-at  = $!editor.cursor;
}

#| Move the cursor to the next match. False when every match has been met.
method find-next (--> Bool) {
    $!match = self!next-match;
    return False without $!match;

    $!editor.go-to($!match);
    return True;
}

#| replace the match the cursor is on
method replace-it {
    $!editor.replace($!match, $!needle.chars, $!with);
    $!look-from = $!editor.cursor;                  # look on from after what went in
    self!keep-the-start-in-step;
    $!replaced++;
}

#| leave the match the cursor is on as it is
method pass-it-by {
    $!look-from = Place.at($!match.line, $!match.column + 1);
}

#| the next match not yet met, or no place when the walk is over
method !next-match {
    my $found = find-from($!editor.buffer, $!needle, $!look-from);
    return $found if self!is-still-to-meet($found);
    return Place if $!has-gone-round;               # round once: that is every match

    $!has-gone-round = True;
    $!look-from      = $!editor.buffer.start;
    return self!next-match;
}

#| has the walk yet to reach this match?
method !is-still-to-meet ($found --> Bool) {
    return False without $found;
    return True unless $!has-gone-round;
    return $found.is-before($!began-at);
}

#| A replacement on the line the walk began on, made after going round,
#| lies before the start and moves it along: keep the start where its
#| words now are.
method !keep-the-start-in-step {
    return unless $!has-gone-round;
    return unless $!match.line == $!began-at.line;

    $!began-at = Place.at($!began-at.line, $!began-at.column + $!with.chars - $!needle.chars);
}
