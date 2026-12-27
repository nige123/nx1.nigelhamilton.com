# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Terminal::Key;
use NX1::UI::Help;
use NX1::UI::Keymap;
use NX1::UI::Keys;
use NX1::UI::Prompt;
use NX1::UI::Screen;
use NX1::Words;

#| Asks the person something on the status line and waits for the answer:
#| a line of words (a file name, a search) or one letter (yes, no, all).
#| While it asks, the key hints show how to answer.
unit class NX1::UI::Asker;

has NX1::UI::Screen $.screen;
has NX1::UI::Keys   $.keys;

#| Ask for a line of words. Gives back what was typed, which may be
#| nothing, or no answer at all when the person cancels.
method ask (Str $question, Str :$answer = '') {
    my $prompt = NX1::UI::Prompt.new(:$question, :$answer);
    my @hints  = hint-to('accept'), hint-to('cancel');

    return self!while-asking($prompt, @hints, { self!typed-reply($prompt) });
}

#| Ask a question answered by one letter. Gives back 'yes', 'no', 'all'
#| (only where all is offered) or 'cancel'.
method choose (Str $question, Bool :$or-all = False --> Str) {
    my $prompt  = NX1::UI::Prompt.new(:$question);
    my @choices = $or-all ?? <yes no all> !! <yes no>;
    my @hints   = @choices.map(-> $choice { Pair.new(letter-for($choice).uc, phrase('hint.' ~ $choice)) });
    @hints.push(hint-to('cancel'));

    return self!while-asking($prompt, @hints, { self!choice-made(@choices) });
}

#| The person cancelled: say so on the status line. The answer is False,
#| for a move to give back as its own.
method cancelled (--> Bool) {
    $!screen.remark(phrase('remark.cancelled'));
    return False;
}

#| put the question and its hints on the screen, get the answer, and put
#| the screen back as it was
method !while-asking (NX1::UI::Prompt $prompt, @hints, &get-the-answer) {
    my @hints-before = $!screen.hints;
    $!screen.ask-with($prompt);
    $!screen.show-hints(@hints);

    my $answer = get-the-answer();

    $!screen.show-hints(@hints-before);
    $!screen.stop-asking;
    return $answer;
}

method !typed-reply (NX1::UI::Prompt $prompt) {
    loop {
        my $key = $!keys.next-key;
        return Str if is-key-to('cancel', $key.name);
        return $prompt.answer if is-key-to('accept', $key.name);
        edit-the-answer($prompt, $key);
    }
}

method !choice-made (@choices --> Str) {
    loop {
        my $pressed = $!keys.next-letter-or-key;
        return 'cancel' if is-a-cancel($pressed);

        my $choice = choice-for($pressed, @choices);
        return $choice with $choice;
    }
}

#| a key at the answer being typed: the keys that move and rub out in the
#| text do the same here
sub edit-the-answer (NX1::UI::Prompt $prompt, NX1::Terminal::Key $key) {
    return $prompt.type($key.text) if $key.is-text;

    my $move = move-for($key.name);
    return if $move eq '';
    $prompt."$move"() if $prompt.can($move);
}

#| was the key pressed one that cancels?
sub is-a-cancel ($pressed --> Bool) {
    return False unless $pressed ~~ NX1::Terminal::Key;
    return is-key-to('cancel', $pressed.name);
}

#| the choice a letter stands for, among those on offer; none for a letter
#| that answers nothing, or a key that is not a letter
sub choice-for ($pressed, @choices) {
    return Str unless $pressed ~~ Str;
    return @choices.first({ letter-for($_) eq $pressed });
}

#| the letter that gives a choice: y for yes
sub letter-for (Str $choice --> Str) {
    return phrase('choice.' ~ $choice);
}
