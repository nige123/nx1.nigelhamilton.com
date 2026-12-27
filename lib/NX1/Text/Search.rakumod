# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Buffer;
use NX1::Text::Place;

#| Finds words in the text. Capitals are not told apart, and a match lies
#| within one line. A match is the place it starts at.
unit module NX1::Text::Search;

my constant Place = NX1::Text::Place;

#| the first match at or after a place, reading on to the end of the
#| text; no place when there is none
sub find-from (NX1::Text::Buffer $buffer, Str $needle, Place $from) is export {
    my $wanted = $needle.lc;
    my $column = $from.column;
    for $from.line ..^ $buffer.line-count -> $line {
        my $found = $buffer.line($line).lc.index($wanted, $column);
        return Place.at($line, $found) with $found;
        $column = 0;
    }
    return Place;
}

#| every place a match starts at, from the top of the text to its foot
sub every-match (NX1::Text::Buffer $buffer, Str $needle) is export {
    return () if $needle eq '';

    my @matches;
    my $found = find-from($buffer, $needle, $buffer.start);
    while $found.defined {
        @matches.push($found);
        $found = find-from($buffer, $needle, Place.at($found.line, $found.column + 1));
    }
    return @matches.List;
}
