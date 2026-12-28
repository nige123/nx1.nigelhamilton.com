# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Document;
use NX1::Document::Rescue;
use NX1::Editor;
use NX1::Settings;
use NX1::Syntax;
use NX1::Syntax::Highlighter;
use NX1::Terminal::Key;
use NX1::Text::Buffer;
use NX1::Text::Place;
use NX1::UI::Asker;
use NX1::UI::Moves::Completing;
use NX1::UI::Moves::Files;
use NX1::UI::Moves::Browsing;
use NX1::UI::Moves::ByName;
use NX1::UI::Moves::Reviewing;
use NX1::UI::Moves::Steps;
use NX1::UI::Moves::Finding;
use NX1::UI::Moves::Folding;
use NX1::UI::Moves::Jumping;
use NX1::UI::Moves::Walking;
use NX1::UI::Help;
use NX1::UI::Keymap;
use NX1::UI::Keys;
use NX1::UI::Screen;
use NX1::UI::View;
use NX1::Words;

#| The interface: it takes each key and has its move done. The moves on
#| files, the moves that find, walk a track, complete a word, jump and
#| do a move by name are classes of their own, and a move that only
#| changes the text is the editor's. The few here are about the sitting
#| itself: leaving, the help, where the cursor is.
unit class NX1::UI;

my constant Place = NX1::Text::Place;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::REVERSE as a call when an operator follows it.
my constant LINES-THAT-TELL-THE-SYNTAX = NX1::Settings::LINES-THAT-TELL-THE-SYNTAX;

#| the terminal: NX1::Terminal, or a stand-in with the same methods
has $.terminal;

has NX1::Document $.document = NX1::Document.new;
has NX1::Editor   $.editor   = NX1::Editor.new;

#| is the text's syntax highlighted in colour? Not where colour is not wanted.
has Bool $.uses-colour = True;

has NX1::UI::Screen $!screen;       # what is on show
has NX1::UI::Keys   $!keys;         # the keys on their way in
has NX1::UI::Asker  $!asker;        # asks on the status line

has NX1::UI::Moves::Files   $!files;        # does the moves on files
has NX1::UI::Moves::Finding $!finding;      # does the moves that find
has NX1::UI::Moves::Walking $!walking;      # walks to the next one
has NX1::UI::Moves::Reviewing $!reviewing;  # shows, and takes back, a change made while away

has NX1::UI::Moves::Completing $!completing;    # completes the word being typed
has NX1::UI::Moves::Folding    $!folding;       # folds sections away
has NX1::UI::Moves::Browsing   $!browsing;      # goes to another file
has NX1::UI::Moves::Jumping    $!jumping;       # jumps with jmp
has NX1::UI::Moves::ByName     $!by-name;       # does a move by its name

has NX1::Syntax::Highlighter $!highlighter = NX1::Syntax::Highlighter.new;

has Bool $!has-finished = False;

#| bring together the screen, the keys, the asker and those who do moves
submethod TWEAK {
    $!screen = NX1::UI::Screen.new(
        terminal    => $!terminal,
        uses-colour => $!uses-colour,
    );
    $!screen.show-hints(hints-for(editing-hints()));

    $!keys = NX1::UI::Keys.new(
        terminal        => $!terminal,
        draw-the-screen => { self!draw },
        stop-at-once    => { self!stop-at-once },
    );
    $!asker = NX1::UI::Asker.new(
        screen => $!screen,
        keys   => $!keys,
    );
    self!bring-in-those-who-do-moves;
}

#| each kind of move has a doer of its own, given what it works on
method !bring-in-those-who-do-moves {
    $!reviewing = NX1::UI::Moves::Reviewing.new(
        editor => $!editor,
        screen => $!screen,
    );
    $!files = NX1::UI::Moves::Files.new(
        document  => $!document,
        editor    => $!editor,
        screen    => $!screen,
        asker     => $!asker,
        reviewing => $!reviewing,
    );
    $!walking = NX1::UI::Moves::Walking.new(
        editor    => $!editor,
        screen    => $!screen,
        steps     => self!one-who-walks-steps,
        reviewing => $!reviewing,
    );
    $!finding = NX1::UI::Moves::Finding.new(
        editor  => $!editor,
        screen  => $!screen,
        asker   => $!asker,
        walking => $!walking,
    );
    $!completing = NX1::UI::Moves::Completing.new(
        editor => $!editor,
        screen => $!screen,
    );
    $!folding = NX1::UI::Moves::Folding.new(
        editor => $!editor,
        screen => $!screen,
        folds  => $!screen.view.folds,
    );
    self!bring-in-those-who-go-elsewhere;
}

