# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Editor;
use NX1::Settings;
use NX1::Text::Span;
use NX1::UI::Hints;
use NX1::UI::Layout;
use NX1::UI::Prompt;
use NX1::UI::Title;
use NX1::UI::View;
use NX1::Welcome::Texticon;
use NX1::Words;

#| What is on show, and how it is drawn: the title bar, a window on the
#| text, the status line and the key hints. The interface tells it what to
#| remark on, ask, light up and hint at; it turns that into rows for the terminal.
unit class NX1::UI::Screen;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::REVERSE as a call when an operator follows it.
my constant REVERSE       = NX1::Settings::REVERSE;
my constant PLAIN         = NX1::Settings::PLAIN;
my constant BLUE          = NX1::Settings::BLUE;
my constant REMARK-OPENS  = NX1::Settings::REMARK-OPENS;
my constant REMARK-CLOSES = NX1::Settings::REMARK-CLOSES;

#| the terminal: NX1::Terminal, or a stand-in with the same methods
has $.terminal;

#| is the interface drawn in nx1's blue? Where colour is not wanted, in reverse
has Bool $.uses-colour = True;

#| the window on the text; the help is looked at through one of its own
has NX1::UI::View $.view = NX1::UI::View.new;

#| the key hints at the foot of the screen
has @.hints;

has Str $!remark = '';  # what the status line remarks
has $!prompt;           # the question on the status line, while one is asked
has $!lit;              # the stretch of text a search found, lit up
has @!notes;            # lines shown under the status line in place of the hints, for one key

# A page shown in place of the text: the help, the file list. It is a text
# of its own with a title, a window and hints of its own; the text's own
# window and hints are kept to turn back to.
has $.page;
has Str $.page-title = '';
has $!text-view;
has @!text-hints;

#| remark on something, on the status line
method remark (Str $words) {
    $!remark = $words;
}

#| light up a stretch of the text
method light-up (NX1::Text::Span $span) {
    $!lit = $span;
}

#| a new key has been pressed: what was remarked and lit for the last one goes
method go-quiet {
    $!remark = '';
    $!lit    = Nil;
    @!notes  = ();
}

#| show some lines under the status line, in place of the key hints,
#| until the next key
method show-under (@lines) {
    @!notes = @lines;
}

#| put a question on the status line, with the cursor in its answer
method ask-with (NX1::UI::Prompt $prompt) {
    $!prompt = $prompt;
}

#| the question has been answered: the status line is free again
method stop-asking {
    $!prompt = Nil;
}

#| change the key hints
method show-hints (@hints) {
    @!hints = @hints;
}

#| look at the text through another window
method look-through (NX1::UI::View $view) {
    $!view = $view;
}

#| turn to a page in place of the text: its lines in an editor of their
#| own, so the keys that move the cursor move through it
method turn-to (NX1::Editor $page, Str $title, @hints) {
    $!text-view  = $!view;
    @!text-hints = @!hints;
    $!page       = $page;
    $!page-title = $title;
    $!view       = NX1::UI::View.new;
    @!hints      = @hints;
    $!lit        = Nil;
}

#| turn back from the page to the text
method turn-back {
    $!page  = Nil;
    $!view  = $!text-view;
    @!hints = @!text-hints;
    $!lit   = Nil;
}

#| what the interface is drawn in: nx1's blue, or reverse where colour is not wanted
method !interface-colour (--> Str) {
    return BLUE if $!uses-colour;
    return REVERSE;
}

#| draw the whole screen for an editor's text, under a name in the title;
#| a highlighter, when there is one, colours the text's syntax, and the
#| rest of a word on offer is shown ahead of the cursor
method draw (NX1::Editor $editor, Str $name, :$highlighter, Str :$offer = '') {
    my $layout = NX1::UI::Layout.new(
        rows    => $!terminal.rows,
        columns => $!terminal.columns,
    );
    my $buffer = $editor.buffer;
    my $cursor = $editor.cursor;

    $editor.page-rows = $layout.text-rows;
    $!view.follow($buffer, $cursor, $layout.text-rows, $layout.columns);

    my @rows = self!title-bar($name, $editor.has-unsaved-changes, $layout.columns);
    @rows.append(self!text-rows($editor, $layout, $highlighter, self!offer-to-show($offer)));
    @rows.push(self!status-line($layout.columns));
    @rows.append(self!foot($layout.columns)) if $layout.hint-rows > 0;

    my ($row, $column) = self!cursor-on-screen($editor, $layout);
    $!terminal.show(@rows, $row, $column);
}

#| the two rows at the foot: the notes for this key, or the key hints
method !foot (Int $columns) {
    return note-rows(@!notes, $columns) if @!notes.elems;
    return hint-rows(@!hints, $columns, keys-drawn-in => self!interface-colour);
}

#| what is on offer in the text; nothing while a question is being asked
method !offer-to-show (Str $offer --> Str) {
    return '' with $!prompt;
    return $offer;
}

#| the rows of the text area
method !text-rows (NX1::Editor $editor, NX1::UI::Layout $layout, $highlighter, Str $offer) {
    return $!view.rows-of(
        $editor.buffer,
        $editor.cursor,
        $layout.text-rows,
        $layout.columns,
        lit         => $!lit,
        highlighter => $highlighter,
        offer       => $offer,
    );
}

#| the title bar, in nx1's own words
method !title-bar (Str $name, Bool $is-changed, Int $columns --> Str) {
    return title-bar(
        program      => texticon-in-a-row(),
        name         => $name,
        changed-word => phrase('title.modified'),
        is-changed   => $is-changed,
        columns      => $columns,
        drawn-in     => self!interface-colour,
    );
}

#| the status line: a question being asked, or what nx1 last remarked
method !status-line (Int $columns --> Str) {
    return $!prompt.line with $!prompt;
    return '' if $!remark eq '';

    my $words  = REMARK-OPENS ~ $!remark ~ REMARK-CLOSES;
    my $indent = max(0, ($columns - $words.chars) div 2);
    return ' ' x $indent ~ self!interface-colour ~ $words ~ PLAIN;
}

#| where the cursor goes: in the answer while a question is asked,
#| otherwise in the text
method !cursor-on-screen (NX1::Editor $editor, NX1::UI::Layout $layout) {
    return ($layout.status-row, min($!prompt.cursor-column, $layout.columns - 1)) with $!prompt;

    return (
        $layout.first-text-row + $!view.cursor-row($editor.cursor),
        $!view.cursor-column($editor.buffer, $editor.cursor),
    );
}
