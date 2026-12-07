# KB2, OB47, two threads; for a scratch build with the hook of
# kb-repossession-raw/census-instrumentation.py and MVM_KB2_WINDOW_GC=
# KBWinBase in the environment. A second thread starts collections in a
# loop. KBWinPlainB.moarvm is loaded; in the window of KBWinBase's STable
# the hook marks the loading thread blocked, as the lock of another
# serialization context's mutex would, until a collection has started. The
# collection traces the objects of KBWinBase that this thread holds.
use KBWinA;
my @kept;
my $count := 0;
while $count < 1000 {
    nqp::push(@kept, KBWinBase.new.fill('one', 'two', $count));
    $count++;
}
say('before: ' ~ @kept[999].show);
my $stop := nqp::list_i(0);
my $collector := nqp::newthread(sub () {
    # The pause lets the loading thread leave the blocked state between
    # two collections; without it that can take tens of seconds.
    until nqp::atpos_i($stop, 0) { nqp::force_gc(); nqp::sleep(0.002); }
}, 0);
nqp::threadrun($collector);
nqp::loadbytecode('KBWinPlainB.moarvm');
nqp::bindpos_i($stop, 0, 1);
nqp::threadjoin($collector);
say('after:  ' ~ @kept[999].show);
nqp::force_gc();
say('survived gc');
