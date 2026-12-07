# KB2, OB47, one thread: KBWinB.moarvm is loaded, whose repossession of
# KBWinBase's STable reads KBWinD's kept object of that class inside the
# window. With KB2_READ_KEPT_FIRST=1 the kept object is read before, so
# that nothing of the class is read in the window (the control).
use KBWinA;
my $o := KBWinBase.new.fill('one', 'two', 7);
say('before: ' ~ $o.show);
if nqp::atkey(nqp::getenvhash(), 'KB2_READ_KEPT_FIRST') {
    nqp::loadbytecode('KBWinD.moarvm');
    say('kept, read first: ' ~ nqp::atkey(KBWinRegistry.WHO, 'KBWinD').kept.show);
}
nqp::loadbytecode('KBWinB.moarvm');
say('after:  ' ~ $o.show);
say('kept:   ' ~ nqp::atkey(KBWinRegistry.WHO, 'KBWinD').kept.show);
say('a new object: ' ~ KBWinBase.new.fill('new one', 'new two', 8).show);
nqp::force_gc();
say('survived gc');
