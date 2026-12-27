# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Syntax::Ends;
use NX1::Syntax::Reader;

#| One line of YAML, read for what to highlight in it: keys, comments,
#| quoted strings, the values that are not strings, and the marks that
#| are YAML's own (`---`, an anchor, an alias, a tag, `|` and `>`).
#|
#| The one thing that runs on is a block of text opened by `|` or `>`:
#| the lines indented further than the line that opened it are a string.
#| Its state is 'block' and how far that line was indented.
#|
#| This is a reading by eye, not a parse: text that is not quoted is
#| taken a piece at a time, between commas, brackets and `: `.
unit class NX1::Syntax::YAML does NX1::Syntax::Reader;

# a block of text's state: this word, then the indent of the line that opened it
my constant BLOCK = 'block ';

has Int $!at = 0;       # how far along the line the reading has got

submethod TWEAK {
    return self!read-in-block if self!is-in-a-block;

    self!read-document-mark;
    self!read-key;
    self!read-next-thing while $!at < $!text.chars;
}

#| most lines open no block of text: only one with `|` or `>` in it can
method state-left-by (Str $text, Str $state-before --> Str) {
    return '' if $state-before eq '' and not $text.contains('|') and not $text.contains('>');
    return self.new(:$text, :$state-before).state-after;
}

# ----------------------------------------------------------- whole lines

#| Is this line part of a block of text? A blank line is, and so is one
#| indented further than the line that opened the block.
method !is-in-a-block (--> Bool) {
    return False unless $!state-before.starts-with(BLOCK);
    return True if $!text.trim eq '';
    return self.indent > $!state-before.substr(BLOCK.chars).Int;
}

method !read-in-block {
    self.highlight-the-line('string');
    $!state-after = $!state-before;
}

#| `---` starts a document and `...` ends one
method !read-document-mark {
    return unless $!text ~~ /^ [ '---' | '...' ] [ \s | $ ] /;
    self!read-to(3, 'keyword');
}

#| the key of a mapping, with any `- ` of a list before it
method !read-key {
    my $found = self.rest-from($!at) ~~ /^ \s* [ '-' \s+ ]* ( <[\w./]> <-[:#]>*? | '"' <-["]>* '"' | "'" <-[']>* "'" ) \s* ':' [ \s | $ ] /;
    return unless $found;

    self.highlight($!at + $found[0].from, $!at + $found[0].to, 'key');
    $!at += $found.chars;
}

# ------------------------------------------------------ a thing at a time

#| read whatever starts here, by its first character
method !read-next-thing {
    my $character = $!text.substr($!at, 1);
    given $character {
        when ' ' | "\t" | ',' | '[' | ']' | '{' | '}' | ':' { $!at++ }
        when '#' { self!read-comment }
        when '"' { self!read-to(end-after-closer($!text, $!at + 1, '"'), 'string') }
        when "'" { self!read-to(end-after-closer($!text, $!at + 1, "'"), 'string') }
        when '&' | '*' | '!' { self!read-to(self!end-of-word, 'keyword') }
        when '|' | '>' { self!read-block-mark }
        default  { self!read-plain-text }
    }
}

#| a `#` starts a comment at the line's start or after a space
method !read-comment {
    return self!read-plain-text unless self!follows-a-space;
    self!read-to($!text.chars, 'comment');
}

#| is this the line's start, or is there a space or a tab just before here?
method !follows-a-space (--> Bool) {
    return True if $!at == 0;
    return so $!text.substr($!at - 1, 1) eq ' ' | "\t";
}

#| `|` or `>` alone at the end of a line opens a block of text
method !read-block-mark {
    return self!read-plain-text unless self.rest-from($!at) ~~ /^ <[|>]> <[+\-0..9]>* \s* [ '#' .* ]? $/;

    self!read-to($!at + 1, 'keyword');
    $!state-after = BLOCK ~ self.indent;
}

#| text that is not quoted, up to a comma, a closing bracket, `: ` or a
#| comment: highlighted when it is a value that is not a string
method !read-plain-text {
    my $piece = self.rest-from($!at) ~~ /^ .+? <?before ',' | ']' | '}' | ': ' | \s+ '#' | \s* $ > /;
    my $end   = $!at + ($piece ?? $piece.chars !! 1);
    my $kind  = is-a-value($!text.substr($!at, $end - $!at)) ?? 'value' !! '';

    self.highlight($!at, $end, $kind) if $kind ne '';
    $!at = $end;
}

#| where the word that starts here ends: at a space, or the line's end
method !end-of-word (--> Int) {
    my $word = self.rest-from($!at) ~~ /^ \S+ /;
    return $!at + $word.chars;
}

#| highlight from here to an end, and carry on from there
method !read-to (Int $end, Str $kind) {
    self.highlight($!at, $end, $kind);
    $!at = $end;
}

#| is this text a number, or one of the words YAML reads as a value?
sub is-a-value (Str $text --> Bool) {
    return True if $text ~~ /^ <[+-]>? \d+ [ '.' \d+ ]? [ <[eE]> <[+-]>? \d+ ]? $/;
    return so $text.lc eq 'true' | 'false' | 'null' | 'yes' | 'no' | 'on' | 'off' | '~';
}
