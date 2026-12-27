# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;

#| The file list: the names in a folder, as they are shown to choose
#| from. The way up comes first, then the folders, then the files, each
#| in order. A folder's name ends in a slash, which is how it is told
#| from a file.
unit module NX1::FileList;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::WAY-UP as a call when an operator follows it.
my constant WAY-UP      = NX1::Settings::WAY-UP;
my constant FOLDER-MARK = NX1::Settings::FOLDER-MARK;

#| the names in a folder; only the way up for a folder that cannot be read
sub names-in (Str $folder) is export {
    my @found   = (try dir($folder)) // ();
    my @folders = @found.grep({ .d }).map({ .basename ~ FOLDER-MARK });
    my @files   = @found.grep({ not .d }).map({ .basename });
    return (WAY-UP, |in-order(@folders), |in-order(@files)).List;
}

#| is this the name of a folder, or the way up?
sub is-folder-name (Str $name --> Bool) is export {
    return $name.ends-with(FOLDER-MARK);
}

#| the path a name in a folder leads to: the folder above for the way up
sub path-under (Str $folder, Str $name --> Str) is export {
    return $folder.IO.parent.Str if $name eq WAY-UP;
    return $folder.IO.add($name.subst(/ '/' $/, '')).Str;
}

#| the folder a file is in, in full; the folder nx1 was started in for a
#| text that has no file yet
sub folder-of (Str $path --> Str) is export {
    return '.'.IO.absolute if $path eq '';
    return $path.IO.absolute.IO.parent.Str;
}

#| a path as it is best said: from the folder nx1 was started in when it
#| is under it, and in full otherwise
sub path-as-said (Str $path --> Str) is export {
    my $relative = $path.IO.relative;
    return $path if $relative.starts-with('..');
    return $relative;
}

#| where in the names the first one that starts with some letters is,
#| whatever their case; nowhere when none does
sub place-of-name-starting (@names, Str $letters) is export {
    return @names.first({ .lc.starts-with($letters.lc) }, :k);
}

#| names in the order of the alphabet, capitals among the small letters
sub in-order (@names) {
    return @names.sort({ .lc }).List;
}
