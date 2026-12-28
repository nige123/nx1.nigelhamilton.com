# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Buffer;
use NX1::Text::Columns;
use NX1::Settings;
use NX1::Text::Stretch;
use NX1::Words;

#| The sections of a text, told by how its lines are indented: a line
#| opens a section when the lines under it are indented further, and the
#| section runs on until a line indented no further than the one that
#| opened it. Blank lines inside a section belong to it. This is how code
#| is laid out in every language nx1 highlights, so it needs no parser.
unit module NX1::Text::Sections;

#| the last line of the section a line opens; the line itself when it
#| opens none
sub last-line-of-section (NX1::Text::Buffer $buffer, Int $line --> Int) is export {
    return $line if is-blank($buffer.line($line));

    my $indent = indent-of($buffer.line($line));
    my $last   = $line;
    for $line + 1 ..^ $buffer.line-count -> $below {
        my $text = $buffer.line($below);
        next if is-blank($text);                    # a blank line belongs only if more of the section follows
        last if indent-of($text) <= $indent;
        $last = $below;
    }
    return $last;
}

#| does a line open a section?
sub opens-a-section (NX1::Text::Buffer $buffer, Int $line --> Bool) is export {
    return last-line-of-section($buffer, $line) > $line;
}

#| the line that opens the section a line is in: the nearest line above
#| that is indented less; no line when it is in none
sub line-that-opens-section-around (NX1::Text::Buffer $buffer, Int $line) is export {
    return Int if is-blank($buffer.line($line));

    my $indent = indent-of($buffer.line($line));
    for (0 ..^ $line).reverse -> $above {
        my $text = $buffer.line($above);
        next if is-blank($text);
        return $above if indent-of($text) < $indent;
    }
    return Int;
}

#| the lines that open the outermost sections of the text, from the top:
#| those that are in no other section
sub outermost-sections (NX1::Text::Buffer $buffer) is export {
    my @openers;
    my $line = 0;
    while $line < $buffer.line-count {
        my $last = last-line-of-section($buffer, $line);
        @openers.push($line) if $last > $line;
        $line = $last + 1;
    }
    return @openers.List;
}

#| The lines of the section some words name: the one line that holds
#| the words and opens a section, down to the section's last line, and
#| the line that closes it when one does. Dies, in words a person can
#| read, when no line holds the words, none of them opens a section, or
#| several do.
sub stretch-of-section-named (@lines, Str $words) is export {
    my $buffer  = NX1::Text::Buffer.new(lines => @lines);
    my @holding = @lines.keys.grep({ @lines[$_].contains($words) });
    die phrase('section.not-found', :$words) unless @holding.elems;

    my @openers = @holding.grep({ opens-a-section($buffer, $_) });
    die phrase('section.opens-none', :$words) unless @openers.elems;
    die phrase('section.found-several', :$words, lines => @openers.map({ $_ + 1 }).join(', ')) if @openers.elems > 1;

    my $first = @openers[0];
    return NX1::Text::Stretch.new(
        :$first,
        last => with-its-closer($buffer, $first, last-line-of-section($buffer, $first)),
    );
}

#| a section's last line, or the line under it when that one closes it:
#| a bracket on its own, indented as the line that opened the section
sub with-its-closer (NX1::Text::Buffer $buffer, Int $opener, Int $last --> Int) {
    my $under = $last + 1;
    return $last if $under >= $buffer.line-count;

    my $text = $buffer.line($under);
    return $last if indent-of($text) != indent-of($buffer.line($opener));
    return $under if NX1::Settings::SECTION-CLOSERS.grep({ $text.trim.starts-with($_) }).elems;
    return $last;
}

#| how far a line is indented, in screen columns, so a tab counts as it shows
sub indent-of (Str $text --> Int) {
    my $leading = $text.chars - $text.trim-leading.chars;
    return screen-width($text.substr(0, $leading));
}

sub is-blank (Str $text --> Bool) {
    return $text.trim eq '';
}
