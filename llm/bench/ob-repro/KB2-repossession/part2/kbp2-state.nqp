# KB2 part 2, OB53: what a program can see of the state a throw inside the
# serialization reader leaves in the thread, by ordinary ops. Not a unit:
# run-part2.sh puts this text in the place of the line "#include
# kbp2-state.nqp" of each program that has one.
#   kbp2_locks()        the number of locks the thread holds
#                       (nqp::threadlockcount): a serialization context's
#                       mutex that a demand took and did not release is one
#   kbp2_collections()  whether the collector runs while the thread makes
#                       300,000 strings (the VM's collection events are
#                       counted): a thread that allocates in the old
#                       generation never fills its nursery, and nothing
#                       else starts a collection in these programs
my class KBP2Queue is repr('ConcBlockingQueue') { }
my $kbp2_collection_events := nqp::create(KBP2Queue);
nqp::vmeventsubscribe($kbp2_collection_events, nqp::hash('gcevent', nqp::what(nqp::list_i())));
sub kbp2_locks() { nqp::threadlockcount(nqp::currentthread()) }
sub kbp2_collections() {
    my $before := nqp::elems($kbp2_collection_events);
    my int $count := 0;
    my int $characters := 0;
    while $count < 300000 {
        # The length is used, so that the specialiser keeps the string.
        $characters := $characters + nqp::chars(nqp::concat('made ', ~$count));
        $count := $count + 1;
    }
    $characters == 3188890 && nqp::elems($kbp2_collection_events) > $before ?? 'some' !! 'none'
}
sub kbp2_state($label) {
    say($label ~ ': locks held ' ~ kbp2_locks() ~ ', collections while 300,000 strings are made: ' ~ kbp2_collections());
}
