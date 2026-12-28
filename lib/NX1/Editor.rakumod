# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;
use NX1::Text::Buffer;
use NX1::Text::Change;
use NX1::Text::Columns;
use NX1::Text::History;
use NX1::Text::Place;
use NX1::Text::Span;
use NX1::Text::Stretch;

#| One sitting at a text: the text, the cursor in it, what has been cut, and
#| every change so far. Each thing a key can do to the text is a method here
#| that takes nothing, so a key can be bound to it by name. It knows nothing
#| of the screen or the keyboard.
unit class NX1::Editor;

my constant Place           = NX1::Text::Place;
my constant USUAL-PAGE-ROWS = NX1::Settings::USUAL-PAGE-ROWS;

has NX1::Text::Buffer $.buffer = NX1::Text::Buffer.new;
has $.cursor = Place.at(0, 0);

#| what Ctrl-K cut or Alt-6 copied, waiting to be pasted
has Str $.cut-text = '';

#| how many lines a page up or down moves: the screen says
has Int $.page-rows is rw = USUAL-PAGE-ROWS;

has NX1::Text::History $!history = NX1::Text::History.new;

# the screen column that moving up and down aims for, so the cursor comes
# back out to where it was after crossing a short line
has $!goal-column;

# The kind of thing just done, when the next of its kind carries it on:
# typing joins typing into one undo, and a cut adds to the cut before it.
has Str $!run = '';

# something to tell the person about the last thing done, as a key to its words
has Str $!remark = '';

# The lines changed since anyone last asked: for each change, its first
# line, how many lines there were and how many there are now.
has @!line-changes;

# The line a selection of whole lines started on, and no line when nothing
# is selected. The selection runs from that line to the cursor's.
has $!selected-from;

#| start on a text just read from a file: the cursor at its start, with
#| nothing to undo and nothing unsaved
method start-on (@lines) {
    self!note-lines-changed(0, $!buffer.line-count, @lines.elems);
    $!buffer  = NX1::Text::Buffer.new(:@lines);
    $!cursor  = $!buffer.start;
    $!history = NX1::Text::History.new;
}

# ------------------------------------------------------------------ moving

method go-left          { self!put-cursor-at($!buffer.place-before($!cursor)) }
method go-right         { self!put-cursor-at($!buffer.place-after($!cursor)) }
method go-up            { self!go-by-lines(-1) }
method go-down          { self!go-by-lines(1) }
method go-page-up       { self!go-by-lines(-$!page-rows) }
method go-page-down     { self!go-by-lines($!page-rows) }
method go-to-line-start { self!put-cursor-at(Place.at($!cursor.line, 0)) }
method go-to-line-end   { self!put-cursor-at($!buffer.end-of-line($!cursor.line)) }
method go-to-start      { self!put-cursor-at($!buffer.start) }
method go-to-end        { self!put-cursor-at($!buffer.end) }

#| on to the start of the next word, which may be on the line below
method go-word-right {
    my $line = $!buffer.line($!cursor.line);
    my $rest = $line.substr($!cursor.column);
    return self.go-right if $rest eq '';                  # at the line's end: cross to the next

    my $to-next-word = $rest ~~ /^ \w* \W+ <?before \w> /;
    return self.go-to-line-end unless $to-next-word;
    self!put-cursor-at(Place.at($!cursor.line, $!cursor.column + $to-next-word.chars));
}

#| back to the start of this word, or of the one before
method go-word-left {
    my $before = $!buffer.line($!cursor.line).substr(0, $!cursor.column);
    return self.go-left if $before eq '';                 # at the line's start: cross to the one above

    my $last-word = $before ~~ / \w+ \W* $ /;
    return self.go-to-line-start unless $last-word;
    self!put-cursor-at(Place.at($!cursor.line, $last-word.from));
}

#| go to a place, or as near to it as the text reaches
method go-to (Place $place) {
    self!put-cursor-at($!buffer.nearest-to($place.line, $place.column));
}

# ---------------------------------------------------------------- changing

#| put what was typed in at the cursor
method type (Str $text) {
    my $line = $!cursor.line;
    self!change($line, $line, 'typing', { $!cursor = $!buffer.insert($!cursor, $text) });
}

#| put a block of text in at the cursor: a paste, or a file read in
method insert (Str $text) {
    my $line = $!cursor.line;
    self!change($line, $line, '', { $!cursor = $!buffer.insert($!cursor, $text) });
}

method insert-tab { self.type("\t") }
method break-line { self.insert("\n") }

