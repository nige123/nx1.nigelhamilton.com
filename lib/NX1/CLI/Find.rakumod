# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::CLI::Page;
use NX1::CLI::Request;
use NX1::Move::Find;
use NX1::Words;

#| `nx1 find`: where some words are in a file, or in every text file
#| under a folder, or where a Raku regex matches. On a terminal the places come under a title, with the way to
#| open the file at the first; into a pipe they come alone, a line, a
#| column and the line's text, parted by tabs; as JSON they come with
#| the file's stamp.
unit module NX1::CLI::Find;

my constant GAP = '  ';     # before a row, and between where a hit is and its text

#| say where what a command line asked for is; ends nx1 with 1 when the
#| file cannot be searched
sub find-in-the-file (NX1::CLI::Request $request) is export {
    my $find = NX1::Move::Find.new(
        path       => $request.path,
        words      => $request.words[0],
        is-pattern => $request.as-pattern,
    );
    my $found = try $find.look;
    stop-with(phrase('on-a-file.failed', move => 'find', path => $request.path, complaint => $!.message)) without $found;

    return say $find.as-json if $request.as-json;
    return say-alone($find.hits) unless $*OUT.t;
    show-page(screen-of($find));
}

#| into a pipe: each hit alone, as its line, its column and its text
sub say-alone (@hits) {
    say (|file-of($_), .<line>, .<column>, .<text>).join("\t") for @hits;
}

#| the file a hit names, when a folder was looked through; nothing when
#| the one file was
sub file-of (%hit) {
    return () without %hit<file>;
    return (%hit<file>,);
}

#| the screen: the title, the places, and the one next step
sub screen-of (NX1::Move::Find $find) {
    my $path = $find.path;
    my @hits = $find.hits;
    return (phrase('find.title-none', :$path, words => $find.words),) unless @hits.elems;

    my $width = @hits.map({ where-of($_).chars }).max;
    return (
        phrase-counting('find.title', @hits.elems, :$path, words => $find.words),
        '',
        |@hits.map({ GAP ~ where-of($_) ~ ' ' x ($width - where-of($_).chars) ~ GAP ~ .<text> }),
        '',
        phrase('find.next', path => (@hits[0]<file> // $path), line => @hits[0]<line>, column => @hits[0]<column>),
    );
}

#| where a hit is, as a person reads it: 12:5
sub where-of (%hit --> Str) {
    return (|file-of(%hit), %hit<line>, %hit<column>).join(':');
}
