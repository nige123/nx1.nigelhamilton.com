# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Terminal::Key;

#| The keys on their way to being acted on. A read from the terminal can
#| bring several at once (a paste, or keys typed ahead); they wait here and
#| are handed out one at a time. The screen is drawn just before waiting
#| for more, so keys that arrived together are drawn once.
unit class NX1::UI::Keys;

#| the terminal: NX1::Terminal, or a stand-in with the same methods
has $.terminal;

#| what draws the screen: called before each wait for a key
has $.draw-the-screen;

#| what to do when nx1 is told to stop: it does not come back
has $.stop-at-once;

has @!waiting;                  # keys read from the terminal and not yet handed out
has Bool $!has-news = True;     # has anything happened since the screen was drawn?

#| the next key to act on
method next-key {
    until @!waiting.elems {
        self!draw-if-there-is-news;
        @!waiting.append($!terminal.next-keys);
    }
    $!has-news = True;

    my $key = @!waiting.shift;
    return $!stop-at-once.() if $key.name eq 'stop';
    return self.next-key if $key.name eq 'resize';      # drawing again was all it asked
    return $key;
}

#| The first character of the next thing typed, in lower case, or the key
#| itself when it is not text. Characters typed straight after the first
#| arrive as part of the same key: they go back to wait their turn, so
#| answers typed ahead are each taken as an answer.
method next-letter-or-key {
    my $key = self.next-key;
    return $key unless $key.is-text;

    my $typed-after = $key.text.substr(1);
    @!waiting.unshift(NX1::Terminal::Key.typed($typed-after)) if $typed-after ne '';
    return $key.text.substr(0, 1).lc;
}

method !draw-if-there-is-news {
    return unless $!has-news;

    $!draw-the-screen.();
    $!has-news = False;
}
