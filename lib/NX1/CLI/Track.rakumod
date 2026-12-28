# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::CLI::Page;
use NX1::CLI::Receipt;
use NX1::CLI::Request;
use NX1::Move::Track;
use NX1::Text::Stretch;
use NX1::Words;

#| `nx1 track`: the changes made to a file from the command line or by a
#| program, oldest first. On a terminal they come as a table under a
#| title, with the way to take the last one back; into a pipe they come
#| alone, parted by tabs; as JSON they come with the lines that went and
#| came.
unit module NX1::CLI::Track;

my constant GAP = '  ';     # before a row, and between its columns

#| show the track of the file a command line named
sub show-the-track (NX1::CLI::Request $request) is export {
    my $track = NX1::Move::Track.new(path => $request.path).look;

    return say $track.as-json if $request.as-json;
    return say-alone($track.entries) unless $*OUT.t;
    show-page(screen-of($track));
}

#| into a pipe: each change alone, as its number, when, the move, its
#| first line, who and why
sub say-alone (@entries) {
    for @entries.keys -> $index {
        my $entry = @entries[$index];
        say ($index + 1, $entry.made-at, $entry.move, $entry.change.line + 1, $entry.by, $entry.because).join("\t");
    }
}

#| the screen: the title, the changes as a table, and the one next step
sub screen-of (NX1::Move::Track $track) {
    my $path    = $track.path;
    my @entries = $track.entries;
    return (phrase('track.title-none', :$path),) unless @entries.elems;

    my @rows   = @entries.keys.map({ row-of($_ + 1, @entries[$_]) });
    my @widths = (0 .. 3).map(-> $column { @rows.map({ .[$column].chars }).max });
    return (
        phrase-counting('track.title', @entries.elems, :$path),
        '',
        |@rows.map({ line-for($_, @widths) }),
        '',
        phrase('track.next', :$path, move => @entries[@entries.end].move),
    );
}

#| a change as a row: its number, when, the move, the lines, and what
#| was said about it
sub row-of (Int $number, $entry) {
    return ($number.Str, as-read($entry.made-at), $entry.move, where-of($entry.change), said-about($entry));
}

sub line-for (@row, @widths --> Str) {
    my @padded = (0 .. 3).map({ @row[$_] ~ ' ' x (@widths[$_] - @row[$_].chars) });
    return (GAP ~ @padded.join(GAP) ~ GAP ~ @row[4]).trim-trailing;
}

#| the lines a change took the place of, or where it added some
sub where-of ($change --> Str) {
    my $went = $change.before.elems;
    return phrase('track.added-at', line => $change.line + 1) if $went == 0;
    return NX1::Text::Stretch.new(
        first => $change.line,
        last  => $change.line + $went - 1,
    ).Str;
}

#| who made a change and why, when they said, and whether the person
#| has yet to step back to it in the editor
sub said-about ($entry --> Str) {
    my @said;
    @said.push(phrase('track.by', by => $entry.by)) if $entry.by ne '';
    @said.push($entry.because) if $entry.because ne '';
    @said.push(phrase('track.unseen')) unless $entry.is-seen;
    return @said.join(GAP);
}