#| the doers that leave the text in hand for another file, another
#| program, or a move asked for by name: each needs the one who opens files
method !bring-in-those-who-go-elsewhere {
    $!browsing = NX1::UI::Moves::Browsing.new(
        document => $!document,
        editor   => $!editor,
        screen   => $!screen,
        keys     => $!keys,
        asker    => $!asker,
        files    => $!files,
    );
    $!jumping = NX1::UI::Moves::Jumping.new(
        terminal => $!terminal,
        editor   => $!editor,
        screen   => $!screen,
        files    => $!files,
    );
    $!by-name = NX1::UI::Moves::ByName.new(
        document    => $!document,
        editor      => $!editor,
        screen      => $!screen,
        asker       => $!asker,
        walking     => $!walking,
        do-at-a-key => -> $move { self!do-and-remark($move) },
    );
}

method !one-who-walks-steps {
    return NX1::UI::Moves::Steps.new(
        document => $!document,
        editor   => $!editor,
        screen   => $!screen,
        files    => $!files,
    );
}

# ------------------------------------------------------------ the main loop

#| read the document into the editor, before the first key
method open-document {
    $!files.open-document;
    $!editor.take-line-changes;         # reading the text in is no change to it: nothing is folded yet
}

#| take up the steps of a track before the first key: the cursor is at
#| the first of them
method take-up-steps (Str $name, @steps) {
    $!walking.take-up-steps($name, @steps);
    $!editor.take-line-changes;
}

#| put the cursor at a place before the first key
method start-at (Place $place) {
    $!editor.go-to($place);
}

#| Take the terminal, take keys until the person leaves, and give the
#| terminal back. If nx1 itself fails, the terminal is given back first
#| and unsaved text is rescued to a file before the failure is shown.
method run {
    $!terminal.open;
    self!act-on($!keys.next-key) until $!has-finished;
    $!terminal.close;

    CATCH {
        default { self!stop-after($_) }
    }
}

#| one key at the text: type it, or do its move; either way the folds
#| are then kept true to the text and the cursor
method !act-on (NX1::Terminal::Key $key) {
    my $was-at = $!editor.cursor;
    $!screen.go-quiet;
    $!reviewing.a-key-was-pressed;
    my $move = self!move-done-for($key);
    $!folding.settle-after($move, $was-at);
    self!keep-or-let-go-of-the-selection($move);
}

#| A selection lasts while it is being made: the keys that select say how
#| much is selected, and any other key lets it go.
method !keep-or-let-go-of-the-selection (Str $move) {
    return $!editor.stop-selecting unless $move.starts-with('select-');
    $!screen.remark(phrase-counting('remark.selected', $!editor.selected-line-count));
}

#| type a key's text or do its move, and say which move was done: '' for
#| typing, and for a key that does nothing
method !move-done-for (NX1::Terminal::Key $key --> Str) {
    return self!type($key.text) if $key.is-text;
    return '' if $key.name eq 'unknown';                    # a key the terminal has and nx1 has no name for

    my $move = self!move-for($key.name);
    return self!say-it-does-nothing($key) if $move eq '';

    self!do-and-remark($move);
    return $move;
}

#| do a move, and say what the editor has to say about it
method !do-and-remark (Str $move) {
    self!do($move);
    self!pass-on-the-editors-remark;
}

#| the move a key does: its own, or another while lines are selected,
#| or while a change made while away is on offer to be taken back
method !move-for (Str $key --> Str) {
    return move-on-a-selection($key) || move-for($key) if $!editor.has-selection;
    return move-at-a-change($key) || move-for($key) if $!reviewing.offers-a-change;
    return move-for($key);
}

method !type (Str $text --> Str) {
    $!editor.type($text);
    return '';
}

method !say-it-does-nothing (NX1::Terminal::Key $key --> Str) {
    $!screen.remark(phrase('remark.unbound-key', key => label-for($key.name)));
    return '';
}

#| do a move: whoever has it does it
method !do (Str $move) {
    self!doer-of($move)."$move"();
}

