# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Document;
use NX1::Document::Folder;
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
#| line's text. Given a folder in place of a file, it looks through every
#| text file under it, and each hit says which file it is in. Nothing is
#| changed.
unit class NX1::Move::Find;

has Str  $.path;                    # the file, or a folder to look through
has Str  $.words;                   # what is looked for
has Bool $.is-pattern = False;      # are the words a Raku regex?

has NX1::Document $.document;       # the file, once looked at
has @.hits;                         # each hit: its line, its column, and the line's text
has Bool $.is-in-a-folder = False;  # was a folder looked through? Each hit then names its file

#| read the file and find every hit; dies, in words a person can read,
#| when it cannot be searched
method look {
    die phrase('find.needs-words') if $!words eq '';
    my $pattern = self!pattern;     # a pattern nx1 does not take is said before any file is read
    return self!look-through-the-folder($pattern) if $!path.IO.d;

    $!document = NX1::Document.new(path => $!path);
    die phrase('on-a-file.no-such-file') unless $!document.is-on-disk;

    @!hits = self!hits-in($!document.read.list, $pattern);
    return self;
}

#| every text file under the folder is read, and its hits name it; a
#| file that cannot be read is passed over
method !look-through-the-folder ($pattern) {
    $!is-in-a-folder = True;
    for text-files-under($!path.IO) -> $file {
        my $lines = try NX1::Document.new(path => $file.Str).read;
        next without $lines;
        @!hits.push(in-the-file($_, $file.Str)) for self!hits-in($lines.list, $pattern);
    }
    return self;
}

method !hits-in (@lines, $pattern) {
    return hits-of-a-pattern(@lines, $pattern) if $!is-pattern;
    return hits-of-the-words(@lines, $!words);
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
        stamp  => ($!is-in-a-folder ?? '' !! $!document.stamp),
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

#| a hit, with the file it is in
sub in-the-file (%hit, Str $file) {
    my %named = %hit;
    %named<file> = $file;
    return %named;
}

#| a hit as a program reads it, counted from 1 as people count
sub hit-at (@lines, Int $line, Int $column) {
    return %(
        line   => $line + 1,
        column => $column + 1,
        text   => @lines[$line],
    );
}
