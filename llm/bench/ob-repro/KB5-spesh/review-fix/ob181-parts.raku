# OB181 probe: the parts of Rakudo's t/02-rakudo/26-channel-closed-promise-race.t,
# chosen by the first argument (no Test module).
sub drain-raced(&end, &take, :$threads = 4) {
    my @channels = (^10000).map: { my $c = Channel.new; $c.send(1); end($c); $c }
    my @threads = (^$threads).map: { Thread.start({ for @channels { take($_); take($_) } }) }
    .finish for @threads;
    @channels
}
given @*ARGS[0] {
    when 'close-poll'    { drain-raced({ .close }, { .poll }); }
    when 'close-receive' { drain-raced({ .close }, { try .receive }); }
    when 'fail-poll'     { drain-raced({ .fail('nope') }, { .poll }); }
    when 'fail-receive'  { drain-raced({ .fail('nope') }, { try .receive }); }
    when 'fail-receive-1' { drain-raced({ .fail('nope') }, { try .receive }, :threads(1)); }
    when 'close-await'   {
        my @channels = drain-raced({ .close }, { .poll });
        my $awaited = start { for @channels { try await $_ } }
        await Promise.anyof($awaited, Promise.in(30));
    }
}
say "done @*ARGS[0]";
