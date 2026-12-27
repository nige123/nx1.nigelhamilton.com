# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Programs;
use NX1::Settings;

#| nx1's own file: whether nx1 is running as one, and where it is. Only a
#| file of its own, as Raku++ builds, can be replaced by a newer one.
unit module NX1::Update::OwnFile;

my constant LINUX-OWN-FILE = NX1::Settings::LINUX-OWN-FILE;

#| Is nx1 running as a file of its own? Then the program and what runs it
#| are one and the same. From its source a raku runs it, and they differ.
sub runs-as-its-own-file (--> Bool) is export {
    return $*EXECUTABLE.IO.resolve.Str eq $*PROGRAM.IO.resolve.Str;
}

#| Where that file is, behind any link to it; none when it cannot be
#| found. Linux says outright. Elsewhere it is as nx1 was called: by its
#| folder, or by its name alone, which the path then finds.
sub own-file is export {
    my $linux-says = LINUX-OWN-FILE.IO;
    return $linux-says.resolve if $linux-says.e;

    my $called = $*EXECUTABLE.Str;
    return $called.IO.resolve if $called.contains('/');

    my $found = program-on-the-path($called);
    return IO::Path without $found;
    return $found.resolve;
}
