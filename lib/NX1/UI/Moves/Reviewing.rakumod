# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Document::Journal::Entry;
use NX1::Editor;
use NX1::Text::Place;
use NX1::UI::Screen;
use NX1::Words;

#| Reviews the changes that were made to a file from the command line
#| while the person was away. When they step back to one, it is shown:
#| which move made it, who asked and why on the status line, and what
#| went and what came under it. For the key after that, undo takes that
#| one change back, as a change of the person's own that undo then puts
#| back again. A change whose lines have been edited since is not shown:
#| it is no longer the change that was made.
unit class NX1::UI::Moves::Reviewing;

my constant Entry = NX1::Document::Journal::Entry;

has NX1::Editor     $.editor;       # the text, and the places it came changed at
has NX1::UI::Screen $.screen;       # where a change is shown

has @!entries;          # the changes made while away, in the order of the places the editor was given
has $!shown;            # the one the last key stopped at, paired with its line now
has $!on-offer;         # ... which is on offer to be taken back for this key, and no longer

#| the text came with these changes made: each can be shown at its step
method take-up (@entries) {
    @!entries  = @entries;
    $!shown    = Nil;
    $!on-offer = Nil;
}

#| a key was pressed: what the last one showed is on offer for this one
method a-key-was-pressed {
    $!on-offer = $!shown;
    $!shown    = Nil;
}

#| is a change on offer to be taken back?
method offers-a-change (--> Bool) {
    return $!on-offer.defined;
}

#| Show the change a step is at, when it is one made while the person
#| was away and still stands as it was made. False when there is none
#| to show: the step is then an ordinary one.
method shows-change-at (NX1::Text::Place $step, Int :$number, Int :$count --> Bool) {
    my $entry = self!entry-at($step);
    return False without $entry;
    return False unless self!still-stands($entry, $step.line);

    $!shown = Pair.new($entry, $step.line);
    $!screen.show-under(went-and-came($entry));
    $!screen.remark(phrase('remark.at-reviewed-change',
        :$number,
        :$count,
        move => $entry.move,
        who  => who-and-why($entry),
    ));
    return True;
}

#| take back the one change on offer: its lines go back as they were
method take-back-change {
    my $entry = $!on-offer.key;
    my @back  = $entry.change.before.elems ?? $entry.change.before !! self!what-is-left-without($entry);

    $!editor.swap-lines($!on-offer.value, $entry.change.after.elems, @back);
    $!screen.remark(phrase('remark.took-back-change', move => $entry.move, who => who-and-why($entry)));
}

# ----------------------------------------------------------------- private

#| the change made while away that a step is at; none when it is at none
method !entry-at (NX1::Text::Place $step) {
    my $which = $!editor.earlier-change-at($step);
    return Entry without $which;
    return Entry if $which > @!entries.end;
    return @!entries[$which];
}

#| are the lines a change made still in the text, as it made them?
method !still-stands (Entry $entry, Int $line --> Bool) {
    my @made = $entry.change.after;
    my $last = $line + @made.elems - 1;
    return False if $last >= $!editor.buffer.line-count;
    return $!editor.buffer.lines-between($line, $last).join("\n") eq @made.join("\n");
}

#| A change that only added lines is taken back by taking them out. A
#| text is never left with no line at all: one empty line stays.
method !what-is-left-without (Entry $entry) {
    return ('',) if $entry.change.after.elems == $!editor.buffer.line-count;
    return ();
}

#| who made a change, and why, as far as they said
sub who-and-why (Entry $entry --> Str) {
    my $who = $entry.by eq ''      ?? '' !! phrase('review.by', by => $entry.by);
    my $why = $entry.because eq '' ?? '' !! phrase('review.because', because => $entry.because);
    return $who ~ $why;
}

#| what went and what came, a line of each: the first, and how many more
sub went-and-came (Entry $entry) {
    return (
        line-of(phrase('review.went'), $entry.change.before),
        line-of(phrase('review.came'), $entry.change.after),
    );
}

sub line-of (Str $mark, @lines --> Str) {
    return $mark ~ phrase('review.no-lines') unless @lines.elems;
    return $mark ~ @lines[0] if @lines.elems == 1;
    return $mark ~ @lines[0] ~ phrase('review.and-more', count => @lines.elems - 1);
}
