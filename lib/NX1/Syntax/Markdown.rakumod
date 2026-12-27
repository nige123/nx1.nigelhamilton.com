# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Syntax::Reader;

#| One line of Markdown, read for what to highlight in it: headings,
#| quotes, the marks of a list and of a rule, code, emphasis and links.
#|
#| The one thing that runs on is a block of code between two fences
#| (three backticks, or three tildes). Its state is 'fence' and the mark
#| that closes it.
#|
#| This is a reading by eye, not a parse: a heading is a line that opens
#| with `#`, and emphasis is what lies between two of the same mark.
unit class NX1::Syntax::Markdown does NX1::Syntax::Reader;

# a block of code's state: this word, then the fence that closes it
my constant FENCE = 'fence ';

has Int $!at = 0;       # how far along the line the reading has got

submethod TWEAK {
    return self!read-in-code if $!state-before.starts-with(FENCE);
    return self!read-fence   if fence-of($!text) ne '';
    return self.highlight-the-line('heading') if $!text ~~ /^ '#' '#'* \s /;
    return self.highlight-the-line('comment') if $!text ~~ /^ \s* '>' /;
    return self.highlight-the-line('keyword') if $!text ~~ /^ \s* [ '---' '-'* | '***' '*'* | '___' '_'* ] \s* $/;

    self!read-list-mark;
    self!read-next-thing while $!at < $!text.chars;
}

#| most lines open no block of code: only a fence can
method state-left-by (Str $text, Str $state-before --> Str) {
    return '' if $state-before eq '' and fence-of($text) eq '';
    return self.new(:$text, :$state-before).state-after;
}

# ----------------------------------------------------------- whole lines

#| a fence opens a block of code
method !read-fence {
    self.highlight-the-line('code');
    $!state-after = FENCE ~ fence-of($!text);
}

#| a line of a block of code, up to and including the fence that closes it
method !read-in-code {
    self.highlight-the-line('code');

    my $closer = $!state-before.substr(FENCE.chars);
    $!state-after = fence-of($!text) eq $closer ?? '' !! $!state-before;
}

#| the mark of a list item: `-`, `*`, `+` or `1.`
method !read-list-mark {
    my $mark = $!text ~~ /^ \s* [ <[-*+]> | \d+ <[.)]> ] \s /;
    return unless $mark;

    self.highlight(self.indent, $mark.chars - 1, 'keyword');
    $!at = $mark.chars;
}

# ------------------------------------------------------ a thing at a time

#| read whatever starts here, by its first character
method !read-next-thing {
    my $rest = self.rest-from($!at);
    given $rest.substr(0, 1) {
        when '\\' { $!at += 2 }
        when '`'  { self!read-if($rest ~~ /^ '`' <-[`]>+ '`' /, 'code') }
        when '['  { self!read-if($rest ~~ /^ '[' <-[\]]>* ']' [ '(' <-[)]>* ')' | '[' <-[\]]>* ']' ] /, 'link') }
        when '<'  { self!read-if($rest ~~ /^ '<' \w+ '://' <-[>\s]>+ '>' /, 'link') }
        when 'h'  { self!read-if(self!address-in($rest), 'link') }
        when '*'  { self!read-if($rest ~~ /^ '**' <-[*]>+ '**' | ^ '*' <-[*\s]> <-[*]>* '*' /, 'emphasis') }
        when '_'  { self!read-if(self!underlined-in($rest), 'emphasis') }
        default   { $!at++ }
    }
}

#| a web address written bare, where a word starts
method !address-in (Str $rest) {
    return Nil if self!is-inside-a-word;
    return $rest ~~ /^ 'http' 's'? '://' <-[\s)>\]]>+ /;
}

#| `_this_` or `__this__`, where a word starts: a snake_case name is not emphasis
method !underlined-in (Str $rest) {
    return Nil if self!is-inside-a-word;
    return $rest ~~ /^ '__' <-[_]>+ '__' | ^ '_' <-[_\s]> <-[_]>* '_' /;
}

#| does the character before this one belong to a word?
method !is-inside-a-word (--> Bool) {
    return False if $!at == 0;
    return so $!text.substr($!at - 1, 1) ~~ / \w /;
}

#| highlight what was found here and carry on after it; with nothing
#| found, the character is passed over
method !read-if ($found, Str $kind) {
    return $!at++ unless $found;

    self.highlight($!at, $!at + $found.chars, $kind);
    $!at += $found.chars;
}

#| the fence a line is: its three backticks or tildes; '' for any other line
sub fence-of (Str $text --> Str) {
    my $fence = $text ~~ /^ \s* ( '```' | '~~~' ) /;
    return '' unless $fence;
    return $fence[0].Str;
}
