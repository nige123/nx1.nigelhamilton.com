# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Pattern;
use NX1::Words;

#| The move that swaps one stretch of text for another, by name from the
#| command line. The text to go is given exactly, and must be there once:
#| a stretch that is not there, or is there several times, changes
#| nothing, so a change is never made in the wrong place. The text to go
#| can be a pattern instead, a Raku regex, and what it matches goes.
unit class NX1::Move::Replace;

my constant LONGEST-SHOWN = 40;     # how much of the text looked for a complaint quotes

has Str  $.old;                     # the text to go, exactly as it stands
has Str  $.with;                    # what takes its place
has Bool $.everywhere = False;      # swap it wherever it is, and not only where it is once
has Bool $.is-pattern = False;      # is the text to go a Raku regex?

method name (--> Str) { 'replace' }

#| the text with the swap made; dies, in words a person can read, when
#| the text to go is not there to be swapped
method new-text-for (Str $text, *% --> Str) {
    die phrase('replace.needs-old') if $!old eq '';

    my $pattern = self!pattern;
    my $found   = $!is-pattern ?? $pattern.matches-in($text).elems !! $text.indices($!old).elems;
    die phrase('replace.not-found', old => self!old-in-brief) if $found == 0;
    die phrase('replace.found-several', old => self!old-in-brief, count => $found) if $found > 1 and not $!everywhere;

    return $pattern.swapped-in($text, $!with) if $!is-pattern;
    return $text.split($!old).join($!with);
}

#| the text to go as a pattern, when it is one; dies when nx1 does not take it
method !pattern {
    return NX1::Text::Pattern unless $!is-pattern;
    return NX1::Text::Pattern.of($!old);
}

#| the text looked for, short enough to say on one line
method !old-in-brief (--> Str) {
    my $first = $!old.lines[0] // '';
    return $first if $first.chars <= LONGEST-SHOWN and $first eq $!old;
    return $first.substr(0, min($first.chars, LONGEST-SHOWN)) ~ '...';
}
