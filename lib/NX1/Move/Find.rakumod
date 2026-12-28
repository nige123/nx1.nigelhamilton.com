# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Document;
use NX1::JSON;
use NX1::Settings;
use NX1::Text::Buffer;
use NX1::Text::Pattern;
use NX1::Text::Search;
use NX1::Words;

#| The move that says where something is in a file. What is looked for
#| is some words, found the way the editor's search finds them, capitals
#| not told apart; or a pattern, which is a Raku regex and means exactly
#| what it says. Each place found is a hit: its line, its column and the
#| line's text. Nothing is changed.
unit class NX1::Move::Find;

has Str  $.path;                    # the file
has Str  $.words;                   # what is looked for
has Bool $.is-pattern = False;      # are the words a Raku regex?

has NX1::Document $.document;       # the file, once looked at
has @.hits;                         # each hit: its line, its column, and the line's text

#| read the file and find every hit; dies, in words a person can read,
#| when it cannot be searched
method look {
    die phrase('find.needs-words') if $!words eq '';
    my $pattern = self!pattern;     # a pattern nx1 does not take is said before any file is read

    $!document = NX1::Document.new(path => $!path);
    die phrase('on-a-file.no-such-file') unless $!document.is-on-disk;

    my @lines = $!document.read.list;
    @!hits = $!is-pattern ?? hits-of-a-pattern(@lines, $pattern) !! hits-of-the-words(@lines, $!words);
    return self;
}

method !pattern {
    return NX1::Text::Pattern unless $!is-pattern;
    return NX1::Text::Pattern.of($!words);
}

#| what was found, as JSON for a program
method as-json (--> Str) {
    return json-of(%(
        schema => NX1::Settings::SCHEMA-OF-A-FIND,
        file   => $!path,
        stamp  => $!document.stamp,
        sought => $!words,
        regex  => $!is-pattern,
        hits   => @!hits.List,
    ));
}

sub hits-of-the-words (@lines, Str $words) {
    my $buffer = NX1::Text::Buffer.new(lines => @lines);
    return every-match($buffer, $words).map({ hit-at(@lines, .line, .column) }).List;
}

#| A pattern is matched against the whole text, so it can run over the
#| end of a line; a hit is where the match starts.
sub hits-of-a-pattern (@lines, NX1::Text::Pattern $pattern) {
    my $text = @lines.join("\n");
    return $pattern.matches-in($text).map({ hit-at-offset(@lines, $text, .key) }).List;
}

sub hit-at-offset (@lines, Str $text, Int $offset) {
    my $above = $text.substr(0, $offset);
    my $line  = $above.indices("\n").elems;
    return hit-at(@lines, $line, $offset - (($above.rindex("\n") // -1) + 1));
}

#| a hit as a program reads it, counted from 1 as people count
sub hit-at (@lines, Int $line, Int $column) {
    return %(
        line   => $line + 1,
        column => $column + 1,
        text   => @lines[$line],
    );
}
