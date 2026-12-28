# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::CLI::Page;
use NX1::CLI::Receipt;
use NX1::CLI::Request;
use NX1::Move::OnAFile;
use NX1::Move::Outcome;
use NX1::Move::Replace;
use NX1::Move::Shelf;
use NX1::Words;

#| A move done by name from the command line: `nx1 replace`, `nx1 undo`,
#| or a move the person has added. The move is done on the file, and its
#| receipt shown; a move that could not be done says why in one line on
#| standard error, and the file is as it was.
unit module NX1::CLI::ByName;

#| do the move a command line asked for by name; ends nx1 with 1 when it
#| could not be done
sub do-by-name (NX1::CLI::Request $request) is export {
    my $outcome = outcome-of($request);
    stop-with(phrase('on-a-file.failed',
        move      => $outcome.move,
        path      => $outcome.path,
        complaint => $outcome.complaint,
    )) if $outcome.has-failed;

    return say receipt-as-json($outcome) if $request.as-json;
    show-page(receipt-lines($outcome));
}

#| the move done, and how it ended
sub outcome-of (NX1::CLI::Request $request --> NX1::Move::Outcome) {
    given $request.wants {
        when 'undo'    { return on-the-file($request).undo }
        when 'replace' { return on-the-file($request).do(replace-asked-for($request)) }
        default        { return on-the-file($request, words => $request.words).do(added-move-named($request.move)) }
    }
}

sub on-the-file (NX1::CLI::Request $request, :@words) {
    return NX1::Move::OnAFile.new(
        path     => $request.path,
        stretch  => $request.stretch,
        section  => $request.section,
        stamp    => $request.stamp,
        words    => @words,
        by       => $request.by,
        because  => $request.because,
        is-a-try => $request.is-a-try,
    );
}

sub replace-asked-for (NX1::CLI::Request $request) {
    return NX1::Move::Replace.new(
        old        => $request.words[0],
        with       => $request.words[1],
        everywhere => $request.everywhere,
        is-pattern => $request.as-pattern,
    );
}
