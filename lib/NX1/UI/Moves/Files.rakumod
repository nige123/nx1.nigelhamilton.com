# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Document;
use NX1::Document::Journal;
use NX1::Editor;
use NX1::UI::Asker;
use NX1::UI::Moves::Reviewing;
use NX1::UI::Screen;
use NX1::Words;

#| The moves on files: opening the document, going to another file,
#| writing the text out, saving it, and reading another file in. A move that a key is bound to is a
#| method that takes nothing, named in the keymap.
unit class NX1::UI::Moves::Files;

has NX1::Document   $.document;     # the file being edited
has NX1::Editor     $.editor;       # the text, and the cursor in it
has NX1::UI::Screen $.screen;       # where remarks are made
has NX1::UI::Asker  $.asker;        # asks for file names, and yes or no
has NX1::UI::Moves::Reviewing $.reviewing;  # is given the changes made while the person was away

#| Read the document into the editor. A file that is not there yet is a
#| new file; one that cannot be read leaves an empty buffer with no name,
#| so that saving cannot write over what could not be read.
method open-document {
    return $!screen.remark(phrase('remark.welcome'))  if $!document.path eq '';
    return $!screen.remark(phrase('remark.new-file')) unless $!document.is-on-disk;

    my $lines = try $!document.read;
    return self!forget-the-file($!.message) without $lines;

    my @lines = $lines.list;
    $!editor.start-on(@lines);
    $!screen.remark(self!words-on-reading(@lines) ~ self!words-on-earlier-changes);
}

#| Changes made to the file from the command line, that the person has
#| not been shown, become places to walk: the next one goes to each. What
#| to add to the remark on reading the file; '' when there are none.
method !words-on-earlier-changes (--> Str) {
    my $journal = NX1::Document::Journal.of($!document.path);
    my @unseen  = $journal.unseen;
    $!reviewing.take-up(@unseen.map({ .key }));
    return '' unless @unseen.elems;

    $!editor.note-changes-made-earlier(@unseen.map({ .value }));
    $journal.mark-seen;
    return ' · ' ~ phrase-counting('remark.changes-to-walk', @unseen.elems);
}

#| Go to another file: it becomes the document, and its text the text. A
#| file that cannot be read is not gone to, and the text stays as it is.
method go-to (Str $path --> Bool) {
    my $why-not = reason-not-to-read($path);
    return self!failed-to-write($why-not) if $why-not ne '';

    $!document.turn-to($path);
    $!editor.start-on(('',));
    self.open-document;
    return True;
}

#| May the text in hand be left for another file? Unsaved text is asked
#| about first: saved, let go, or kept by staying where it is.
method may-leave-the-text (--> Bool) {
    return True unless $!editor.has-unsaved-changes;

    given $!asker.choose(phrase('ask.save-before-going')) {
        when 'yes' { return self.write-out }
        when 'no'  { return True }
        default    { return False }
    }
}

#| write the text to a file, asking for its name; True once it is written
method write-out (--> Bool) {
    my $typed = $!asker.ask(phrase('ask.file-to-write'), answer => $!document.path);
    return $!asker.cancelled without $typed;
    return $!asker.cancelled if $typed.trim eq '';

    my $path = path-meant-by($typed);
    return $!asker.cancelled unless self!may-write-to($path);
    return self!write-to($path);
}

#| write the text to its own file without asking; a buffer with no name asks
method save (--> Bool) {
    return self.write-out if $!document.path eq '';
    return $!asker.cancelled unless self!may-write-to($!document.path);
    return self!write-to($!document.path);
}

#| Something else may have changed the file while nx1 was away. Text with
#| no changes of its own is read again. Text with changes is left alone,
#| and the person is told: saving asks before it writes over the file.
method catch-up-with-the-disk {
    return unless $!document.is-on-disk;
    return unless $!document.has-changed-on-disk;
    return self!say-it-changed-on-disk if $!editor.has-unsaved-changes;

    self!read-again;
}

method !say-it-changed-on-disk {
    $!screen.remark(phrase('remark.changed-on-disk', path => $!document.path));
}

#| read the file again, and put the cursor back where it was
method !read-again {
    my $cursor = $!editor.cursor;
    my $lines  = try $!document.read;
    return $!screen.remark($!.message) without $lines;

    $!editor.start-on($lines.list);
    $!editor.go-to($cursor);
    $!screen.remark(phrase('remark.read-again', path => $!document.path));
}

#| read another file in at the cursor
method read-file {
    my $typed = $!asker.ask(phrase('ask.file-to-read'));
    return $!asker.cancelled without $typed;
    return $!asker.cancelled if $typed.trim eq '';

    my $other = NX1::Document.new(path => path-meant-by($typed));
    my $lines = try $other.read;
    return $!screen.remark($!.message) without $lines;

    $!editor.insert($lines.join("\n"));
    $!screen.remark(phrase-counting('remark.read-in', $other.count-of($lines)));
}

#| May the text be written here? A file that is already there, and is not
#| the text's own, only once the person has said to write over it.
method !may-write-to (Str $path --> Bool) {
    return self!may-write-to-its-own-file if $path eq $!document.path;
    return True unless $path.IO.e;
    return $!asker.choose(phrase('ask.write-over', :$path)) eq 'yes';
}

#| The text's own file is its to write, unless something else has changed
#| the file since nx1 read it: then the person says.
method !may-write-to-its-own-file (--> Bool) {
    return True unless $!document.is-on-disk;
    return True unless $!document.has-changed-on-disk;
    return $!asker.choose(phrase('ask.write-over-changed', path => $!document.path)) eq 'yes';
}

#| write the text to a path and say how it went
method !write-to (Str $path --> Bool) {
    my $lines = try $!document.write-to($path, $!editor.buffer.lines);
    return self!failed-to-write($!.message) without $lines;

    $!editor.mark-saved;
    $!screen.remark(phrase-counting('remark.wrote', $lines));
    return True;
}

#| it could not be done: say why, and the answer is False
method !failed-to-write (Str $why --> Bool) {
    $!screen.remark($why);
    return False;
}

#| what to say on reading a file: how many lines, and anything about the
#| file that the person should know before they save it
method !words-on-reading (@lines --> Str) {
    my $read = phrase-counting('remark.read', $!document.count-of(@lines));
    return $read ~ ' ' ~ phrase('remark.kept-as-latin1') if $!document.is-kept-as-latin1;
    return $read ~ ' ' ~ phrase('remark.will-recompose') if $!document.was-recomposed;
    return $read;
}

#| a file that could not be read: say why, and start a buffer with no name
method !forget-the-file (Str $why) {
    $!document.path = '';
    $!screen.remark($why);
}

#| why a file cannot be read; '' for one that can, and for one not there yet
sub reason-not-to-read (Str $path --> Str) {
    my $other = NX1::Document.new(:$path);
    return '' unless $other.is-on-disk;

    my $lines = try $other.read;
    return $!.message without $lines;
    return '';
}
