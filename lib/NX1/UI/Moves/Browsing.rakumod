# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Document;
use NX1::Editor;
use NX1::FileList;
use NX1::Text::Buffer;
use NX1::Text::Place;
use NX1::Text::Span;
use NX1::UI::Asker;
use NX1::UI::Moves::Files;
use NX1::UI::Keymap;
use NX1::UI::Keys;
use NX1::UI::Screen;
use NX1::Words;

#| The move that goes to another file. It shows the file list in place of
#| the text: the folder the text's file is in, a name to a row. The arrows
#| choose a name, Enter opens it (a folder is listed in its turn, a file
#| is gone to), and typing a letter goes to the next name that starts with
#| it. Unsaved text is asked about before it is left.
unit class NX1::UI::Moves::Browsing;

my constant Place = NX1::Text::Place;

has NX1::Document        $.document;    # the file being edited
has NX1::Editor          $.editor;      # the text, and the cursor in it
has NX1::UI::Screen      $.screen;      # where the list is shown
has NX1::UI::Keys        $.keys;        # where keys come from
has NX1::UI::Asker       $.asker;       # asks about unsaved text
has NX1::UI::Moves::Files $.files;      # opens the file gone to

#| go to another file, chosen from the list of its folder
method go-to-file {
    my $path = self!file-chosen-from(folder-of($!document.path));
    return $!asker.cancelled without $path;
    return $!asker.cancelled unless self!may-leave-the-text;

    $!files.go-to(path-as-said($path));
}

# ----------------------------------------------------------------- private

#| The file chosen, starting from a folder and going through as many
#| folders as the person opens; no file when they close the list.
method !file-chosen-from (Str $start) {
    my $folder = $start;
    loop {
        my $name = self!name-chosen-in($folder);
        return Str without $name;

        my $path = path-under($folder, $name);
        return $path unless is-folder-name($name);
        $folder = $path;
    }
}

#| show a folder's names as a page and hand back the one chosen
method !name-chosen-in (Str $folder) {
    my @names = names-in($folder);
    my $list  = NX1::Editor.new(buffer => NX1::Text::Buffer.new(lines => @names));

    $!screen.turn-to($list, $folder, self!hints);
    my $name = self!name-chosen-with($list, @names);
    $!screen.turn-back;
    return $name;
}

#| take keys at the list until a name is chosen, or the list is closed
method !name-chosen-with (NX1::Editor $list, @names) {
    loop {
        $!screen.light-up(self!row-of-the-choice($list));
        my $key = $!keys.next-key;

        return Str if is-key-to('close-list', $key.name);
        return @names[0] if is-key-to('up-a-folder', $key.name);
        return @names[$list.cursor.line] if is-key-to('accept', $key.name);
        self!move-in($list, @names, $key);
    }
}

#| a key that chooses another name: one that moves, or a letter typed
method !move-in (NX1::Editor $list, @names, $key) {
    return self!go-to-name-starting($list, @names, $key.text) if $key.is-text;

    my $move = move-for($key.name);
    $list."$move"() if moves-up-or-down($move);
}

method !go-to-name-starting (NX1::Editor $list, @names, Str $letters) {
    my $line = place-of-name-starting(@names, $letters);
    $list.go-to(Place.at($line, 0)) with $line;
}

#| the whole of the name the cursor is on, to be lit as the choice
method !row-of-the-choice (NX1::Editor $list) {
    my $line = $list.cursor.line;
    return NX1::Text::Span.along(Place.at($line, 0), $list.buffer.line($line).chars);
}

#| May the text be left? Unsaved changes are asked about: saved first,
#| let go, or kept by staying.
method !may-leave-the-text (--> Bool) {
    return True unless $!editor.has-unsaved-changes;

    given $!asker.choose(phrase('ask.save-before-going')) {
        when 'yes' { return $!files.write-out }
        when 'no'  { return True }
        default    { return False }
    }
}

#| the hints under the list
method !hints {
    return (
        Pair.new(label-for(keys-to('accept')[0]),     phrase('hint.open')),
        Pair.new(label-for(keys-to('close-list')[0]), phrase('hint.close-list')),
        Pair.new(label-for(keys-to('up-a-folder')[0]),      phrase('hint.up-a-folder')),
    );
}

#| is this a move that moves up or down a list?
sub moves-up-or-down (Str $move --> Bool) {
    return so $move eq 'go-up' | 'go-down' | 'go-page-up' | 'go-page-down' | 'go-to-start' | 'go-to-end';
}