#| Whoever does a move: this interface, one of the classes of moves, or
#| the editor, which has every move that only changes the text. They are
#| asked in that order, and nobody is the answer for no such move.
method !doer-of (Str $move) {
    my @doers = (self, $!files, $!browsing, $!finding, $!walking, $!reviewing, $!completing, $!folding, $!jumping, $!by-name, $!editor);
    return @doers.first({ so .can($move) });
}

#| is there anybody to do this move?
method can-do (Str $move --> Bool) {
    return self!doer-of($move).defined;
}

#| the editor's remark is a key to its words: say them on the status line
method !pass-on-the-editors-remark {
    my $key = $!editor.take-remark;
    $!screen.remark(phrase($key)) if $key ne '';
}

# ---------------------------------------------------------------- the moves

#| leave nx1, asking first about text that has not been saved
method leave {
    return self!finish unless $!editor.has-unsaved-changes;

    given $!asker.choose(phrase('ask.save-before-leaving')) {
        when 'yes' { self!finish if $!files.write-out }
        when 'no'  { self!finish }
        default    { $!asker.cancelled }
    }
}

#| say where the cursor is
method show-location {
    my $cursor = $!editor.cursor;
    my $buffer = $!editor.buffer;
    $!screen.remark(phrase('remark.location',
        line    => $cursor.line + 1,
        lines   => $buffer.line-count,
        column  => $cursor.column + 1,
        columns => $buffer.line($cursor.line).chars + 1,
    ));
}

#| draw the whole screen again, for when something else has written on it
method redraw {
    $!terminal.redraw-everything;
}

#| Show the help in place of the text. It is a page: a text of its own in
#| an editor of its own, so the keys that move the cursor move through
#| it, and no key can change it.
method show-help {
    my @lines = help-lines();
    my $help  = NX1::Editor.new(buffer => NX1::Text::Buffer.new(:@lines));

    $!screen.turn-to($help, phrase('title.help'), (hint-to('close-help'),));
    self!read($help);
    $!screen.turn-back;
}

#| take keys in the help until one closes it; only moving is allowed
method !read (NX1::Editor $help) {
    loop {
        my $key = $!keys.next-key;
        last if is-key-to('close-help', $key.name);

        my $move = move-for($key.name);
        $help."$move"() if goes-somewhere($move);
    }
}

# ----------------------------------------------------------------- drawing

#| draw the screen: a page while one is up (the help, the file list),
#| otherwise the text
method !draw {
    return $!screen.draw($!screen.page, $!screen.page-title) with $!screen.page;

    $!highlighter.read-as(self!syntax-of-the-text);
    $!screen.light-up($!editor.selection) if $!editor.has-selection;
    $!screen.draw($!editor, self!name-of-the-text,
        highlighter => $!highlighter,
        offer       => self!offer,
    );
}

#| The rest of a word on offer ahead of the cursor. Nothing is offered
#| where colour is not wanted: it could not be told from the text.
method !offer (--> Str) {
    return '' unless $!uses-colour;
    return $!completing.offer;
}

#| the syntax to highlight the text as: told by the file's name and how
#| the text opens, and none where colour is not wanted
method !syntax-of-the-text (--> Str) {
    return '' unless $!uses-colour;

    my $buffer = $!editor.buffer;
    my $last   = min(LINES-THAT-TELL-THE-SYNTAX, $buffer.line-count) - 1;
    return syntax-of($!document.path, $buffer.lines-between(0, $last));
}

#| what the title calls the text: its file; nothing for a text that has
#| no file yet, where the title bar says only nx1
method !name-of-the-text (--> Str) {
    return $!document.path;
}

# ---------------------------------------------------------------- stopping

#| the person has left: the main loop ends after this key
method !finish {
    $!has-finished = True;
}

#| The terminal closed, or nx1 was told to stop: there is nobody to ask,
#| so keep any unsaved text in a file of its own and go.
method !stop-at-once {
    $!terminal.close;
    rescue-unsaved-text($!document, $!editor);
    exit 1;
}

#| nx1 itself has failed: give the terminal back and rescue the text, then
#| let the failure be seen
method !stop-after ($failure) {
    $!terminal.close;
    rescue-unsaved-text($!document, $!editor);
    $failure.rethrow;
}
