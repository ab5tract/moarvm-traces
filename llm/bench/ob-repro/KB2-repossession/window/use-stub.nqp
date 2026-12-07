# KB2, the window after OB44's fix: KBStubB.moarvm is loaded, an object of
# its class is made and a role is mixed in, as in OB44's usemix.nqp. With
# KB2_NO_MIXIN=1 the role is not mixed in.
use KBStubA;
role Extra { has $!extra; }
nqp::loadbytecode('KBStubB.moarvm');
my $late := nqp::atkey(KBStubRegistry.WHO, 'KBStubLate');
my $o := $late.new.fill;
say('before: ' ~ $o.show);
unless nqp::atkey(nqp::getenvhash(), 'KB2_NO_MIXIN') {
    $o.HOW.mixin($o, Extra);
    say('after:  ' ~ $o.show);
    say('obj: ' ~ $o.obj);
}
nqp::force_gc();
say('survived gc');
