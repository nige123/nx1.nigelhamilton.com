# Copyright Nige Ltd. Author: Nigel Hamilton.

#| Where the things that are Raku's own end in a line: a quote with its
#| adverbs, a double-quoted string with blocks in it, a regex. Each answer
#| is the place after the end, and the end of the line where the thing is
#| never closed.
use NX1::Syntax::Ends;

unit module NX1::Syntax::Raku::Ends;

#| is this `#` the start of an embedded comment, #`( like this )?
sub opens-embedded-comment (Str $text, Int $at --> Bool) is export {
    return False unless $text.substr($at, 2) eq '#`';
    return is-opening-bracket($text.substr($at + 2, 1));
}

#| Where a quote ends: after its closing mark, and for `s/this/that/`
#| after the mark that closes its second part.
sub end-of-quote (Str $text, Int $open-at, Bool :$has-two-parts --> Int) is export {
    my $end = end-of-delimited($text, $open-at);
    return $end unless $has-two-parts;
    return $end if is-opening-bracket($text.substr($open-at, 1));      # s[this] = that: one part
    return end-after-closer($text, $end, $text.substr($open-at, 1));
}

#| Where a double-quoted string ends. It may hold blocks of code in { },
#| and a `"` inside a block opens a string of its own.
sub end-of-double-quoted (Str $text, Int $open-at --> Int) is export {
    my $at    = $open-at + 1;
    my $depth = 0;                                          # how many { } blocks deep
    while $at < $text.chars {
        my $character = $text.substr($at, 1);
        return $at + 1 if $character eq '"' and $depth == 0;

        $depth++ if $character eq '{';
        $depth-- if $character eq '}' and $depth > 0;
        $at = place-after-in-string($text, $at, $character);
    }
    return $text.chars;
}

#| the next place to look in a double-quoted string: past an escaped
#| character, or past a whole string inside one of its blocks
sub place-after-in-string (Str $text, Int $at, Str $character --> Int) {
    return $at + 2 if $character eq '\\';
    return end-of-double-quoted($text, $at) if $character eq '"';
    return $at + 1;
}

#| the place after the `/` that closes a regex opened here; none when the
#| line has no such `/`
sub end-of-regex (Str $text, Int $open-at) is export {
    my $at = $open-at + 1;
    while $at < $text.chars {
        my $character = $text.substr($at, 1);
        return $at + 1 if $character eq '/';
        $at = place-after-in-regex($text, $at, $character);
    }
    return Int;
}

#| the next place to look in a regex: past an escaped character, or past
#| a quoted string, which may hold a `/` of its own
sub place-after-in-regex (Str $text, Int $at, Str $character --> Int) {
    return $at + 2 if $character eq '\\';
    return end-after-closer($text, $at + 1, $character) if $character eq "'" | '"';
    return $at + 1;
}
