# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Place;

#| A step on a track: a place in a file to go to next, and what is there.
#| It is counted as people and compilers count, from line 1 and column 1.
unit class NX1::Track::Step;

has Str $.path;             # the file it is in
has Int $.line;             # its line, counted from 1
has Int $.column = 1;       # its column, counted from 1
has Str $.text   = '';      # what is said about it: the line's text, an error's words

#| where it is in its file's text, as the editor counts
method place {
    return NX1::Text::Place.at($!line - 1, $!column - 1);
}

#| where it is, as it is said: lib/Shop.rakumod:40
method where (--> Str) {
    return $!path ~ ':' ~ $!line;
}

#| the step as the line a program would print for it
method Str (--> Str) {
    return ($!path, $!line, $!column).join(':') ~ ': ' ~ $!text;
}
