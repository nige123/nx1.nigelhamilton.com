# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::CLI::Page;
use NX1::CLI::Request;
use NX1::Folders;
use NX1::JSON;
use NX1::Move::Added;
use NX1::Move::Shelf;
use NX1::Settings;
use NX1::Track::Added;
use NX1::Track::Shelf;
use NX1::Words;

#| `nx1 moves`: every move that is done to a file by name. nx1's own
#| come first, then the ones the person has added, each with what it does
#| and how it is asked for.
unit module NX1::CLI::Moves;

my constant BUILT-IN = <show find replace undo track>;
my constant GAP      = '  ';        # between the columns of a row, and before it

#| show the moves, as a screen or as JSON
sub show-the-moves (NX1::CLI::Request $request) is export {
    return say moves-as-json() if $request.as-json;
    show-page(screen-of(built-in-rows(), added-rows(), track-rows()));
}

#| the moves as JSON, for a program
sub moves-as-json (--> Str) is export {
    return json-of(%(
        schema => NX1::Settings::SCHEMA-OF-MOVES,
        folder => moves-folder().Str,
        moves  => (|built-in-rows(), |added-rows()),
        tracks  => track-rows(),
    ));
}

sub built-in-rows { return BUILT-IN.map({ row-of-a-built-in($_) }).List }
sub added-rows    { return added-moves().map({ row-of-an-added($_) }).List }
sub track-rows     { return added-tracks().map({ row-of-a-track($_) }).List }

#| the screen: the title, the two groups as tables, and the next step
sub screen-of (@built-in, @added, @tracks) {
    my @widths = widths-of((|@built-in, |@added, |@tracks));
    return (
        phrase('moves.title'),
        '',
        phrase('moves.built-in'),
        |@built-in.map({ line-for($_, @widths) }),
        '',
        phrase('moves.added') ~ ', in ' ~ with-home-as-tilde(moves-folder().Str),
        |(@added.elems ?? @added.map({ line-for($_, @widths) }) !! (phrase('moves.none-added'),)),
        |tracks-shown(@tracks, @widths),
        '',
        phrase('moves.next'),
    );
}

#| the tracks the person has added, under a heading of their own; no
#| lines at all when there are none
sub tracks-shown (@tracks, @widths) {
    return () unless @tracks.elems;
    return (
        '',
        phrase('moves.tracks') ~ ', in ' ~ with-home-as-tilde(tracks-folder().Str),
        |@tracks.map({ line-for($_, @widths) }),
    );
}

sub row-of-a-track (NX1::Track::Added $track) {
    return %(
        name    => $track.name,
        about   => $track.about,
        usage   => phrase('moves.usage.walk', name => $track.name),
        kind    => 'track',
        program => $track.program.Str,
    );
}

#| a move as a row: its name, what it does, how it is asked for
sub row-of-a-built-in (Str $name) {
    return %(
        :$name,
        about => phrase('moves.about.' ~ $name),
        usage => phrase('moves.usage.' ~ $name),
        kind  => 'built-in',
    );
}

sub row-of-an-added (NX1::Move::Added $move) {
    return %(
        name    => $move.name,
        about   => $move.about,
        usage   => phrase('moves.usage.added', name => $move.name),
        kind    => 'added',
        program => $move.program.Str,
    );
}

#| how wide the names and the abouts are, so that the columns line up
sub widths-of (@rows) {
    return (
        @rows.map({ .<name>.chars }).max,
        @rows.map({ about-shown(.<about>).chars }).max,
    );
}

sub line-for (%row, @widths --> Str) {
    my $about = about-shown(%row<about>);
    return GAP ~ padded(%row<name>, @widths[0]) ~ GAP ~ padded($about, @widths[1]) ~ GAP ~ %row<usage>;
}

#| what a move does, or that it does not say
sub about-shown (Str $about --> Str) {
    return phrase('moves.says-nothing') if $about eq '';
    return $about;
}

sub padded (Str $words, Int $width --> Str) {
    return $words ~ ' ' x ($width - $words.chars);
}
