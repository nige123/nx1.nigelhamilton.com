# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::JSON;
use NX1::Move::Outcome;
use NX1::Settings;
use NX1::Text::Change;
use NX1::Text::Stretch;
use NX1::Words;

#| The receipt for a move done on a file from the command line: which
#| lines changed, what went and what came, and how to take it back. For
#| a person it is a short screen; for a program, one line of JSON that
#| holds the same facts.
unit module NX1::CLI::Receipt;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::RECEIPT-SHOWS-LINES as a call when an operator follows it.
my constant RECEIPT-SHOWS-LINES = NX1::Settings::RECEIPT-SHOWS-LINES;
my constant SCHEMA-OF-A-CHANGE  = NX1::Settings::SCHEMA-OF-A-CHANGE;

#| the receipt as a screen: the title first, and how things stand last
sub receipt-lines (NX1::Move::Outcome $outcome) is export {
    my $title = title-of($outcome);
    return ($title, '', phrase('receipt.unchanged', move => $outcome.move)) unless $outcome.has-changed;

    return (
        $title,
        '',
        |rows-above-the-change($outcome),
        row-for($outcome.change),
        |shown('receipt.went', $outcome.change.before),
        |shown('receipt.came', $outcome.change.after),
        |rows-below-the-change($outcome),
        '',
        last-line-of($outcome),
    );
}

sub title-of (NX1::Move::Outcome $outcome --> Str) {
    my $key = $outcome.was-only-tried ?? 'receipt.title-tried' !! 'receipt.title';
    return phrase($key, move => $outcome.move, path => $outcome.path);
}

#| the receipt as JSON, for a program
sub receipt-as-json (NX1::Move::Outcome $outcome --> Str) is export {
    my %facts =
        schema   => SCHEMA-OF-A-CHANGE,
        move     => $outcome.move,
        file     => $outcome.path,
        happened => $outcome.happened,
        stamp    => $outcome.stamp;
    return json-of(%facts) unless $outcome.has-changed;

    %facts<first>     = $outcome.change.line + 1;
    %facts<before>    = $outcome.change.before.List;
    %facts<after>     = $outcome.change.after.List;
    %facts<kept>      = $outcome.is-kept;
    %facts<took-back> = $outcome.took-back if $outcome.took-back ne '';
    %facts<by>        = $outcome.by        if $outcome.by ne '';
    %facts<because>   = $outcome.because   if $outcome.because ne '';
    return json-of(%facts);
}

#| an undo says first what it took back
sub rows-above-the-change (NX1::Move::Outcome $outcome) {
    return () if $outcome.took-back eq '';
    return (phrase('receipt.took-back', move => $outcome.took-back, made-at => as-read($outcome.made-at)),);
}

#| a time as a person reads it: 2026-12-28T06:55:50Z is 2026-12-28 06:55 UTC
sub as-read (Str $utc --> Str) is export {
    return $utc unless $utc ~~ /^ (\d+ '-' \d+ '-' \d+) 'T' (\d+ ':' \d+) /;
    return $0 ~ ' ' ~ $1 ~ ' UTC';
}

#| a change that could not be kept says so, under what it changed
sub rows-below-the-change (NX1::Move::Outcome $outcome) {
    return () if $outcome.is-kept or $outcome.was-only-tried;
    return (phrase('receipt.not-kept'),);
}

#| the row that says which lines changed: swapped, added or removed
sub row-for (NX1::Text::Change $change --> Str) {
    my $went = $change.before.elems;
    my $came = $change.after.elems;
    return phrase-counting('receipt.added', $came, line => $change.line + 1) if $went == 0;

    my $lines = NX1::Text::Stretch.new(
        first => $change.line,
        last  => $change.line + $went - 1,
    ).Str;
    return phrase('receipt.removed', :$lines) if $came == 0;
    return phrase('receipt.changed', :$lines) if $came == $went;
    return phrase-counting('receipt.changed-to', $came, :$lines);
}

#| some lines that went or came, each marked, and only so many of them
sub shown (Str $marked-as, @lines) {
    my @first = @lines.head(RECEIPT-SHOWS-LINES).map({ phrase($marked-as, text => $_) });
    my $more  = @lines.elems - @first.elems;
    return @first.List if $more == 0;
    return (|@first, phrase-counting('receipt.more', $more));
}

#| the last line: the one next step, or that there is none to take
sub last-line-of (NX1::Move::Outcome $outcome --> Str) {
    return phrase('receipt.tried') if $outcome.was-only-tried;
    return phrase('receipt.undone', move => $outcome.took-back) if $outcome.took-back ne '';
    return phrase('receipt.done', move => $outcome.move) unless $outcome.is-kept;
    return phrase('receipt.next-undo', path => $outcome.path);
}
