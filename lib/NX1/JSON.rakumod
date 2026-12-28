# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::JSON::Grammar;
use NX1::JSON::Values;

#| JSON, written and read: what nx1 prints for a program to read, and
#| what a program sends it. Words, numbers, yes or no, nothing, lists
#| and things with named parts, on one line. The parts of a thing are
#| written in order of name, so the same facts are always the same line.
#| What is sent is read by a grammar.
unit module NX1::JSON;

# what stands for a character that JSON does not take as it is
my constant ESCAPES = %(
    '"'  => '\\"',
    '\\' => '\\\\',
    "\n" => '\\n',
    "\r" => '\\r',
    "\t" => '\\t',
);

#| a value as JSON
sub json-of ($value --> Str) is export {
    return 'null' without $value;
    given $value {
        when Bool        { return $value ?? 'true' !! 'false' }
        when Numeric     { return $value.Str }
        when Str         { return quoted($value) }
        when Associative { return '{' ~ $value.sort.map({ quoted(.key) ~ ':' ~ json-of(.value) }).join(',') ~ '}' }
        when Positional  { return '[' ~ $value.map({ json-of($_) }).join(',') ~ ']' }
        default          { return quoted($value.Str) }
    }
}

#| is some text JSON?
sub is-json (Str $text --> Bool) is export {
    return so NX1::JSON::Grammar.parse($text);
}

#| What some JSON says: a hash, an array, a Str, a number, a Bool, or a
#| value that is not defined for null. Text that is not JSON says
#| nothing, which is not defined either: ask is-json first.
sub value-of-json (Str $text) is export {
    my $read = NX1::JSON::Grammar.parse($text, actions => NX1::JSON::Values.new);
    return Any unless $read;
    return $read.made;
}

#| words in quotes, with what JSON will not take written its other way
sub quoted (Str $words --> Str) {
    return '"' ~ $words.subst(/ <["\\\x[0]..\x[1f]]> /, { escaped(~$/) }, :g) ~ '"';
}

sub escaped (Str $character --> Str) {
    return ESCAPES{$character} // sprintf('\\u%04x', $character.ord);
}
