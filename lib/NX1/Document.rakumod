# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;
use NX1::Words;

#| The file being edited: where it lives, how its lines end and how it is
#| written down in bytes. Reading a file learns those things; writing keeps
#| to them, so a file comes back out the way it went in.
unit class NX1::Document;

my constant UNIX-ENDING = "\n";
my constant DOS-ENDING  = "\r\n";

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::BESIDE-PREFIX as a call when an operator follows it.
my constant BESIDE-PREFIX = NX1::Settings::BESIDE-PREFIX;
my constant BESIDE-SUFFIX = NX1::Settings::BESIDE-SUFFIX;

#| where the file lives; '' for a new buffer that has no name yet
has Str $.path is rw = '';

#| what ends each line: "\n", or "\r\n" in a file from Windows
has Str $.line-ending = UNIX-ENDING;

#| how the characters are written down: 'utf8', or 'latin1' for a file
#| that is not UTF-8, where each byte is kept as a character of its own
has Str $.encoding = 'utf8';

#| True when the file's accents were written as letter-then-accent: Raku
#| reads those as one character, and writes them back as one
has Bool $.was-recomposed = False;

# What the file on disk looked like when nx1 last read or wrote it: when it
# was changed, and how big it was. '' for a file that was not there.
has Str $!as-last-seen = '';

#| become another file: nothing is remembered of the last one
method turn-to (Str $path) {
    $!path           = $path;
    $!line-ending    = UNIX-ENDING;
    $!encoding       = 'utf8';
    $!was-recomposed = False;
    $!as-last-seen   = '';
}

#| Has something else changed the file since nx1 last read or wrote it?
#| A file that has appeared, or gone, has changed too.
method has-changed-on-disk (--> Bool) {
    return self!as-it-is-now ne $!as-last-seen;
}

#| What the file on disk looks like now: when it was written, how big it
#| is, and which file on the disk it is. nx1 writes a file as a new one
#| that takes its name, so the last tells two of its writes apart even
#| when they fall in the same instant and leave the same size.
method !as-it-is-now (--> Str) {
    return '' unless self.is-on-disk;

    my $file = $!path.IO;
    return ($file.modified.Num, $file.s, (try $file.inode) // 0).join(' ');
}

#| The file's stamp: a word that is the same for as long as the file on
#| disk is left alone, and another once anything has written to it. A
#| program that read the file can hand it back to say "only if it is
#| still as I read it". '' for a file that is not there.
method stamp (--> Str) {
    return self!as-it-is-now.subst(' ', '-', :g);
}

#| the complaint about a file that would not be read
method !cannot-be-read-because ($failure --> Str) {
    return phrase(
        'file.cannot-read',
        path   => $!path,
        reason => reason-in($failure),
    );
}

#| is the file one that is not UTF-8, kept a character to each byte?
method is-kept-as-latin1 (--> Bool) {
    return $!encoding eq 'latin1';
}

#| is there a file at the path?
method is-on-disk (--> Bool) {
    return False if $!path eq '';
    return $!path.IO.e;
}

#| the lines of the file; dies, in words a person can read, when the file
#| cannot be read
method read {
    my $file = $!path.IO;
    die phrase('file.is-a-directory', path => $!path) if $file.d;

    my $bytes = try $file.slurp(:bin);
    die self!cannot-be-read-because($!) without $bytes;

    $!as-last-seen = self!as-it-is-now;
    return self.lines-in($bytes);
}

#| Write lines to a path and, once they are safely there, take that path as
#| the file's own. Gives back how many lines were written.
method write-to (Str $path, @lines --> Int) {
    my $bytes   = self.bytes-of(@lines);
    my $written = (try written-whole($path, $bytes)) // (try $path.IO.spurt($bytes));
    die phrase('file.cannot-write', :$path, reason => reason-in($!)) without $written;

    $!path         = $path;
    $!as-last-seen = self!as-it-is-now;
    return self.count-of(@lines);
}

#| the lines held in a file's bytes, learning its encoding and line ending
method lines-in (Blob $bytes) {
    my $text      = self!text-in($bytes);
    my @dos-lines = $text.split(DOS-ENDING);

    $!line-ending = ends-lines-the-dos-way(@dos-lines) ?? DOS-ENDING !! UNIX-ENDING;
    return @dos-lines if $!line-ending eq DOS-ENDING;
    return $text.split(UNIX-ENDING).Array;
}

#| The bytes that lines are written as. A file ends with a line break, as
#| text files do, so one is added after a last line that has words on it.
method bytes-of (@lines --> Blob) {
    my $text = @lines.join($!line-ending);
    $text ~= $!line-ending if @lines[@lines.end] ne '';

    my $bytes = try $text.encode($!encoding);
    die phrase('file.not-in-encoding') without $bytes;
    return $bytes;
}

#| how many lines a person would say these are: the empty line after the
#| last line break is where typing goes on, and is not counted
method count-of (@lines --> Int) {
    return @lines.elems - 1 if @lines[@lines.end] eq '';
    return @lines.elems;
}

#| The text in some bytes. UTF-8 is tried first. Bytes that are not UTF-8
#| are read as Latin-1, a character for each byte, so they go back to disk
#| exactly as they came.
method !text-in (Blob $bytes --> Str) {
    $!encoding       = 'utf8';
    $!was-recomposed = False;

    my $text = try $bytes.decode('utf8');
    return self!latin1-text-in($bytes) without $text;

    $!was-recomposed = not are-same-bytes($text.encode('utf8'), $bytes);
    return $text;
}

method !latin1-text-in (Blob $bytes --> Str) {
    $!encoding = 'latin1';
    return $bytes.decode('latin1');
}

#| Does every line break in the text have a carriage return before it?
#| Split on "\r\n", a text of that kind leaves no bare "\n" in any piece.
#| Write a file that is there already whole: the bytes go to a file
#| beside it, which then takes its name, so the file is never left half
#| written. True once done. It says nothing for a file that has to be
#| written in place: a new one, a link, or one in a folder that will
#| take no new file.
sub written-whole (Str $path, Blob $bytes) {
    my $file = $path.IO;
    return Any unless $file.f;
    return Any if $file.l;

    my $beside  = $file.sibling(BESIDE-PREFIX ~ $file.basename ~ BESIDE-SUFFIX ~ $*PID);
    my $swapped = try swapped-in($beside, $file, $bytes);
    try $beside.unlink without $swapped;
    return $swapped;
}

#| the file beside is written, given the file's own permissions, and
#| takes its name
sub swapped-in (IO::Path $beside, IO::Path $file, Blob $bytes --> Bool) {
    $beside.spurt($bytes);
    $beside.chmod($file.mode.Int);
    $beside.rename($file);
    return True;
}

sub ends-lines-the-dos-way (@pieces --> Bool) {
    return False if @pieces.elems < 2;
    return @pieces.grep(*.contains(UNIX-ENDING)).elems == 0;
}

#| are two lots of bytes the same, byte for byte?
sub are-same-bytes (Blob $one, Blob $other --> Bool) {
    return False unless $one.bytes == $other.bytes;
    return $one.decode('latin1') eq $other.decode('latin1');
}

#| why the system said no: the last part of its message, such as
#| "Permission denied"
sub reason-in ($failure --> Str) {
    return '' without $failure;
    return $failure.message.split(': ').tail;
}

#| the path a person means when they type one: `~` is their home
sub path-meant-by (Str $typed --> Str) is export {
    my $path = $typed.trim;
    return $*HOME.Str if $path eq '~';
    return $*HOME.add($path.substr(2)).Str if $path.starts-with('~/');
    return $path;
}
