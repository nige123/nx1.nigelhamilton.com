# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Change;
use NX1::Text::Place;

#| One entry in a file's journal: a change made to it from the command
#| line, the move that made it and when, who made it and why when they
#| said, and whether the person has been shown it in the editor since. It is written the way a diff is read: a
#| line that says what and when, the lines that went, the lines that came.
unit class NX1::Document::Journal::Entry;

my constant WENT = '-';         # what starts a line that went
my constant CAME = '+';         # ... and a line that came
my constant BY      = 'by ';        # what starts the line that says who
my constant BECAUSE = 'because ';   # ... and the one that says why

has Str  $.made-at;             # when, as UTC: 2026-12-28T06:45:17Z
has Str  $.move;                # the move that made it
has Str  $.by      = '';        # who made it, when they said: a program's name
has Str  $.because = '';        # why, when they said
has Bool $.is-seen is rw = False;
has NX1::Text::Change $.change;

#| the entry a change makes now
method of (NX1::Text::Change $change, Str :$move, Str :$by = '', Str :$because = '') {
    return self.new(
        made-at => DateTime.now.utc.truncated-to('second').Str,
        by      => on-one-line($by),
        because => on-one-line($because),
        :$move,
        :$change,
    );
}

#| the lines it is written as
method as-lines {
    my $seen = $!is-seen ?? 'seen' !! 'unseen';
    return (
        ('change', $!made-at, $!move, $!change.line, $seen).join(' '),
        |said-as(BY, $!by),
        |said-as(BECAUSE, $!because),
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
        by      => said-in(@lines, BY),
        because => said-in(@lines, BECAUSE),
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

#| who or why as the line it is written as; no line when it was not said
sub said-as (Str $word, Str $said) {
    return () if $said eq '';
    return ($word ~ $said,);
}

#| who or why, read back from an entry's lines; '' when it was not said
sub said-in (@lines, Str $word --> Str) {
    my $line = @lines.first({ .starts-with($word) });
    return '' without $line;
    return $line.substr($word.chars);
}

#| words kept to one line, as an entry's lines each are
sub on-one-line (Str $words --> Str) {
    return $words.subst(/\s+/, ' ', :g).trim;
}
