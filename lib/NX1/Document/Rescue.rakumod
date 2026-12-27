# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Document;
use NX1::Editor;
use NX1::Settings;
use NX1::Words;

#| Rescue: when nx1 has to stop with nobody to ask (the terminal closed,
#| it was told to stop, or it failed), unsaved text is kept in a file of
#| its own beside the original.
unit module NX1::Document::Rescue;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::RESCUE-NAME as a call when an operator follows it.
my constant RESCUE-NAME   = NX1::Settings::RESCUE-NAME;
my constant RESCUE-SUFFIX = NX1::Settings::RESCUE-SUFFIX;

#| Write unsaved text to a rescue file, never over a file that is already
#| there, and say on standard error where it went.
sub rescue-unsaved-text (NX1::Document $document, NX1::Editor $editor) is export {
    return unless $editor.has-unsaved-changes;

    my $path  = free-rescue-path($document.path);
    my $saved = try $path.IO.spurt($document.bytes-of($editor.buffer.lines));
    return note phrase('rescue.failed', :$path) without $saved;
    note phrase('rescue.kept', :$path);
}

#| the first rescue name that no file has: file.save, file.save.1, ...
sub free-rescue-path (Str $path --> Str) {
    my $base = ($path eq '' ?? RESCUE-NAME !! $path) ~ RESCUE-SUFFIX;
    return $base unless $base.IO.e;

    my $number = 1;
    $number++ while ($base ~ '.' ~ $number).IO.e;
    return $base ~ '.' ~ $number;
}
