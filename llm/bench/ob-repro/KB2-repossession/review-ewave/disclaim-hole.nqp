# Review of the E wave: MVM_sc_disclaim reaches the code demand for every
# null code slot. A context made by the program, a code object in slot 2
# of its code list and none in slots 0 and 1: before E1 the demand read
# through the null reader (exit 139 on kb5-c4); since E1 it throws, with
# the mutex released. (Slot 0 of the objects is filled: MVM_sc_disclaim
# does not survive a hole among the objects, see the review.)
# Then a second thread disclaims the context again: the throw left the code
# list in place, so the code demand takes the context's mutex once more,
# and the thread finishes (60 s limit) only if the first throw released it.
my $context := nqp::createsc('kbe-review-disclaim-hole');
nqp::scsetcode($context, 2, sub () { 42 });
nqp::scsetobj($context, 0, nqp::list());
try {
    nqp::scdisclaim($context);
    say('disclaim: done');
    CATCH { say('disclaim: caught: ' ~ ~$!); }
}
my $thread := nqp::newthread({
    try {
        nqp::scdisclaim($context);
        say('thread: disclaim done');
        CATCH { say('thread: caught: ' ~ ~$!); }
    }
}, 0);
nqp::threadrun($thread);
nqp::threadjoin($thread);
say('end');
