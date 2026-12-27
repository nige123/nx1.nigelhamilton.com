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
use NX1::UI::Deeds::Completing;
use NX1::UI::Deeds::Files;
use NX1::UI::Deeds::Finding;
use NX1::UI::Deeds::Folding;
use NX1::UI::Deeds::Jumping;
use NX1::UI::Deeds::Walking;
use NX1::UI::Help;
use NX1::UI::Keymap;
use NX1::UI::Keys;
use NX1::UI::Screen;
use NX1::UI::View;
use NX1::Words;

#| The interface: it takes each key and has its deed done. The deeds on
#| files, the deeds that find, walk a trail, complete a word and jump are
#| classes of their own, and a deed that only changes the text is the
#| editor's. The few here are about the sitting itself: leaving, the
#| help, where the cursor is.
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

has NX1::UI::Deeds::Files   $!files;        # does the deeds on files
has NX1::UI::Deeds::Finding $!finding;      # does the deeds that find
has NX1::UI::Deeds::Walking $!walking;      # walks to the next one

has NX1::UI::Deeds::Completing $!completing;    # completes the word being typed
has NX1::UI::Deeds::Folding    $!folding;       # folds sections away
has NX1::UI::Deeds::Jumping    $!jumping;       # jumps with jmp

has NX1::Syntax::Highlighter $!highlighter = NX1::Syntax::Highlighter.new;

has Bool $!has-finished = False;

# While the help is on show it has an editor of its own. The text's own
# editor is never put aside, so it is always there to rescue.
has $!help;

#| bring together the screen, the keys, the asker and those who do deeds
submethod TWEAK {
    $!screen = NX1::UI::Screen.new(terminal => $!terminal);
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
    self!bring-in-those-who-do-deeds;
}

#| each kind of deed has a doer of its own, given what it works on
method !bring-in-those-who-do-deeds {
    $!files = NX1::UI::Deeds::Files.new(
        document => $!document,
        editor   => $!editor,
        screen   => $!screen,
        asker    => $!asker,
    );
    $!walking = NX1::UI::Deeds::Walking.new(
        editor => $!editor,
        screen => $!screen,
    );
    $!finding = NX1::UI::Deeds::Finding.new(
        editor  => $!editor,
        screen  => $!screen,
        asker   => $!asker,
        walking => $!walking,
    );
    $!completing = NX1::UI::Deeds::Completing.new(
        editor => $!editor,
        screen => $!screen,
    );
    $!folding = NX1::UI::Deeds::Folding.new(
        editor => $!editor,
        screen => $!screen,
        folds  => $!screen.view.folds,
    );
    $!jumping = NX1::UI::Deeds::Jumping.new(
        terminal => $!terminal,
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

#| one key at the text: type it, or do its deed; either way the folds
#| are then kept true to the text and the cursor
method !act-on (NX1::Terminal::Key $key) {
    my $was-at = $!editor.cursor;
    $!screen.go-quiet;
    $!folding.settle-after(self!deed-done-for($key), $was-at);
}

#| type a key's text or do its deed, and say which deed was done: '' for
#| typing, and for a key that does nothing
method !deed-done-for (NX1::Terminal::Key $key --> Str) {
    return self!type($key.text) if $key.is-text;
    return '' if $key.name eq 'unknown';                    # a key the terminal has and nx1 has no name for

    my $deed = deed-for($key.name);
    return self!say-it-does-nothing($key) if $deed eq '';

    self!do($deed);
    self!pass-on-the-editors-remark;
    return $deed;
}

method !type (Str $text --> Str) {
    $!editor.type($text);
    return '';
}

method !say-it-does-nothing (NX1::Terminal::Key $key --> Str) {
    $!screen.remark(phrase('remark.unbound-key', key => label-for($key.name)));
    return '';
}

#| do a deed: whoever has it does it
method !do (Str $deed) {
    self!doer-of($deed)."$deed"();
}

#| Whoever does a deed: this interface, one of the classes of deeds, or
#| the editor, which has every deed that only changes the text. They are
#| asked in that order, and nobody is the answer for no such deed.
method !doer-of (Str $deed) {
    my @doers = (self, $!files, $!finding, $!walking, $!completing, $!folding, $!jumping, $!editor);
    return @doers.first({ so .can($deed) });
}

#| is there anybody to do this deed?
method can-do (Str $deed --> Bool) {
    return self!doer-of($deed).defined;
}

#| the editor's remark is a key to its words: say them on the status line
method !pass-on-the-editors-remark {
    my $key = $!editor.take-remark;
    $!screen.remark(phrase($key)) if $key ne '';
}

# ---------------------------------------------------------------- the deeds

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

#| Show the help in place of the text. It is a text of its own in an
#| editor of its own, so the keys that move the cursor move through it,
#| and no key can change it.
method show-help {
    my @lines     = help-lines();
    my @hints     = $!screen.hints;
    my $text-view = $!screen.view;

    $!help = NX1::Editor.new(buffer => NX1::Text::Buffer.new(:@lines));
    $!screen.look-through(NX1::UI::View.new);
    $!screen.show-hints((hint-to('close-help'),));

    self!read-the-help;

    $!help = Nil;
    $!screen.look-through($text-view);
    $!screen.show-hints(@hints);
}

#| take keys in the help until one closes it; only moving is allowed
method !read-the-help {
    loop {
        my $key = $!keys.next-key;
        last if is-key-to('close-help', $key.name);

        my $deed = deed-for($key.name);
        $!help."$deed"() if $deed.starts-with('move-');
    }
}

# ----------------------------------------------------------------- drawing

#| draw the screen: the help while it is up, otherwise the text
method !draw {
    return $!screen.draw($!help, phrase('title.help')) with $!help;

    $!highlighter.read-as(self!syntax-of-the-text);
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

#| what the title calls the text: its file, or a buffer with no name yet
method !name-of-the-text (--> Str) {
    return phrase('title.new-buffer') if $!document.path eq '';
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
