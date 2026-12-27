# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Editor;
use NX1::Editor::Replacement;
use NX1::Text::Place;
use NX1::Text::Span;
use NX1::UI::Asker;
use NX1::UI::Deeds::Walking;
use NX1::UI::Screen;
use NX1::Words;

#| The deeds that find: searching forwards and backwards, replacing match
#| by match, and going to a line. A search's matches are a trail, and the
#| walking of it is NX1::UI::Deeds::Walking's. A deed that a key is bound
#| to is a method that takes nothing, named in the keymap.
unit class NX1::UI::Deeds::Finding;

my constant Place = NX1::Text::Place;

has NX1::Editor     $.editor;       # the text, and the cursor in it
has NX1::UI::Screen $.screen;       # where matches are lit and remarks made
has NX1::UI::Asker  $.asker;        # asks what to look for

has NX1::UI::Deeds::Walking $.walking;      # walks from match to match

has Str $!needle = '';              # what was last searched for

#| ask what to look for, and go to the next place it is
method where-is {
    my $typed = $!asker.ask(self!search-question);
    return $!asker.cancelled without $typed;

    $!needle = $typed if $typed ne '';          # Enter alone looks for the last thing again
    self.find-next;
}

#| go to the next match of what was last looked for
method find-next {
    return self!say-there-is-nothing-to-find if $!needle eq '';

    $!walking.take-up-matches-of($!needle);
    $!walking.next-one;
}

#| go to the match before
method find-previous {
    return self!say-there-is-nothing-to-find if $!needle eq '';

    $!walking.take-up-matches-of($!needle);
    $!walking.previous-one;
}

#| ask what to look for and what to put in its place, then go from match
#| to match asking whether to replace each one
method replace {
    my $needle = $!asker.ask(phrase('ask.replace-what'));
    return $!asker.cancelled without $needle;
    return $!asker.cancelled if $needle eq '';

    my $with = $!asker.ask(phrase('ask.replace-with'));
    return $!asker.cancelled without $with;

    my $walk = NX1::Editor::Replacement.new(
        editor => $!editor,
        needle => $needle,
        with   => $with,
    );
    self!replace-along($walk);
    $!screen.go-quiet;
    $!screen.remark(phrase-counting('remark.replaced', $walk.replaced));
}

#| ask for a line, and a column if wanted, and go there
method go-to-line {
    my $typed = $!asker.ask(phrase('ask.line-and-column'));
    return $!asker.cancelled without $typed;

    my $place = Place.named-by($typed);
    return $!screen.remark(phrase('remark.not-a-line')) without $place;
    $!editor.go-to($place);
}

method !say-there-is-nothing-to-find {
    $!screen.remark(phrase('remark.nothing-to-find'));
}

#| the question for a search: it offers the last thing looked for
method !search-question (--> Str) {
    return phrase('ask.search') if $!needle eq '';
    return phrase('ask.search-again', needle => $!needle);
}

#| go from match to match: each is lit up and asked about, until the
#| person says to replace all the rest, or to stop
method !replace-along (NX1::Editor::Replacement $walk) {
    my $asks-each = True;
    while $walk.find-next {
        my $choice = $asks-each ?? self!ask-about-match($walk) !! 'yes';
        last if $choice eq 'cancel';

        $asks-each = False if $choice eq 'all';
        if $choice eq 'no' { $walk.pass-it-by }
        else               { $walk.replace-it }
    }
}

#| light a match up and ask whether to replace it
method !ask-about-match (NX1::Editor::Replacement $walk --> Str) {
    $!screen.light-up(NX1::Text::Span.along($walk.match, $walk.needle.chars));
    return $!asker.choose(phrase('ask.replace-this'), or-all => True);
}
