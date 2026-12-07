# KB2, the window after OB44's fix: a unit with a class that has inline
# attributes of KBStubA's narrow type, and that repossesses the narrow
# type's STable with the class in its type check cache. When this unit is
# read, the class is stubbed, and so sized, while the repossessed type has
# no REPR data.
use KBStubA;
class KBStubLate {
    has kb_narrow $!a;
    has kb_narrow $!b;
    has kb_narrow $!c;
    has kb_narrow $!d;
    has $!obj;
    method fill() {
        nqp::bindattr_i(self, KBStubLate, '$!a', 1);
        nqp::bindattr_i(self, KBStubLate, '$!b', 2);
        nqp::bindattr_i(self, KBStubLate, '$!c', 3);
        nqp::bindattr_i(self, KBStubLate, '$!d', 4);
        nqp::bindattr(self, KBStubLate, '$!obj', 'hello');
        self
    }
    method show() {
        'a=' ~ nqp::getattr_i(self, KBStubLate, '$!a') ~ ' b=' ~ nqp::getattr_i(self, KBStubLate, '$!b')
        ~ ' c=' ~ nqp::getattr_i(self, KBStubLate, '$!c') ~ ' d=' ~ nqp::getattr_i(self, KBStubLate, '$!d')
    }
    method obj() { nqp::getattr(self, KBStubLate, '$!obj') }
}
BEGIN { nqp::settypecache(kb_narrow, [kb_narrow, KBStubLate]); }
nqp::bindkey(KBStubRegistry.WHO, 'KBStubLate', KBStubLate);