#| rub out the character before the cursor (Backspace)
method erase-before {
    my $before = $!buffer.place-before($!cursor);
    return if $before.is-at($!cursor);                      # the very start: nothing before it

    self!change($before.line, $!cursor.line, 'erasing', {
        $!buffer.remove($before, $!cursor);
        $!cursor = $before;
    });
}

#| rub out the character under the cursor (Delete)
method erase-after {
    my $after = $!buffer.place-after($!cursor);
    return if $after.is-at($!cursor);                       # the very end: nothing after it

    self!change($!cursor.line, $after.line, 'erasing', { $!buffer.remove($!cursor, $after) });
}

#| swap so many characters at a place for other words: one replacement
method replace (Place $at, Int $characters, Str $with) {
    my $to = Place.at($at.line, $at.column + $characters);
    self!change($at.line, $at.line, '', {
        $!buffer.remove($at, $to);
        $!cursor = $!buffer.insert($at, $with);
    });
}

#| Swap so many whole lines for others, as one change: what a move done
#| by name makes of the lines it was given.
method swap-lines (Int $first, Int $count, @with) {
    self!change($first, $first + $count - 1, '', {
        $!buffer.replace-lines($first, $count, @with);
        $!cursor = $!buffer.nearest-to($first, 0);
    });
}

# ----------------------------------------------------------------- selecting

#| Select whole lines. The first press selects the cursor's line; each
#| press after it takes in the line below, or gives one back.
method select-down { self!select-towards(1) }

#| ... and the line above
method select-up { self!select-towards(-1) }

method !select-towards (Int $step) {
    return self!start-selecting without $!selected-from;
    self!go-by-lines($step);
}

method !start-selecting {
    $!selected-from = $!cursor.line;
}

#| let the selection go
method stop-selecting {
    $!selected-from = Int;
}

method has-selection (--> Bool) {
    return $!selected-from.defined;
}

#| how many lines are selected
method selected-line-count (--> Int) {
    return 0 without $!selected-from;
    return abs($!cursor.line - $!selected-from) + 1;
}

#| the lines selected, as whole lines from a first to a last
method lines-selected {
    return NX1::Text::Stretch.new(
        first => min($!selected-from, $!cursor.line),
        last  => max($!selected-from, $!cursor.line),
    );
}

#| the lines selected, as a stretch of the text with their line breaks
method selection {
    my $first = min($!selected-from, $!cursor.line);
    my $last  = max($!selected-from, $!cursor.line);
    return NX1::Text::Span.new(
        from => Place.at($first, 0),
        to   => self!end-of-whole-line($last),
    );
}

# ------------------------------------------------------- cutting and pasting

#| Cut the cursor's line, line break and all. One cut straight after
#| another adds to what was cut, so several lines can be moved together.
method cut-line {
    return self!cut-the-selection if self.has-selection;

    my $from = Place.at($!cursor.line, 0);
    my $to   = self!end-of-whole-line($!cursor.line);
    return self!remark-on('remark.nothing-to-cut') if $from.is-at($to);

    my $earlier-cuts = $!run eq 'cutting' ?? $!cut-text !! '';
    self!change($from.line, $to.line, 'cutting', {
        $!cut-text = $earlier-cuts ~ $!buffer.remove($from, $to);
        $!cursor   = $from;
    });
}

#| Copy the cursor's line and step on to the next, so that copying again
#| adds the line below.
method copy-line {
    return self!copy-the-selection if self.has-selection;

    my $from = Place.at($!cursor.line, 0);
    my $to   = self!end-of-whole-line($!cursor.line);
    return self!remark-on('remark.nothing-to-copy') if $from.is-at($to);

    my $earlier-copies = $!run eq 'copying' ?? $!cut-text !! '';
    $!cut-text = $earlier-copies ~ $!buffer.text-between($from, $to);
    self!put-cursor-at($to);
    $!run = 'copying';
}

#| cut the lines selected: they are what paste then puts back
method !cut-the-selection {
    my $selection = self.selection;
    return self!remark-on('remark.nothing-to-cut') if $selection.from.is-at($selection.to);

    self!change($selection.from.line, $selection.to.line, '', {
        $!cut-text = $!buffer.remove($selection.from, $selection.to);
        $!cursor   = $selection.from;
    });
    self!remark-on('remark.cut-selection');
}

#| copy the lines selected, and leave the cursor where it is
method !copy-the-selection {
    my $selection = self.selection;
    return self!remark-on('remark.nothing-to-copy') if $selection.from.is-at($selection.to);

    $!cut-text = $!buffer.text-between($selection.from, $selection.to);
    $!run      = '';
    self!remark-on('remark.copied-selection');
}

