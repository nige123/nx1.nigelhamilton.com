# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Document;
use NX1::Editor;
use NX1::UI::Moves::Files;
use NX1::UI::Screen;
use NX1::Track::Step;
use NX1::Words;

#| Walks the steps of a track: the places a program of the person's
#| listed, in the order it listed them, round and round. A step in
#| another file goes to that file, once unsaved text has been asked
#| about. The status line says which step this is, what the program
#| said of it, and where the next one is.
unit class NX1::UI::Moves::Steps;

my constant Step = NX1::Track::Step;

my constant SAID-AT-MOST = 40;      # how much of what a program said of a step the status line quotes

has NX1::Document         $.document;   # the file being edited
has NX1::Editor           $.editor;     # the text, and the cursor in it
has NX1::UI::Screen       $.screen;     # where remarks are made
has NX1::UI::Moves::Files $.files;      # goes to the file a step is in

has Str $!name = '';        # the track the steps are of
has @!steps;                # its steps, in the order it listed them
has Int $!at   = -1;        # which one the person is at; -1 before the first step

#| are there steps to walk?
method has-some (--> Bool) { @!steps.elems > 0 }
method name (--> Str)      { $!name }
method count (--> Int)     { @!steps.elems }

#| take up a track's steps, to be walked from the first
method take-up (Str $name, @steps) {
    $!name  = $name;
    @!steps = @steps;
    $!at    = -1;
}

#| step on to the next step, or back to the one before
method step (Int $by) {
    my $number = (self!starting-point($by) + $by) % @!steps.elems;
    my $step   = @!steps[$number];
    return unless self!reaches($step);

    $!at = $number;
    $!editor.go-to($step.place);
    $!screen.remark(phrase(self!words-at,
        name   => $!name,
        number => $number + 1,
        count  => @!steps.elems,
        said   => self!said-of($step),
        where  => @!steps[($number + 1) % @!steps.elems].where,
    ));
}

#| where a step starts from: before the first step, back is round to
#| the last step
method !starting-point (Int $by --> Int) {
    return 0 if $!at < 0 and $by < 0;
    return $!at;
}

#| Is the step's file the one in hand, or has it been gone to? Unsaved
#| text is asked about before it is left, and a file that cannot be
#| read is not gone to: the remark says why.
method !reaches (Step $step --> Bool) {
    return True if whole-path-of($step.path) eq whole-path-of($!document.path);
    return self!stayed unless $!files.may-leave-the-text;
    return $!files.go-to($step.path);
}

method !stayed (--> Bool) {
    $!screen.remark(phrase('remark.cancelled'));
    return False;
}

method !words-at (--> Str) {
    return 'remark.only-step' if @!steps.elems == 1;
    return 'remark.at-step';
}

#| What the program said of a step, when it is more than the line
#| itself: an error's words, not a copy of the text under the cursor.
method !said-of (Step $step --> Str) {
    my $said = $step.text;
    return '' if $said eq '';
    return '' if $said eq $!editor.buffer.line($!editor.cursor.line).trim;
    return phrase('remark.step-says', said => $said) if $said.chars <= SAID-AT-MOST;
    return phrase('remark.step-says', said => $said.substr(0, SAID-AT-MOST) ~ '...');
}

#| a file's whole path, the same however the file was named; '' for no file
sub whole-path-of (Str $path --> Str) {
    return '' if $path eq '';
    return (try $path.IO.resolve.absolute) // $path.IO.absolute;
}
