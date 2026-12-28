# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Document;
use NX1::JSON;
use NX1::Settings;
use NX1::Text::Sections;
use NX1::Text::Stretch;
use NX1::Words;

#| The move that shows a file's lines, each with its number, and the
#| file's stamp: what a program hands back to change the file only if it
#| is still as it was read. Nothing is changed.
unit class NX1::Move::Show;

my constant Stretch = NX1::Text::Stretch;

has Str $.path;                 # the file
has     $.stretch;              # the lines asked for, as a Stretch; none for all of them
has Str $.section = '';         # ... or the section asked for, named by words on the line that opens it

has NX1::Document $.document;   # the file, once looked at
has Int $.line-count = 0;       # how many lines it has
has @.shown;                    # the lines to show: each its number paired with its text

#| read the file and take the lines asked for; dies, in words a person
#| can read, when they cannot be shown
method look {
    $!document = NX1::Document.new(path => $!path);
    die phrase('on-a-file.no-such-file') unless $!document.is-on-disk;

    my @lines = $!document.read.list;
    my $all   = Stretch.all-of(@lines);
    die phrase('on-a-file.no-such-lines', lines => $!stretch.Str) if self!asks-for-lines-not-in(@lines);
    die phrase('on-a-file.lines-or-section') if $!section ne '' and $!stretch.defined;

    my $shows    = $!section eq '' ?? ($!stretch // $all) !! stretch-of-section-named(@lines, $!section);
    $!line-count = $all.line-count;
    @!shown      = ($shows.first .. $shows.last).map({ Pair.new($_ + 1, @lines[$_]) });
    return self;
}

method !asks-for-lines-not-in (@lines --> Bool) {
    return False without $!stretch;
    return not $!stretch.is-in(@lines);
}

#| what was seen, as JSON for a program
method as-json (--> Str) {
    return json-of(%(
        schema => NX1::Settings::SCHEMA-OF-A-SHOW,
        file   => $!path,
        stamp  => $!document.stamp,
        lines  => $!line-count,
        first  => (@!shown.elems ?? @!shown[0].key !! 0),
        text   => @!shown.map({ .value }).List,
    ));
}
