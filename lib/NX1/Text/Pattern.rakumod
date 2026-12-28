# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Pattern::Grammar;
use NX1::Words;

#| A pattern: a Raku regex, given as words, that text is searched with.
#| It is read by a grammar first, which takes only regexes that match
#| text and run no code, so a pattern is safe to take from a command
#| line or from a program. A pattern finds the stretches of a text it
#| matches, and swaps them for other words.
unit class NX1::Text::Pattern;

my constant LONGEST-SHOWN = 24;     # how much of what was not understood a complaint quotes

has Str $.words;                    # the regex, as it was given

#| the pattern some words make; dies, in words a person can read, when
#| they are not a regex nx1 takes
method of (Str $words) {
    die phrase('pattern.is-empty') if $words.trim eq '';
    die phrase('pattern.not-taken', not-read => not-read-of($words)) unless NX1::Text::Pattern::Grammar.parse($words);

    my $pattern = self.new(:$words);
    my $tried   = try $pattern.matches-in('');      # Raku has the last word on what a regex is
    die phrase('pattern.not-a-regex', says => $!.message.lines.head(3).join(' ')) without $tried;
    return $pattern;
}

#| Where it matches in some text: each match as the pair of where it
#| starts and where it ends, in the order they come. A match of no
#| characters is not one.
method matches-in (Str $text) {
    my $regex   = $!words;
    my @matches = $text.match(/ <$regex> /, :g);
    return @matches.grep({ .to > .from }).map({ Pair.new(.from, .to) }).List;
}

#| the text with each match swapped for other words, taken as they are
method swapped-in (Str $text, Str $with --> Str) {
    my $swapped = $text;
    for self.matches-in($text).reverse -> $match {
        $swapped = $swapped.substr(0, $match.key) ~ $with ~ $swapped.substr($match.value);
    }
    return $swapped;
}

#| What the grammar could not read: the words from where it stopped,
#| cut short. The grammar is tried on shorter and shorter starts until
#| one is read; the trouble is in the word that start ends in, so what
#| is shown begins at that word.
sub not-read-of (Str $words --> Str) {
    my $read  = (0 ..^ $words.chars).reverse.first({ reads-the-start($words, $_) }) // 0;
    my $start = ($words.substr(0, $read).rindex(' ') // -1) + 1;
    my $rest  = $words.substr($start).trim;
    return $rest if $rest.chars <= LONGEST-SHOWN;
    return $rest.substr(0, LONGEST-SHOWN) ~ '...';
}

sub reads-the-start (Str $words, Int $chars --> Bool) {
    return so NX1::Text::Pattern::Grammar.parse($words.substr(0, $chars));
}