#| put what was cut or copied back in at the cursor
method paste {
    return self!remark-on('remark.nothing-to-paste') if $!cut-text eq '';
    self.insert($!cut-text);
}

# ----------------------------------------------------------- undo and redo

#| take back the last change
method undo {
    my $change = $!history.take-back;
    return self!remark-on('remark.nothing-to-undo') without $change;

    $change.take-back-in($!buffer);
    self!note-lines-changed($change.line, $change.after.elems, $change.before.elems);
    self!put-cursor-at($change.cursor-before);
    self!remark-on('remark.undid');
}

#| make again the change that was last taken back
method redo {
    my $change = $!history.make-again;
    return self!remark-on('remark.nothing-to-redo') without $change;

    $change.make-again-in($!buffer);
    self!note-lines-changed($change.line, $change.before.elems, $change.after.elems);
    self!put-cursor-at($change.cursor-after);
    self!remark-on('remark.redid');
}

# ------------------------------------------------------------------ saving

#| The text was changed at these places before this sitting began, from
#| the command line: they are places changed too, to be walked like the rest.
method note-changes-made-earlier (@places) {
    $!history.begin-with-places(@places);
}

#| which of the changes made earlier a place is at now: its number among
#| the places noted, or none
method earlier-change-at (Place $place) {
    return $!history.earlier-place-on($place.line);
}

#| the places the text stands changed at in this sitting
method places-changed {
    return $!history.places-changed;
}

#| The lines changed since this was last asked, for whoever keeps
#| something that hangs on line numbers: each change as its first line,
#| how many lines there were, and how many there are now.
method take-line-changes {
    my @changes = @!line-changes;
    @!line-changes = ();
    return @changes;
}

#| is a run of typing going on: was the last thing done a character typed?
method is-typing (--> Bool) {
    return $!run eq 'typing';
}

#| has the text changed since it was saved?
method has-unsaved-changes (--> Bool) {
    return $!history.has-unsaved-changes;
}

#| the text as it stands is what is on disk
method mark-saved {
    $!history.mark-saved;
    $!run = '';
}

#| what there is to tell the person about the last thing done, said once:
#| the key to its words, or '' when there is nothing to say
method take-remark (--> Str) {
    my $remark = $!remark;
    $!remark = '';
    return $remark;
}

# ----------------------------------------------------------------- private

#| every move of the cursor ends here: a move ends a run of typing or
#| cutting, and forgets the column that up and down were aiming for
method !put-cursor-at (Place $place) {
    $!cursor      = $place;
    $!goal-column = Nil;
    $!run         = '';
}

#| up or down so many lines, keeping to the screen column the move began at
method !go-by-lines (Int $lines) {
    my $goal = $!goal-column // screen-column($!buffer.line($!cursor.line), $!cursor.column);
    my $line = min(max($!cursor.line + $lines, 0), $!buffer.line-count - 1);

    self!put-cursor-at(Place.at($line, text-column($!buffer.line($line), $goal)));
    $!goal-column = $goal;
}

#| Make a change to some lines and remember it. The lines are copied
#| before and after, whatever the change does between, so every change is
#| undone the same way.
method !change (Int $first, Int $last, Str $kind, &edit) {
    my @before        = $!buffer.lines-between($first, $last);
    my $cursor-before = $!cursor;
    my $lines-before  = $!buffer.line-count;

    edit();

    my $now-last = $last + $!buffer.line-count - $lines-before;
    my @after    = $!buffer.lines-between($first, $now-last);
    my $change   = NX1::Text::Change.new(
        line          => $first,
        before        => @before,
        after         => @after,
        cursor-before => $cursor-before,
        cursor-after  => $!cursor,
    );
    $!history.remember($change, carries-on => self!carries-on-the-run($kind));
    self!note-lines-changed($first, @before.elems, @after.elems);

    $!goal-column = Nil;
    $!run         = $kind;
}

#| does a change of this kind carry on the run before it?
method !carries-on-the-run (Str $kind --> Bool) {
    return False if $kind eq '';            # a change of no kind stands by itself
    return $kind eq $!run;
}

#| where a line ends when its line break goes with it: the start of the
#| next line, or the end of the text on the last line
method !end-of-whole-line (Int $line) {
    return $!buffer.end if $line == $!buffer.line-count - 1;
    return Place.at($line + 1, 0);
}

method !note-lines-changed (Int $first, Int $were, Int $are) {
    @!line-changes.push(($first, $were, $are));
}

method !remark-on (Str $key) {
    $!remark = $key;
}
