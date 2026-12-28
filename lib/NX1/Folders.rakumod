# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;

#| Where nx1 keeps files of its own on a machine: what it remembers, in
#| the person's state directory, and what they set up, in their config
#| directory. Each is where XDG says, or where it is by custom without.
unit module NX1::Folders;

#| nx1's folder of things remembered: $XDG_STATE_HOME/nx1, or ~/.local/state/nx1
sub state-folder (--> IO::Path) is export {
    return folder-named-by('XDG_STATE_HOME', '.local', 'state').add(NX1::Settings::STATE-FOLDER);
}

#| nx1's folder of things set up: $XDG_CONFIG_HOME/nx1, or ~/.config/nx1
sub config-folder (--> IO::Path) is export {
    return folder-named-by('XDG_CONFIG_HOME', '.config').add(NX1::Settings::CONFIG-FOLDER);
}

#| a path as a person writes it: their home is `~`
sub with-home-as-tilde (Str $path --> Str) is export {
    my $home = $*HOME.Str;
    return $path unless $path.starts-with($home ~ '/');
    return '~' ~ $path.substr($home.chars);
}

#| the folder a variable names, or the one under home when it names none
sub folder-named-by (Str $variable, *@under-home --> IO::Path) {
    my $named = %*ENV{$variable} // '';
    return $named.IO if $named ne '';

    my $folder = $*HOME;
    $folder = $folder.add($_) for @under-home;
    return $folder;
}
