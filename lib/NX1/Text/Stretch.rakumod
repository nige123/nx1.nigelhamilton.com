# Copyright Nige Ltd. Author: Nigel Hamilton.

#| A stretch: some whole lines of a text, from a first to a last. It is
#| what a move by name works on. Its text is those lines, each ended by a
#| line break; new text is put back in their place the same way.
unit class NX1::Text::Stretch;

has Int $.first;        # counted from 0, as the lines of a text are
has Int $.last;         # one less than the first for a stretch of no lines

#| the stretch a person names: 12 for one line, 10-40 for a run of them,
#| counted from 1; no stretch for words that name none
method named-by (Str $words) {
    return self.from-to(+$0, +($1 // $0)) if $words ~~ /^ (\d+) [ '-' (\d+) ]? $/;
    return NX1::Text::Stretch;
}

#| from one line to another, both counted from 1
method from-to (Int $first, Int $last) {
    return self.new(
        first => $first - 1,
        last  => $last - 1,
    );
}

#| Every line of a text. The empty line after the last line break is
#| where typing goes on: it is no line of the text, and is left out.
method all-of (@lines) {
    my $last = @lines.end;
    $last-- if @lines.elems and @lines[$last] eq '';
    return self.new(first => 0, :$last);
}

#| does it name lines that the text has, in order?
method is-in (@lines --> Bool) {
    return False if $!first < 0;
    return False if $!last < $!first;
    return $!last <= NX1::Text::Stretch.all-of(@lines).last;
}

#| how many lines it is
method line-count (--> Int) {
    return $!last - $!first + 1;
}

#| its text in some lines: each line, ended by a line break
method text-in (@lines --> Str) {
    return ($!first .. $!last).map({ @lines[$_] ~ "\n" }).join;
}

#| the lines of a text with new text where the stretch was, as a copy
method put-into (@lines, Str $text) {
    my @now = @lines;
    @now.splice($!first, self.line-count, lines-of($text));
    @now.push('') unless @now.elems;
    return @now;
}

#| as a person says it: line 12, or lines 10 to 40
method Str {
    return 'line ' ~ ($!first + 1) if $!first == $!last;
    return 'lines ' ~ ($!first + 1) ~ ' to ' ~ ($!last + 1);
}

#| the lines in a text: what lies between its line breaks, with nothing
#| counted after the last of them
sub lines-of (Str $text) is export {
    return () if $text eq '';

    my @lines = $text.split("\n");
    @lines.pop if @lines[@lines.end] eq '';
    return @lines;
}
