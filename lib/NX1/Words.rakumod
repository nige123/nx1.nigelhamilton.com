# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Words::English;

#| nx1's own sentences, asked for by a dotted key. The sentences themselves
#| are in a catalogue (NX1::Words::English); this is how the code asks for one.
unit module NX1::Words;

#| the sentence for a key, with its [-slots-] filled in:
#|     phrase('remark.not-found', needle => 'cat')
sub phrase (Str $key, *%slots) is export {
    my $sentence = NX1::Words::English::sentence-for($key);
    die "nx1 has no words for '$key'" unless $sentence.defined;

    # one pass, so what fills a slot is never read as a template again
    return $sentence.subst(/ '[-' (<[a..z-]>+?) '-]' /, { value-for(~$0, %slots) }, :g);
}

#| The sentence for a count of things, which reads one way for one and
#| another for several: the key's `.one` or its `.many`. The count fills
#| the [-count-] slot.
#|     phrase-counting('remark.wrote', 12)
sub phrase-counting (Str $key, Int $count, *%slots) is export {
    my $which = $count == 1 ?? '.one' !! '.many';
    return phrase($key ~ $which, |%slots, :$count);
}

#| is there a sentence for this key?
sub has-phrase (Str $key --> Bool) is export {
    return NX1::Words::English::sentence-for($key).defined;
}

#| the value for a slot; a slot nobody filled is left as it was written
sub value-for (Str $name, %slots) {
    return %slots{$name}.Str if %slots{$name}:exists;
    return '[-' ~ $name ~ '-]';
}
