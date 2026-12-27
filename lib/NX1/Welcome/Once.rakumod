# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;
use NX1::Welcome::Player;

#| The welcome, once on a machine. nx1 remembers that it has played in a
#| small file under the person's state directory; after that it plays
#| only when asked for.
unit module NX1::Welcome::Once;

#| The first time nx1 runs on a machine, play the welcome before the text.
#| A window too small to show it as meant gets it another time. True
#| unless nx1 was told to stop while it played.
sub welcome-the-first-time ($terminal, Bool :$uses-colour = True --> Bool) is export {
    return True if has-been-welcomed();

    $terminal.open;                                 # an open terminal knows how big it is
    return True unless welcome-fits($terminal);

    remember-the-welcome();
    my $ended-well = play-the-welcome($terminal, :$uses-colour);
    $terminal.redraw-everything;                    # a clean screen for the text
    return $ended-well;
}

#| has this machine seen the welcome?
sub has-been-welcomed (--> Bool) is export {
    return welcomed-file().e;
}

#| Remember that the welcome has played. If the file cannot be written,
#| the welcome plays again next time, which does no harm.
sub remember-the-welcome is export {
    my $file = welcomed-file();
    try $file.parent.mkdir;
    try $file.spurt(DateTime.now.utc.Str ~ "\n");
}

#| where it is remembered: $XDG_STATE_HOME, or ~/.local/state without one
sub welcomed-file (--> IO::Path) {
    return state-folder().add(NX1::Settings::STATE-FOLDER).add(NX1::Settings::WELCOMED-FILE);
}

sub state-folder (--> IO::Path) {
    my $named = %*ENV<XDG_STATE_HOME> // '';
    return $named.IO if $named ne '';
    return $*HOME.add('.local').add('state');
}
