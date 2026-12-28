# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;
use NX1::Words;

#| The text files under a folder, for a move that looks through all of
#| them. Names that start with a dot are left out, with everything under
#| them, and so are links, and files that hold a zero byte near their
#| start: those are not text.
unit module NX1::Document::Folder;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::FOLDER-HOLDS-AT-MOST as a call when an operator follows it.
my constant FOLDER-HOLDS-AT-MOST = NX1::Settings::FOLDER-HOLDS-AT-MOST;
my constant TEXT-TOLD-WITHIN     = NX1::Settings::TEXT-TOLD-WITHIN;
my constant HIDDEN               = '.';

#| every text file under a folder, in order of name; dies, in words a
#| person can read, when there are more than nx1 will look through
sub text-files-under (IO::Path $folder) is export {
    my @files;
    gather-into(@files, $folder);
    return @files.List;
}

sub gather-into (@files, IO::Path $folder) {
    my @inside = (try $folder.dir.sort({ .basename })) // ();
    for @inside.grep({ is-looked-at($_) }) -> $entry {
        gather-into(@files, $entry) if $entry.d;
        next unless is-a-text-file($entry);

        @files.push($entry);
        die phrase('folder.holds-too-many', count => FOLDER-HOLDS-AT-MOST) if @files.elems > FOLDER-HOLDS-AT-MOST;
    }
}

sub is-looked-at (IO::Path $entry --> Bool) {
    return False if $entry.basename.starts-with(HIDDEN);
    return not $entry.l;
}

sub is-a-text-file (IO::Path $entry --> Bool) {
    return False unless $entry.f;
    return holds-text($entry);
}

#| a file is taken to be text when no zero byte is near its start
sub holds-text (IO::Path $file --> Bool) {
    my $handle = try $file.open(:bin);
    return False without $handle;

    my $start = $handle.read(TEXT-TOLD-WITHIN);
    $handle.close;
    return $start.list.grep({ $_ == 0 }).elems == 0;
}
