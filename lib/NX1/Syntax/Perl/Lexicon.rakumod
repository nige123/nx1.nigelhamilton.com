# Copyright Nige Ltd. Author: Nigel Hamilton.

#| Perl's words: the keywords and the functions built in, the values with
#| names, the words that quote, and what a variable or a number looks like
#| where one starts.
unit module NX1::Syntax::Perl::Lexicon;

# words that declare, steer or join; a term is wanted after each
my constant KEYWORDS = %( <
    my our local state sub package use no require return
    if elsif else unless while until for foreach do eval
    last next redo goto and or not xor
    eq ne lt gt le ge cmp x
    BEGIN END
>.map({ $_ => True }) );

# functions built in, which take what follows them: a term is wanted after each
my constant BUILT-IN = %( <
    print printf say sprintf push pop shift unshift splice join split map grep sort reverse
    keys values each exists delete defined ref bless die warn open close binmode
    chomp chop chdir mkdir rmdir unlink rename opendir readdir closedir
    length substr index rindex lc uc lcfirst ucfirst abs int sqrt
    wantarray scalar sleep exit system exec local time localtime gmtime
>.map({ $_ => True }) );

# values that have names
my constant NAMED-VALUES = %( <undef __PACKAGE__ __FILE__ __LINE__ __SUB__ STDIN STDOUT STDERR>.map({ $_ => True }) );

# the words that open a quote, and whether what they quote is a regex
my constant QUOTING = %(
    'q'  => 'string',
    'qq' => 'string',
    'qw' => 'string',
    'qx' => 'string',
    'm'  => 'regex',
    'qr' => 'regex',
    's'  => 'regex',
    'tr' => 'regex',
    'y'  => 'regex',
);

# the quoting words that take two parts: s/this/that/
my constant TWO-PARTS = %( <s tr y>.map({ $_ => True }) );

#| is this word a keyword, or a function built in?
sub is-perl-keyword (Str $word --> Bool) is export {
    return True if KEYWORDS{$word}:exists;
    return BUILT-IN{$word}:exists;
}

#| is this word a value with a name?
sub is-perl-value (Str $word --> Bool) is export {
    return NAMED-VALUES{$word}:exists;
}

#| the kind of thing a quoting word quotes: 'string' or 'regex'; '' for
#| a word that does not quote
sub kind-quoted-by (Str $word --> Str) is export {
    return QUOTING{$word} // '';
}

#| does this quoting word take two parts?
sub quotes-two-parts (Str $word --> Bool) is export {
    return TWO-PARTS{$word}:exists;
}

#| May a quote open here, after a quoting word? Hard against the word any
#| mark opens one but those that could not: `=`, `,`, `;`, `)` and `.`.
#| After a space only a bracket does.
sub may-open-a-quote (Str $after --> Bool) is export {
    return False if $after eq '';
    return False if $after ~~ /^ <[\w=,;).]> /;
    return True  unless $after ~~ /^ \s /;
    return so $after ~~ /^ \s+ <[({\[<]> /;
}

#| the variable that starts some text: its sigil and name, `$#last`,
#| `@$ref`, `$Some::name`, or one of the variables that are a mark, such
#| as `$_`, `$1` and `$@`. A sigil alone is what comes back when no
#| variable starts here.
sub perl-variable-at (Str $text --> Str) is export {
    my $named = $text ~~ /^ <[$@%&]> '#'? '$'* '::'? \w+ [ '::' \w+ ]* /;
    return $named.Str if $named;

    my $marked = $text ~~ /^ '$' <[!@/\\,;.&+^~|?"0]> /;
    return $marked.Str if $marked;
    return $text.substr(0, 1);
}

#| the number that starts some text
sub perl-number-at (Str $text --> Str) is export {
    my $number = $text ~~ /^ [ '0x' <[0..9a..fA..F_]>+ | '0b' <[01_]>+ | \d <[\d_]>* [ '.' \d+ ]? [ <[eE]> <[+-]>? \d+ ]? ] /;
    return $number.Str;
}

#| the word that starts some text: a name, with any `::` inside it
sub perl-word-at (Str $text --> Str) is export {
    my $word = $text ~~ /^ \w+ [ '::' \w+ ]* /;
    return $word.Str;
}
