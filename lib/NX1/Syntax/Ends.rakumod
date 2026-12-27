# Copyright Nige Ltd. Author: Nigel Hamilton.

#| Where things end in a line of code, in any of the languages nx1 reads:
#| a stretch in brackets, a stretch between two of the same mark. Each
#| answer is the place after the end, and the end of the line where the
#| thing is never closed.
unit module NX1::Syntax::Ends;

# the brackets that open a stretch, and what closes each
my constant BRACKETS = %(
    '(' => ')',
    '[' => ']',
    '{' => '}',
    '<' => '>',
    '«' => '»',
    '｢' => '｣',
);

#| does this mark open a stretch that a different mark closes?
sub is-opening-bracket (Str $mark --> Bool) is export {
    return BRACKETS{$mark}:exists;
}

#| where a stretch that opens with a mark ends: brackets nest, and any
#| other mark closes with the next of itself
sub end-of-delimited (Str $text, Int $open-at --> Int) is export {
    my $opener = $text.substr($open-at, 1);
    return end-of-bracketed($text, $open-at) if BRACKETS{$opener}:exists;
    return end-after-closer($text, $open-at + 1, $opener);
}

#| the place after the bracket that closes the one opened here, counting
#| any nested inside; the end of the line when it is never closed
sub end-of-bracketed (Str $text, Int $open-at --> Int) is export {
    my $opener = $text.substr($open-at, 1);
    my $closer = BRACKETS{$opener};
    my $depth  = 0;
    for $open-at ..^ $text.chars -> $at {
        my $character = $text.substr($at, 1);
        $depth++ if $character eq $opener;
        $depth-- if $character eq $closer;
        return $at + 1 if $depth == 0;
    }
    return $text.chars;
}

#| the place after the next closing mark that has no backslash before it;
#| the end of the line when there is none
sub end-after-closer (Str $text, Int $from, Str $closer --> Int) is export {
    my $at = $from;
    while $at < $text.chars {
        my $character = $text.substr($at, 1);
        return $at + 1 if $character eq $closer;
        $at += $character eq '\\' ?? 2 !! 1;
    }
    return $text.chars;
}
