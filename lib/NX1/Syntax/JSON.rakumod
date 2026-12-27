# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Syntax::Ends;
use NX1::Syntax::Reader;

#| One line of JSON, read for what to highlight in it: the keys, the
#| strings, and the values that are not strings (numbers, true, false,
#| null). Nothing in JSON runs on from one line to the next.
unit class NX1::Syntax::JSON does NX1::Syntax::Reader;

has Int $!at = 0;       # how far along the line the reading has got

submethod TWEAK {
    self!read-next-thing while $!at < $!text.chars;
}

#| no line of JSON leaves the next one inside anything
method state-left-by (Str $text, Str $state-before --> Str) {
    return '';
}

#| a string, a value, or else a character to pass over
method !read-next-thing {
    my $rest = self.rest-from($!at);
    return self!read-string if $rest.starts-with('"');

    my $value = $rest ~~ /^ [ '-'? \d+ [ '.' \d+ ]? [ <[eE]> <[+-]>? \d+ ]? | 'true' | 'false' | 'null' ] <!before \w> /;
    return self!read-to($!at + $value.chars, 'value') if $value;
    $!at++;
}

#| a string is a key when a colon follows it
method !read-string {
    my $end    = end-after-closer($!text, $!at + 1, '"');
    my $is-key = so self.rest-from($end) ~~ /^ \s* ':' /;
    self!read-to($end, $is-key ?? 'key' !! 'string');
}

#| highlight from here to an end, and carry on from there
method !read-to (Int $end, Str $kind) {
    self.highlight($!at, $end, $kind);
    $!at = $end;
}
