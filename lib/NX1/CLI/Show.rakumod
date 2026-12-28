# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::CLI::Page;
use NX1::CLI::Request;
use NX1::Document;
use NX1::Move::Show;
use NX1::Words;

#| `nx1 show`: a file's lines, each with its number. On a terminal they
#| come under a title; into a pipe they come alone, a number, a tab and
#| the line; as JSON they come with the file's stamp, which a program
#| hands back to change the file only if it is still as it was read.
unit module NX1::CLI::Show;

#| show the lines a command line asked for; ends nx1 with 1 when they
#| cannot be shown
sub show-the-file (NX1::CLI::Request $request) is export {
    my $show = NX1::Move::Show.new(
        path    => $request.path,
        stretch => $request.stretch,
        section => $request.section,
    );
    my $seen = try $show.look;
    stop-with(phrase('on-a-file.failed', move => 'show', path => $request.path, complaint => $!.message)) without $seen;

    return say $show.as-json if $request.as-json;
    return say-alone($show.shown) unless $*OUT.t;
    show-page((title-for($show.document, $request.stretch, $show.line-count), '', |numbered($show.shown)));
}

#| into a pipe: each line alone, as its number, a tab and its text
sub say-alone (@shown) {
    say .key ~ "\t" ~ .value for @shown;
}

#| the title: which file, and which of its lines
sub title-for (NX1::Document $document, $asked-for, Int $count --> Str) {
    my $path = $document.path;
    return phrase('show.title', :$path, :$count, lines => $asked-for.Str) with $asked-for;
    return phrase('show.title-empty', :$path) if $count == 0;
    return phrase-counting('show.title-all', $count, :$path);
}

#| the lines with their numbers, lined up on the right of the numbers
sub numbered (@shown) {
    my $width = (@shown.map({ .key.chars }).max max 1);
    return @shown.map({ ' ' x ($width - .key.chars) ~ .key ~ '  ' ~ .value }).List;
}
