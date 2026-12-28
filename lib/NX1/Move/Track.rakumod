# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Document::Journal;
use NX1::JSON;
use NX1::Settings;

#| The move that shows a file's track: the changes made to it from the
#| command line or by a program, oldest first, each with when it was
#| made, the move that made it, who made it and why when they said, and
#| whether the person has stepped back to it in the editor yet. It is
#| the file's timeline. Nothing is changed.
unit class NX1::Move::Track;

has Str $.path;         # the file
has @.entries;          # the changes kept of it, oldest first, once looked at

#| read what is kept of the file's changes
method look {
    @!entries = NX1::Document::Journal.of($!path).entries;
    return self;
}

#| the track as JSON, for a program
method as-json (--> Str) {
    return json-of(%(
        schema  => NX1::Settings::SCHEMA-OF-A-TRACK,
        file    => $!path,
        changes => @!entries.keys.map({ facts-of($_ + 1, @!entries[$_]) }).List,
    ));
}

#| one change as a program reads it, numbered from the oldest
sub facts-of (Int $number, $entry) {
    return %(
        :$number,
        made-at => $entry.made-at,
        move    => $entry.move,
        first   => $entry.change.line + 1,
        before  => $entry.change.before.List,
        after   => $entry.change.after.List,
        seen    => $entry.is-seen,
        by      => $entry.by,
        because => $entry.because,
    );
}
