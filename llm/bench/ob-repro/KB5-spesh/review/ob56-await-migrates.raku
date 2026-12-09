# Review probe (KB5 Step 0 review): a start block's frames are resumed on
# another pool thread after a non-blocking await (6.d), through
# continuationcontrol/continuationinvoke; the frames promoted to the heap
# before the await keep header.owner of the first thread. Prints the thread
# before and after, and the backtrace length of a die after the await.
my @promises = (^200).map: -> $index {
    start {
        my $before = $*THREAD.id;
        my &closure = { $index };        # takes a closure: the frame goes to the heap
        await Promise.in(0.001 * ($index % 20));
        my $spin = 0; $spin++ for ^20000;
        my $after = $*THREAD.id;
        sub thrower() { die "x$index" }
        ($before, $after, closure())
    }
}
my $moved = 0;
for @promises -> $promise {
    my ($before, $after) = await $promise;
    $moved++ if $before != $after;
}
say "resumed on another thread: $moved of 200";
my $broken = start { await Promise.in(0.02); sub thrower() { die "late" }; thrower() };
try await $broken;
say "backtrace frames of a die after await: ", $!.backtrace.list.elems;
