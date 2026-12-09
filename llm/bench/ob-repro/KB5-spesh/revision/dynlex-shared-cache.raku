# Revision probe (KB5 Step 0, after the review): the dynamic-lexical cache
# of a frame (extra->dynlex_cache_name, _reg, _type; frame.c 1430-1458) is
# written by its own thread and, through a start block's fallback lookup on
# the Promise's context (Rakudo's DYNAMIC, stubs.rakumod 36-48), by pool
# threads, with no synchronisation. Here the main thread stays in the frames
# (it does not leave them) and reads $*KB5-A in a loop five frames below the
# declarations, while start blocks begun from the same place read $*KB5-B.
# A torn cache entry would give one of them the other's value.
sub level5($rounds) {
    my @promises = (^4).map: { start { my $wrong = 0; for ^$rounds { $wrong++ unless $*KB5-B eq 'b' }; $wrong } };
    my $wrong-main = 0;
    for ^($rounds * 4) { $wrong-main++ unless $*KB5-A eq 'a' }
    my $wrong-pool = [+] @promises.map(*.result);
    say "main thread: $wrong-main wrong of {$rounds * 4}; pool threads: $wrong-pool wrong of {$rounds * 4}";
}
sub level4($rounds) { level5($rounds) }
sub level3($rounds) { level4($rounds) }
sub level2($rounds) { level3($rounds) }
sub declare($rounds) { my $*KB5-A = 'a'; my $*KB5-B = 'b'; level2($rounds) }
declare(@*ARGS[0] // 200000);
