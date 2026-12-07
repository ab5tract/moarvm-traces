# KB2, row 6: the kept object is read from KBBodyA (allocated with the
# class's size), KBBodyB1.moarvm is loaded (the object is reblessed to the
# larger mixin type and gets a replaced body), then KBBodyB2.moarvm (the
# repossession frees the replaced body and clears the pointer; P6opaque's
# deserialize sees the sizes differ and calls allocate_replaced_body, which
# copies the mixin type's size from the object's own, smaller body).
use KBBodyA;
my $kept := nqp::atkey(KBBodyRegistry.WHO, '$kept');
say('as in A:  ' ~ $kept.show);
nqp::loadbytecode('KBBodyB1.moarvm');
say('after B1: ' ~ $kept.show ~ ' ' ~ $kept.show_extra);
nqp::loadbytecode('KBBodyB2.moarvm');
say('after B2: ' ~ $kept.show ~ ' ' ~ $kept.show_extra);
nqp::force_gc();
say('survived gc');
