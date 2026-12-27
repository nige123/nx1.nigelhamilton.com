# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;

#| Which syntax a file is written in, so that it can be highlighted.
unit module NX1::Syntax;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::SYNTAX-ENDINGS as a call when an operator follows it.
my constant ENDINGS = NX1::Settings::SYNTAX-ENDINGS;

#| The syntax of a file, going by its name and then by how it opens; ''
#| when nx1 has no highlighting for it.
sub syntax-of (Str $path, @opening-lines --> Str) is export {
    my $by-name = syntax-named-by(ending-of($path));
    return $by-name if $by-name ne '';
    return 'raku' if opens-as-raku(@opening-lines);
    return 'perl' if opens-as-perl($path, @opening-lines);
    return '';
}

#| what a file's name ends in, after its last dot, in lower case
sub ending-of (Str $path --> Str) {
    return $path.split('.').tail.lc;
}

#| the syntax that files with this ending are written in; '' for an
#| ending that says nothing
sub syntax-named-by (Str $ending --> Str) {
    my $named = ENDINGS.first({ so .value.grep({ $_ eq $ending }) });
    return '' without $named;
    return $named.key;
}

#| Does the file open as Raku? A script says so on its first line, and a
#| file with another ending (a test called `.t`) by `use v6`.
sub opens-as-raku (@opening-lines --> Bool) {
    return False unless @opening-lines.elems;
    return True if is-script-line-for(@opening-lines[0], 'raku');
    return True if is-script-line-for(@opening-lines[0], 'perl6');
    return so @opening-lines.grep({ .starts-with('use v6') });
}

#| Is the file Perl? A script says so on its first line, and a test
#| called `.t` that did not open as Raku is Perl's.
sub opens-as-perl (Str $path, @opening-lines --> Bool) {
    return True if ending-of($path) eq 't';
    return False unless @opening-lines.elems;
    return is-script-line-for(@opening-lines[0], 'perl');
}

#| is this a script's first line that names a language: `#!/usr/bin/env raku`?
sub is-script-line-for (Str $line, Str $language --> Bool) {
    return False unless $line.starts-with('#!');
    return $line.contains($language);
}
