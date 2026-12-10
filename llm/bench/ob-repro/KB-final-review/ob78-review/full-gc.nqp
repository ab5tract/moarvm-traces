# OB78 review: full collections. nqp::force_gc alone collects the nursery
# only (orchestrate.c is_full_collection: under 20 MiB promoted since the
# last full collection it is not full), and the reader allocates stubs in
# the second generation, so they are freed only by a full collection. With
# ROB_FULL=heap the heap profiler is started (every collection is then
# full); otherwise ~60 MiB is promoted between collections.
sub rob_full_gc() {
    if nqp::existskey(nqp::getenvhash(), 'ROB_FULL') && nqp::atkey(nqp::getenvhash(), 'ROB_FULL') eq 'heap' {
        nqp::force_gc();
    }
    else {
        my $round := 0;
        while $round < 4 {
            my @keep;
            my $i := 0;
            while $i < 400000 { nqp::push(@keep, nqp::list($i, 'x')); $i++ }
            nqp::force_gc();
            nqp::force_gc();
            $round++;
        }
        nqp::force_gc();
    }
}
