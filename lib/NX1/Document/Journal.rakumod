# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Document::Journal::Entry;
use NX1::Folders;
use NX1::Settings;
use NX1::Text::Change;

#| A file's journal: the changes made to it from the command line, oldest
#| first. It is what lets the last of them be taken back, and what lets
#| the editor walk a person through the ones they have not yet seen. It
#| is kept in nx1's own folder, never beside the file.
unit class NX1::Document::Journal;

my constant Entry = NX1::Document::Journal::Entry;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::JOURNAL-KEEPS as a call when an operator follows it.
my constant JOURNAL-FOLDER = NX1::Settings::JOURNAL-FOLDER;
my constant JOURNAL-KEEPS  = NX1::Settings::JOURNAL-KEEPS;
my constant JOURNAL-HEADER = NX1::Settings::JOURNAL-HEADER;

has Str $.path;         # the file whose changes these are, by its whole path
has @.entries;          # oldest first

#| the journal of a file, with whatever has been kept of it so far
method of (Str $path) {
    my $journal = self.new(path => whole-path-of($path));
    $journal!read;
    return $journal;
}

#| Keep a change that a move has just made. Only so many are kept: the
#| oldest go. False when it could not be written down.
method keep (NX1::Text::Change $change, Str :$move, Str :$by = '', Str :$because = '' --> Bool) {
    @!entries.push(Entry.of($change, :$move, :$by, :$because));
    @!entries.shift while @!entries.elems > JOURNAL-KEEPS;
    return self!write;
}

#| the last change kept; none when there is none
method newest {
    return Entry unless @!entries.elems;
    return @!entries[@!entries.end];
}

#| the last change has been taken back: it is no longer kept
method forget-newest (--> Bool) {
    @!entries.pop;
    return self!write;
}

#| The changes the person has not been shown, each paired with where it
#| is as the text stands after all of them: a later change above a place
#| moves it, and one that takes its line for its own takes its place.
method unseen {
    my @unseen;
    for @!entries -> $entry {
        @unseen = @unseen.map({ Pair.new(.key, $entry.change.where-it-leaves(.value)) }).grep({ .value.defined });
        @unseen.push(Pair.new($entry, $entry.change.cursor-after)) unless $entry.is-seen;
    }
    return @unseen.List;
}

#| where those changes are
method places-unseen {
    return self.unseen.map({ .value }).List;
}

#| the person has been shown every change so far
method mark-seen (--> Bool) {
    return True if @!entries.grep({ .is-seen }).elems == @!entries.elems;

    .is-seen = True for @!entries;
    return self!write;
}

#| take in what has been kept, when the file kept is this one's journal
method !read {
    my $kept = try self!file.slurp;
    return without $kept;

    my @lines = $kept.split("\n");
    return if @lines.elems < 2;
    return if @lines[0] ne JOURNAL-HEADER;          # not a journal nx1 wrote, or one it cannot read
    return if @lines[1] ne 'file ' ~ $!path;        # another file's journal, under the same number

    @!entries = entries-in(@lines[2 .. @lines.end]);
}

method !write (--> Bool) {
    my @lines = JOURNAL-HEADER, 'file ' ~ $!path, |@!entries.map({ |.as-lines });
    try self!file.parent.mkdir;
    return so try self!file.spurt(@lines.join("\n") ~ "\n");
}

#| Where it is kept: named for the file, with a number made from its
#| whole path so that two files of one name keep journals of their own.
method !file (--> IO::Path) {
    my $name = number-made-from($!path) ~ '-' ~ $!path.IO.basename;
    return state-folder().add(JOURNAL-FOLDER).add($name);
}

#| the entries in a journal's lines: each runs from one `change` line to
#| the next
sub entries-in (@lines) {
    my @starts  = @lines.keys.grep({ Entry.starts-at(@lines[$_]) });
    my @ends    = |@starts[1 .. @starts.end].map({ $_ - 1 }), @lines.end;
    my @entries = @starts.keys.map({ Entry.from-lines(@lines[@starts[$_] .. @ends[$_]]) });
    return @entries.grep({ .defined }).Array;
}

#| a file's whole path, the same however the file was named
sub whole-path-of (Str $path --> Str) {
    my $resolved = try $path.IO.resolve.absolute;
    return $resolved // $path.IO.absolute;
}

#| A number made from some words, the same for the same words every
#| time: FNV-1a in 32 bits, written in hex.
sub number-made-from (Str $words --> Str) {
    my $number = 2166136261;
    $number = (($number +^ $_) * 16777619) % 4294967296 for $words.encode('utf8').list;
    return $number.base(16).lc;
}
