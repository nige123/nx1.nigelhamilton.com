# Copyright Nige Ltd. Author: Nigel Hamilton.

#| Raku's words, for the reader of a line: which are keywords, values,
#| types and the openers of quotes and regexes, and the variable, number
#| or word that starts at a place in a line.
unit module NX1::Syntax::Raku::Lexicon;

# the words that open a quoted string, and those that open a regex
my constant STRING-WORDS = %( <q qq Q qw qww qqw qqww qx qqx>.map({ $_ => True }) );
my constant REGEX-WORDS  = %( <m rx ms s S ss tr TR>.map({ $_ => True }) );

# of those, the ones with a second part after the first: s/this/that/
my constant TWO-PART-WORDS = %( <s S ss tr TR>.map({ $_ => True }) );

# the words that are values by name
my constant VALUES = %( <True False Nil Inf NaN Empty self>.map({ $_ => True }) );

# the one type whose name has no small letter in it
my constant CAPITAL-TYPES = %( <IO>.map({ $_ => True }) );

my constant KEYWORDS = %( <
    my our has state constant anon augment supersede temp let unit
    sub method submethod multi proto only macro regex token rule
    class role grammar module package enum subset
    use no need require import export is does but of returns where handles trusts also
    if elsif else unless with orwith without for while until loop repeat
    given when default gather take do try quietly start react supply whenever emit done
    return fail die next last redo proceed succeed leave exit
    and or not xor so andthen orelse notandthen
    eq ne lt le gt ge leg cmp eqv before after div mod x xx
    BEGIN CHECK INIT END ENTER LEAVE KEEP UNDO FIRST NEXT LAST PRE POST
    CATCH CONTROL DOC CLOSE QUIT
>.map({ $_ => True }) );

#| is the word one of Raku's keywords?
sub is-keyword (Str $word --> Bool) is export {
    return KEYWORDS{$word}:exists;
}

#| is the word a value by name: True, Nil, self?
sub is-named-value (Str $word --> Bool) is export {
    return VALUES{$word}:exists;
}

#| does the word open a regex, where another quoting word opens a string?
sub opens-a-regex (Str $word --> Bool) is export {
    return REGEX-WORDS{$word}:exists;
}

#| does what the word opens have a second part: s/this/that/?
sub has-two-parts (Str $word --> Bool) is export {
    return TWO-PART-WORDS{$word}:exists;
}

#| the variable that starts a text: its sigil, a twigil if it has one, and
#| its name; a sigil alone when no name follows it
sub variable-at (Str $rest --> Str) is export {
    my $variable = $rest ~~ /^ <[$@%&]> [ <[.!*?^:=~]>? <[A..Za..z_]> [ \w | <[-']> <?before <[A..Za..z_]>> ]* [ '::' \w+ ]* || \d+ || <[_/!]> ]? /;
    return ~$variable;
}

#| the number that starts a text: 42, 1_000, 3.14, 1e-5, 0x1f
sub number-at (Str $rest --> Str) is export {
    my $number = $rest ~~ /^ [ 0x <[0..9a..fA..F_]>+ || 0b <[01_]>+ || 0o <[0..7_]>+ || \d <[\d_]>* [ '.' \d+ ]? [ <[eE]> <[+-]>? \d+ ]? ] /;
    return ~$number;
}

#| the word that starts a text: kebab-case, and `::` between its parts
sub word-at (Str $rest --> Str) is export {
    my $word = $rest ~~ /^ \w+ [ <[-']> <?before <[A..Za..z_]>> \w+ ]* [ '::' \w+ [ <[-']> <?before <[A..Za..z_]>> \w+ ]* ]* /;
    return ~$word;
}

#| the adverbs that follow a quoting word: `:to`, `:i:g`, `:x(2)`
sub adverbs-at (Str $rest --> Str) is export {
    my $adverbs = $rest ~~ /^ [ ':' \w+ [ '(' <-[)]>* ')' ]? ]* /;
    return ~$adverbs;
}

#| Does a word open a quote here? It is a quoting word, and after its
#| adverbs comes a mark to quote with: `q[`, `m/`, `s:g{`. A bracket `(`
#| makes it a call, and `=`, `,` and the like make it a name.
sub opens-a-quote (Str $word, Str $rest --> Bool) is export {
    return False unless is-quoting-word($word);
    return so $rest ~~ /^ [ ':' \w+ [ '(' <-[)]>* ')' ]? ]* <-[\w\s,;).=(]> /;
}

sub is-quoting-word (Str $word --> Bool) {
    return True if STRING-WORDS{$word}:exists;
    return REGEX-WORDS{$word}:exists;
}

sub names-a-heredoc (Str $adverbs --> Bool) is export {
    return True if $adverbs.contains(':to');
    return $adverbs.contains(':heredoc');
}

#| A type's name starts with a capital. A name all in capitals is a
#| constant and left plain, unless it has `::` in it or is a type anyway.
sub is-type-name (Str $word --> Bool) is export {
    return False unless $word ~~ /^ <[A..Z]> /;
    return True if $word.contains('::');
    return True if CAPITAL-TYPES{$word}:exists;
    return so $word ~~ /<[a..z]>/;
}

#| the words quoted from a `<`, with their brackets: `<a b c>`; nothing
#| when what follows is not a list of words
sub quoted-words-at (Str $rest --> Str) is export {
    my $words = $rest ~~ /^ '<' <[\w/.~:*+]> <-[<>()\[\]{}$@%&"',;=]>* '>' /;
    return ~$words;
}
