# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Change;
use NX1::Text::Place;

#| One entry in a file's journal: a change made to it from the command
#| line, the move that made it and when, and whether the person has been
#| shown it in the editor since. It is written the way a diff is read: a
#| line that says what and when, the lines that went, the lines that came.
unit class NX1::Document::Journal::Entry;

my constant WENT = '-';         # what starts a line that went
my constant CAME = '+';         # ... and a line that came

has Str  $.made-at;             # when, as UTC: 2026-12-28T06:45:17Z
has Str  $.move;                # the move that made it
has Bool $.is-seen is rw = False;
has NX1::Text::Change $.change;

#| the entry a change makes now
method of (NX1::Text::Change $change, Str :$move) {
    return self.new(
        made-at => DateTime.now.utc.truncated-to('second').Str,
        :$move,
        :$change,
    );
}

#| the lines it is written as
method as-lines {
    my $seen = $!is-seen ?? 'seen' !! 'unseen';
    return (
        ('change', $!made-at, $!move, $!change.line, $seen).join(' '),
        |$!change.before.map({ WENT ~ $_ }),
        |$!change.after.map({ CAME ~ $_ }),
    );
}

#| the entry some such lines hold; none when the first does not say so
method from-lines (@lines) {
    my ($word, $made-at, $move, $line, $seen) = (@lines[0] // '').split(' ');
    return NX1::Document::Journal::Entry if $word ne 'change';
    return NX1::Document::Journal::Entry without $seen;         # a line cut short

    my @before = @lines.grep({ .starts-with(WENT) }).map({ .substr(1) });
    my @after  = @lines.grep({ .starts-with(CAME) }).map({ .substr(1) });
    my $at     = NX1::Text::Place.at(+$line, 0);
    return self.new(
        :$made-at,
        :$move,
        is-seen => $seen eq 'seen',
        change  => NX1::Text::Change.new(
            line          => +$line,
            before        => @before,
            after         => @after,
            cursor-before => $at,
            cursor-after  => $at,
        ),
    );
}

#| does a line of a journal start an entry?
method starts-at (Str $line --> Bool) {
    return $line.starts-with('change ');
}
