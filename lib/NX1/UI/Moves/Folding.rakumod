# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Editor;
use NX1::Text::Place;
use NX1::Text::Sections;
use NX1::UI::Folds;
use NX1::UI::Keymap;
use NX1::UI::Screen;
use NX1::Words;

#| The moves that fold: folding away the section at the cursor and opening
#| it again, and the same for every section at once. It also keeps the
#| folds true after every other move: folds move with their lines, a fold
#| whose line is changed opens, and the cursor is never left on a line
#| that is hidden.
unit class NX1::UI::Moves::Folding;

my constant Place = NX1::Text::Place;

has NX1::Editor     $.editor;       # the text, and the cursor in it
has NX1::UI::Screen $.screen;       # where remarks are made
has NX1::UI::Folds  $.folds;        # what is folded away: the view's own folds

#| Fold away the section at the cursor: the one its line opens, or else
#| the one its line is in. On a line that is folded, open it again.
method fold {
    my $line = $!editor.cursor.line;
    return self!open($line) if $!folds.is-folded($line);

    my $opener = self!opener-for($line);
    return $!screen.remark(phrase('remark.nothing-to-fold')) without $opener;

    $!folds.fold($opener);
    self!look-again;
    $!editor.go-to(Place.at($opener, $!editor.cursor.column)) if $opener != $line;
    $!screen.remark(phrase-counting('remark.folded', $!folds.hidden-under($opener), key => labels-for('fold')[0]));
}

#| fold away every outermost section, or open them all when any is folded
method fold-all {
    return self!open-all if $!folds.has-any;

    my @openers = outermost-sections($!editor.buffer);
    return $!screen.remark(phrase('remark.nothing-to-fold')) unless @openers.elems;

    $!folds.fold($_) for @openers;
    self!look-again;
    self!move-out-of-hiding;
    $!screen.remark(phrase-counting('remark.folded-all', @openers.elems, key => labels-for('fold-all')[0]));
}

#| After any key: tell the folds which lines changed, and see that the
#| cursor is on show. A move of the cursor that lands on a hidden line steps over the
#| fold; anything else that lands there (a search, an undo) opens it.
method settle-after (Str $move, Place $was-at) {
    for $!editor.take-line-changes -> $change {
        $!folds.lines-changed($change[0], $change[1], $change[2]);
    }
    return unless $!folds.has-any;

    self!look-again;
    return self!step-over($move, $was-at) if goes-somewhere($move);
    self!open-what-hides-the-cursor;
}

# ----------------------------------------------------------------- private

method !open (Int $line) {
    $!folds.open($line);
    $!screen.remark(phrase('remark.opened-fold'));
}

method !open-all {
    $!folds.open-all;
    $!screen.remark(phrase('remark.opened-all-folds'));
}

#| the line whose section is to fold: this one when it opens a section,
#| or else the one that opens the section it is in
method !opener-for (Int $line) {
    return $line if opens-a-section($!editor.buffer, $line);
    return line-that-opens-section-around($!editor.buffer, $line);
}

#| have the folds work out again what each hides
method !look-again {
    $!folds.look-at($!editor.buffer);
}

#| a cursor on a line just folded away goes to the line that hides it
method !move-out-of-hiding {
    my $opener = $!folds.opener-hiding($!editor.cursor.line);
    $!editor.go-to(Place.at($opener, 0)) with $opener;
}

#| Step over the fold a move landed in: on past its last line when the
#| move went onwards, and back to the line that opens it when it went back.
method !step-over (Str $move, Place $was-at) {
    my $cursor = $!editor.cursor;
    my $opener = $!folds.opener-hiding($cursor.line);
    return without $opener;

    my $after = $opener + $!folds.hidden-under($opener) + 1;
    my $goes-on = ($was-at.is-before($cursor) and $after < $!editor.buffer.line-count);
    return $!editor.go-to(Place.at($after, $cursor.column)) if $goes-on;
    return $!editor.go-to($!editor.buffer.end-of-line($opener)) if $move.ends-with('left');
    $!editor.go-to(Place.at($opener, $cursor.column));
}

#| open each fold that hides the cursor, the outermost first
method !open-what-hides-the-cursor {
    loop {
        my $opener = $!folds.opener-hiding($!editor.cursor.line);
        return without $opener;

        $!folds.open($opener);
        self!look-again;
    }
}
