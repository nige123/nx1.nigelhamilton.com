# Copyright Nige Ltd. Author: Nigel Hamilton.

#| One press at the keyboard, by name: 'up', 'enter', 'ctrl-x', 'alt-u'.
#| Characters typed (or pasted) arrive together as the one key named
#| 'text', carrying what was typed.
unit class NX1::Terminal::Key;

has Str $.name;
has Str $.text = '';

#| a key that does something
method named (Str $name) {
    return self.new(:$name);
}

#| characters to go into the text
method typed (Str $text) {
    return self.new(name => 'text', :$text);
}

method is-text (--> Bool) {
    return $!name eq 'text';
}

method Str {
    return $!name ~ '(' ~ $!text ~ ')' if self.is-text;
    return $!name;
}
