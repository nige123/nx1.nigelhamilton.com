# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Editor;
use NX1::Text::Completion;
use NX1::Text::Place;
use NX1::UI::Screen;
use NX1::Words;

#| The deed that completes: Tab finishes the word being typed with a word
#| from the text around it, and Tab again swaps that for the next one.
#| After the last comes the word as it was typed, and then round again.
#| Where there is nothing to complete, Tab is a tab.
#|
#| While a word is being typed, the first completion is on offer: the
#| screen shows the rest of it ahead of the cursor.
unit class NX1::UI::Deeds::Completing;

my constant Place = NX1::Text::Place;

has NX1::Editor     $.editor;       # the text, and the cursor in it
has NX1::UI::Screen $.screen;       # where remarks are made

has @!words;                        # the completions being gone through, then the word as typed
has Int $!chosen = 0;               # which of them is in the text
has $!starts-at;                    # the place the word starts at
has Str $!standing = '';            # the word as this deed last left it in the text

#| finish the word being typed, or swap the last completion for the next one
method complete {
    return self!choose($!chosen + 1) if self!has-just-completed;

    my @completions = completions-at($!editor.buffer, $!editor.cursor);
    return $!editor.insert-tab unless @completions.elems;

    my $stem    = stem-before($!editor.buffer, $!editor.cursor);
    my $cursor  = $!editor.cursor;
    @!words     = (|@completions, $stem);
    $!starts-at = Place.at($cursor.line, $cursor.column - $stem.chars);
    $!standing  = $stem;
    self!choose(0);
}

#| The rest of the word on offer, to show ahead of the cursor: only while
#| a word is being typed, and not straight after a completion.
method offer (--> Str) {
    return '' unless $!editor.is-typing;
    return '' if self!has-just-completed;

    my $word = first-completion-at($!editor.buffer, $!editor.cursor);
    return '' if $word eq '';
    return $word.substr(stem-before($!editor.buffer, $!editor.cursor).chars);
}

#| put one of the words in the text in place of the one standing there
method !choose (Int $which) {
    $!chosen = $which % @!words.elems;
    my $word = @!words[$!chosen];

    $!editor.replace($!starts-at, $!standing.chars, $word);
    $!standing = $word;
    $!screen.remark(self!words-about($word));
}

#| Is the word this deed last put in still standing, with the cursor
#| straight after it? Then Tab goes on to the next one.
method !has-just-completed (--> Bool) {
    return False unless @!words.elems;

    my $cursor = $!editor.cursor;
    return False unless $cursor.is-at(Place.at($!starts-at.line, $!starts-at.column + $!standing.chars));
    return $!editor.buffer.line($cursor.line).substr($!starts-at.column, $!standing.chars) eq $!standing;
}

#| what to say about the word now in the text
method !words-about (Str $word --> Str) {
    my $count = @!words.elems - 1;          # the last is the word as it was typed
    return phrase('remark.back-to-typed') if $!chosen == $count;
    return phrase('remark.completed-only', :$word) if $count == 1;
    return phrase('remark.completed', :$word, number => $!chosen + 1, :$count);
}
