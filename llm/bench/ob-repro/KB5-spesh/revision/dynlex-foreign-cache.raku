# Revision probe (KB5 Step 0, after the review; a second cross-thread writer
# of a frame's extra, found while answering C1). A start block that reads a
# dynamic variable it does not declare falls back to
# nqp::getlexreldyn(Promise.$!dynamic_context, ...) (Rakudo's DYNAMIC,
# stubs.rakumod 36-48): the lookup walks the frames of the thread that called
# start, and when it finds the variable more than one frame up it caches the
# find in those frames' extra (try_cache_dynlex, frame.c 1430-1458, through
# MVM_frame_extra), while that thread is leaving them. The main thread here
# calls start three frames below the declaration and returns at once.
sub declare($round)   { my $*KB5-DYNAMIC = $round; middle($round) }
sub middle($round)    { lower($round) }
sub lower($round)     { start { $*KB5-DYNAMIC } }
my @promises;
my $rounds = @*ARGS[0] // 20000;
@promises.push: declare($_) for ^$rounds;
my $wrong = 0;
for @promises.kv -> $index, $promise { $wrong++ unless (await $promise) == $index }
say "start blocks that read the declaring frame's value: {$rounds - $wrong} of $rounds";
