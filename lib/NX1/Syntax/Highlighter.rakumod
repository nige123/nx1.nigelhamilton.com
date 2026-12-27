# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;
use NX1::Syntax::JSON;
use NX1::Syntax::Markdown;
use NX1::Syntax::Perl;
use NX1::Syntax::Raku;
use NX1::Syntax::YAML;
use NX1::Text::Buffer;

#| The highlighter: for a text in a syntax it knows, what to highlight in
#| any line. Each syntax has a reader of its own for one line. A line can
#| only be read once the state it starts in is known (inside pod, inside
#| a heredoc, inside a block of code), so it keeps the state before each line
#| as far down as it has been asked about. When a line changes, the states
#| from there on are forgotten and worked out again when next wanted.
unit class NX1::Syntax::Highlighter;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::READINGS-KEPT as a call when an operator follows it.
my constant READINGS-KEPT = NX1::Settings::READINGS-KEPT;

# keeps a state and a line's text apart in the name a reading is kept under
my constant SEPARATOR = "\x00";

has Str $.syntax = '';      # the syntax being read: 'raku', 'json' and the rest, or '' for none

has @!state-before;         # the state each line starts in, as far down as is known
has %!readings;             # the lines read so far, by the state they started in and their text

#| read the text as this syntax from now on; '' is no syntax at all
method read-as (Str $syntax) {
    return if $syntax eq $!syntax;

    $!syntax       = $syntax;
    @!state-before = ();
    %!readings     = ();
}

#| what to highlight in one line of a text; nothing where there is no syntax
method highlights-of (NX1::Text::Buffer $buffer, Int $line) {
    return () if $!syntax eq '';

    self!know-the-state-before($buffer, $line);
    return self!reading-of($buffer.line($line), @!state-before[$line]).highlights;
}

#| work out the state each line starts in, down to this one
method !know-the-state-before (NX1::Text::Buffer $buffer, Int $line) {
    my $changed = $buffer.take-first-change;
    self!forget-from($changed) with $changed;
    @!state-before.push('') unless @!state-before.elems;        # the first line starts in code

    while @!state-before.elems <= $line {
        my $above = @!state-before.elems - 1;
        @!state-before.push(self!reader.state-left-by($buffer.line($above), @!state-before[$above]));
    }
}

#| a line has changed: the states of the lines after it may have too
method !forget-from (Int $line) {
    @!state-before.splice($line + 1) if @!state-before.elems > $line + 1;
}

#| A line read in the state it starts in. Readings are kept, since the same
#| lines are drawn again at every key; when there are too many, all go.
method !reading-of (Str $text, Str $state) {
    my $name = $state ~ SEPARATOR ~ $text;
    %!readings = () if %!readings.elems > READINGS-KEPT;
    %!readings{$name} = self!reader.new(:$text, state-before => $state) unless %!readings{$name}:exists;
    return %!readings{$name};
}

#| the class that reads a line of the syntax in hand
method !reader {
    given $!syntax {
        when 'json'     { return NX1::Syntax::JSON }
        when 'markdown' { return NX1::Syntax::Markdown }
        when 'perl'     { return NX1::Syntax::Perl }
        when 'yaml'     { return NX1::Syntax::YAML }
        default         { return NX1::Syntax::Raku }
    }
}
