# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Buffer;
use NX1::Text::Place;

#| The token at a place: the whole word the cursor is on, or the one that
#| ends just before it. A word is letters, digits and underscores, with a
#| hyphen or an apostrophe inside it counted in, so a name in kebab-case
#| is one token. It is what a jump looks for.
unit module NX1::Text::Token;

#| the token at a place; '' where the place is on no word and after none
sub token-at (NX1::Text::Buffer $buffer, NX1::Text::Place $place --> Str) is export {
    my $line = $buffer.line($place.line);
    my $word = words-in($line).first({ .from <= $place.column <= .to });
    return '' without $word;
    return $word.Str;
}

#| every word in a line, each knowing where it starts and ends
sub words-in (Str $line) {
    return $line.match(/ \w+ [ <[\-']> \w+ ]* /, :g).List;
}
