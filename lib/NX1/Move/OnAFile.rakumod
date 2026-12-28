# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Document;
use NX1::Document::Journal;
use NX1::Move::Outcome;
use NX1::Text::Change;
use NX1::Text::Difference;
use NX1::Text::Sections;
use NX1::Text::Stretch;
use NX1::Words;

#| A move done on a file from the command line, with no screen: the file
#| is read, the move says what some of its lines become, the file is
#| written back the way it came, and the change is kept in the file's
#| journal so that it can be taken back, with who made it and why when
#| they say. A move that cannot be done leaves the file exactly as it
#| was, and so does one that is only tried.
unit class NX1::Move::OnAFile;

my constant Stretch = NX1::Text::Stretch;
my constant Outcome = NX1::Move::Outcome;

has Str $.path;                 # the file
has     $.stretch;              # the lines to work on, as a Stretch; none for all of them
has Str $.section = '';         # ... or the section to work on, named by words on the line that opens it
has Str $.stamp = '';           # the file must still be as this stamp says; '' for no such check
has @.words;                    # the words that came after the move's name, for the move
has Str  $.by       = '';       # who is making the change, when they say
has Str  $.because  = '';       # ... and why
has Bool $.is-a-try = False;    # only see what would change: nothing is written or kept

has NX1::Document $!document;   # the file, read and written faithfully
has @!lines;                    # its lines as read

#| Do a move: anything with a name that says what some text becomes.
method do ($move --> Outcome) {
    my $obstacle = self!obstacle-to-reading;
    return self!failed($move.name, $obstacle) if $obstacle ne '';

    my $stretch = try self!stretch-asked-for;
    return self!failed($move.name, $!.message) without $stretch;
    return self!failed($move.name, phrase('on-a-file.no-such-lines', lines => $stretch.Str)) unless self!has($stretch);

    my $new-text = try $move.new-text-for(
        $stretch.text-in(@!lines),
        told  => self!told-about($stretch),
        words => @!words,
    );
    return self!failed($move.name, $!.message) without $new-text;

    my @now = $stretch.put-into(@!lines, $new-text);
    return self!made($move.name, change-between(@!lines, @now), @now);
}

#| Take back the last change kept of the file, when the lines it left
#| are still as it left them.
method undo (--> Outcome) {
    my $obstacle = self!obstacle-to-reading;
    return self!failed('undo', $obstacle) if $obstacle ne '';

    my $journal = NX1::Document::Journal.of($!path);
    my $entry   = $journal.newest;
    return self!failed('undo', phrase('undo.nothing-kept')) without $entry;
    return self!failed('undo', phrase('undo.text-has-moved-on', move => $entry.move)) unless self!still-has($entry.change);

    return self!took-back($entry, 'would-change') if $!is-a-try;

    my @now = @!lines;
    $entry.change.take-back-in-lines(@now);
    my $written = try $!document.write-to($!path, @now);
    return self!failed('undo', $!.message) without $written;

    $journal.forget-newest;
    return self!took-back($entry, 'changed');
}

#| how an undo ended: the change it took back, the other way round
method !took-back ($entry, Str $happened --> Outcome) {
    return Outcome.new(
        :$happened,
        move      => 'undo',
        path      => $!path,
        change    => $entry.change.the-other-way,
        stamp     => $!document.stamp,
        is-kept   => $happened eq 'changed',
        took-back => $entry.move,
        made-at   => $entry.made-at,
    );
}

#| the lines to work on: the ones named, the section named, or all of
#| them; dies when the section cannot be told
method !stretch-asked-for {
    return $!stretch // Stretch.all-of(@!lines) if $!section eq '';
    die phrase('on-a-file.lines-or-section') with $!stretch;
    return stretch-of-section-named(@!lines, $!section);
}

#| read the file; '' once it is read, or why the move cannot go on
method !obstacle-to-reading (--> Str) {
    $!document = NX1::Document.new(path => $!path);
    return phrase('on-a-file.no-such-file') unless $!document.is-on-disk;

    my $lines = try $!document.read;
    return $!.message without $lines;
    return phrase('on-a-file.has-changed') if $!stamp ne '' and $!stamp ne $!document.stamp;

    @!lines = $lines.list;
    return '';
}

#| A stretch of no lines is the whole of an empty file, which any move
#| may fill; any other must name lines the file has.
method !has (Stretch $stretch --> Bool) {
    return True if $stretch.line-count == 0 and not $!stretch.defined;
    return $stretch.is-in(@!lines);
}

#| what a move is told about the text it is given
method !told-about (Stretch $stretch) {
    return %(
        'file'       => $!path,
        'first-line' => $stretch.first + 1,
        'last-line'  => $stretch.last + 1,
    );
}

#| are the lines a change left still as it left them?
method !still-has (NX1::Text::Change $change --> Bool) {
    my $last = $change.line + $change.after.elems - 1;
    return False if $last > @!lines.end;
    return @!lines[$change.line .. $last].join("\n") eq $change.after.join("\n");
}

#| the move has said what the lines become: write them, and keep the change
method !made (Str $move, $change, @now --> Outcome) {
    return self!left-as-it-was($move) without $change;
    return self!tried($move, $change) if $!is-a-try;

    my $written = try $!document.write-to($!path, @now);
    return self!failed($move, $!.message) without $written;

    return Outcome.new(
        :$move,
        :$change,
        path     => $!path,
        happened => 'changed',
        stamp    => $!document.stamp,
        by       => $!by,
        because  => $!because,
        is-kept  => self!kept($change, $move),
    );
}

#| write the change down in the file's journal, with who made it and why
method !kept ($change, Str $move --> Bool) {
    return NX1::Document::Journal.of($!path).keep(
        $change,
        :$move,
        by      => $!by,
        because => $!because,
    );
}

#| the move was only tried: this is what it would change
method !tried (Str $move, $change --> Outcome) {
    return Outcome.new(
        :$move,
        :$change,
        path     => $!path,
        happened => 'would-change',
        stamp    => $!document.stamp,
        is-kept  => False,
    );
}

#| the move was done, and the lines are as they were: nothing is written
method !left-as-it-was (Str $move --> Outcome) {
    return Outcome.new(
        :$move,
        path     => $!path,
        happened => 'unchanged',
        stamp    => $!document.stamp,
    );
}

method !failed (Str $move, Str $complaint --> Outcome) {
    return Outcome.new(
        :$move,
        :$complaint,
        path     => $!path,
        happened => 'failed',
    );
}
