# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Document;
use NX1::Terminal::Key;
use NX1::UI;
use NX1::UI::Layout;

#| What the tests share: a terminal that plays a script of keys, so the
#| whole interface runs with no real terminal; and the one way every test
#| runs the nx1 command, so the same tests can run the compiled file.
unit module NX1Test;

#| A stand-in for NX1::Terminal. It hands the UI the keys of a script, one
#| at a time, and keeps the last screen it was asked to show.
class ScriptedTerminal is export {
    has Int $.rows    = 24;
    has Int $.columns = 80;
    has @.keys;                     # the script still to play
    has @.rows-shown;               # the last screen, row by row
    has @.screens;                  # every screen shown, oldest first
    has @.drawings;                 # every screen as it was drawn, colours and all
    has Int $.cursor-row    = 0;
    has Int $.cursor-column = 0;
    has Bool $.is-open = False;
    has Int $.times-given-back = 0;     # how often the terminal was handed back
    has @.waited-with;                  # the words it waited for Enter with

    method open  { $!is-open = True }

    method close {
        $!is-open = False;
        $!times-given-back++;
    }

    method wait-for-enter (Str $words) { @!waited-with.push($words) }

    method redraw-everything { }

    method next-keys {
        die 'the script ran out of keys before nx1 finished' unless @!keys.elems;
        return (@!keys.shift,);
    }

    method show (@rows, Int $cursor-row, Int $cursor-column) {
        @!rows-shown    = @rows;
        $!cursor-row    = $cursor-row;
        $!cursor-column = $cursor-column;
        @!screens.push(self.screen);
        @!drawings.push(@rows.List);
    }

    #| the last screen as a person reads it: no colours, no trailing spaces
    method screen {
        return @!rows-shown.map({ .subst(/ \e '[' <[0..9;?]>* <[a..zA..Z]> /, '', :g).trim-trailing }).List;
    }

    #| the last screen as it was drawn, with its colours
    method drawing {
        return @!drawings[@!drawings.end].list;
    }

    #| a screen from earlier, as it was drawn
    method drawing-before (Int $how-many) {
        return @!drawings[@!drawings.end - $how-many].list;
    }

    #| a screen from earlier: 1 is the one before the last, 2 the one before that
    method screen-before (Int $how-many) {
        return @!screens[@!screens.end - $how-many].list;
    }

    #| the status line of the last screen: the row under the text
    method status-line (--> Str) {
        my $layout = NX1::UI::Layout.new(
            rows    => $!rows,
            columns => $!columns,
        );
        return self.screen[$layout.status-row];
    }
}

#| keys that do something, by name: press('ctrl-o', 'enter')
sub press (*@names) is export {
    return @names.map({ NX1::Terminal::Key.named($_) }).List;
}

#| characters typed: type('hello')
sub type (Str $text) is export {
    return (NX1::Terminal::Key.typed($text),);
}

#| Run the interface on a script of keys until it finishes, and hand back
#| the UI and its terminal to look at. The script must end by leaving.
sub edit-with (@keys, Str :$path = '', Int :$rows = 24, Int :$columns = 80, Bool :$uses-colour = True) is export {
    my $terminal = ScriptedTerminal.new(:@keys, :$rows, :$columns);
    my $ui       = NX1::UI.new(
        terminal    => $terminal,
        document    => NX1::Document.new(:$path),
        uses-colour => $uses-colour,
    );
    $ui.open-document;
    $ui.run;
    return ($ui, $terminal);
}

#| every file under a folder, however deep, leaving out hidden ones
sub files-under (IO::Path $folder) is export {
    my @entries = $folder.dir.grep({ not .basename.starts-with('.') });
    return @entries.map({ .d ?? |files-under($_) !! $_ }).List;
}

#| a folder of its own for a test's files
sub scratch-folder (--> IO::Path) is export {
    my $folder = $*TMPDIR.add('nx1-test-' ~ $*PID ~ '-' ~ (^1_000_000).pick);
    $folder.mkdir;
    return $folder;
}

#| remove a scratch folder and everything in it
sub remove-folder (IO::Path $folder) is export {
    for $folder.dir -> $entry {
        if $entry.d { remove-folder($entry) }
        else        { $entry.unlink }
    }
    $folder.rmdir;
}

#| Run the nx1 command. NX1_TEST_BIN names a compiled nx1 to run in place
#| of bin/nx1, so the suite can test the file that ships.
sub nx1 (*@args) is export {
    return nx1-fed('', |@args);
}

#| Run the nx1 command with some text on its standard input, which is
#| then closed: never the terminal the tests are run from.
sub nx1-fed (Str $input, *@args) is export {
    my $repo    = $?FILE.IO.parent.parent.parent;       # t/lib/NX1Test.rakumod -> the repo
    my @command = %*ENV<NX1_TEST_BIN>
        ?? (%*ENV<NX1_TEST_BIN>,)
        !! ($*EXECUTABLE.Str, '-I', $repo.add('lib').Str, $repo.add('bin/nx1').Str);

    # Closing standard input hands back the Proc: kept in a variable,
    # because a Proc that failed throws when it is thrown away.
    my $ran = run |@command, |@args, :in, :out, :err;
    $ran.in.print($input) if $input ne '';
    my $closed = $ran.in.close;
    my $out = $ran.out.slurp(:close);
    my $err = $ran.err.slurp(:close);
    return ($ran.exitcode, $out, $err);
}
