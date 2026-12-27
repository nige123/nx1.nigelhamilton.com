# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;
use NX1::Text::Buffer;
use NX1::Text::Place;

#| Completion: the words in the text that carry on from the one being
#| typed. They are looked for around the cursor, the nearest line first,
#| so what is offered is what the text nearby is already about. A word is
#| letters, digits and underscores, with `-` or `'` inside it: a name in
#| kebab-case is one word, and so is "don't".
unit module NX1::Text::Completion;

my constant Place = NX1::Text::Place;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::COMPLETION-REACH as a call when an operator follows it.
my constant REACH          = NX1::Settings::COMPLETION-REACH;
my constant FEWEST-LETTERS = NX1::Settings::FEWEST-LETTERS-TO-COMPLETE;

#| The stem: the start of a word, as it stands just before a place with
#| no more of the word after it. '' where no word is being typed, or too
#| little of one to go on.
sub stem-before (NX1::Text::Buffer $buffer, Place $place --> Str) is export {
    my $line = $buffer.line($place.line);
    return '' if $line.substr($place.column, 1) ~~ / \w /;      # inside a word, not at its end

    my $stem = $line.substr(0, $place.column) ~~ / \w+ [ <[\-']> \w+ ]* <[\-']>? $ /;
    return '' unless $stem;
    return '' if $stem.chars < FEWEST-LETTERS;
    return $stem.Str;
}

#| every word that carries on from the stem before a place, the nearest first
sub completions-at (NX1::Text::Buffer $buffer, Place $place) is export {
    my $stem = stem-before($buffer, $place);
    return () if $stem eq '';

    my @words;
    for lines-around($place.line, $buffer.line-count) -> $line {
        @words.append(carrying-on($stem, $buffer.line($line)));
    }
    return @words.unique.List;
}

#| the first of them, which is the one offered; '' when there is none
sub first-completion-at (NX1::Text::Buffer $buffer, Place $place --> Str) is export {
    my $stem = stem-before($buffer, $place);
    return '' if $stem eq '';

    for lines-around($place.line, $buffer.line-count) -> $line {
        my @words = carrying-on($stem, $buffer.line($line));
        return @words[0] if @words.elems;
    }
    return '';
}

#| the words in a line that start with a stem and go on past it
sub carrying-on (Str $stem, Str $line) {
    return () unless $line.contains($stem);                     # most lines are passed over at a glance

    my @words = $line.comb(/ \w+ [ <[\-']> \w+ ]* /);
    return @words.grep({ .starts-with($stem) and .chars > $stem.chars }).List;
}

#| the lines within reach of a line, the nearest first: the line itself,
#| then the one above, the one below, two above, two below
sub lines-around (Int $line, Int $line-count) {
    my @lines = $line;
    for 1 .. REACH -> $away {
        @lines.push($line - $away) if $line - $away >= 0;
        @lines.push($line + $away) if $line + $away < $line-count;
    }
    return @lines.List;
}
