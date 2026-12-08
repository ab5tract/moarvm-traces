# KB2, OB40: two native types whose width the compilation takes from its
# environment (KB2_INT_BITS, KB2_NUM_BITS), and classes with attributes of
# them. The file's text is the same for every width, so the serialization
# context has one handle whatever the width, as a module has that is built
# again in another configuration. KB2_INT_UNSIGNED=1 makes the integer type
# unsigned (the default is signed).
native kb_int is repr('P6int') { }
native kb_num is repr('P6num') { }
BEGIN {
    my $int_bits := +nqp::atkey(nqp::getenvhash(), 'KB2_INT_BITS');
    my $num_bits := +nqp::atkey(nqp::getenvhash(), 'KB2_NUM_BITS');
    my $int_unsigned := nqp::existskey(nqp::getenvhash(), 'KB2_INT_UNSIGNED') ?? +nqp::atkey(nqp::getenvhash(), 'KB2_INT_UNSIGNED') !! 0;
    nqp::composetype(kb_int, nqp::hash('integer', nqp::hash('bits', $int_bits, 'unsigned', $int_unsigned)));
    nqp::composetype(kb_num, nqp::hash('float', nqp::hash('bits', $num_bits)));
    # Each type has a type check cache of two entries from the start (the
    # later unit stores one of one entry; throw/ needs a cache to be there).
    nqp::settypecache(kb_int, [kb_int, NQPMu]);
    nqp::settypecache(kb_num, [kb_num, NQPMu]);
}
class KBInts {
    has kb_int $!a;
    has kb_int $!b;
    has kb_int $!c;
    has kb_int $!d;
    has $!obj;
    method fill() {
        nqp::bindattr(self, KBInts, '$!obj', 'hello');
        nqp::bindattr_i(self, KBInts, '$!a', 1);
        nqp::bindattr_i(self, KBInts, '$!b', 2);
        nqp::bindattr_i(self, KBInts, '$!c', 3);
        nqp::bindattr_i(self, KBInts, '$!d', 4);
        self
    }
    method show() {
        'a=' ~ nqp::getattr_i(self, KBInts, '$!a') ~ ' b=' ~ nqp::getattr_i(self, KBInts, '$!b')
        ~ ' c=' ~ nqp::getattr_i(self, KBInts, '$!c')
        ~ ' d=' ~ (nqp::getattr_i(self, KBInts, '$!d') == 4 ?? '4' !! 'not 4')
    }
    method obj() { nqp::getattr(self, KBInts, '$!obj') }
}
class KBNums {
    has kb_num $!x;
    has kb_num $!y;
    has $!obj;
    method fill() {
        nqp::bindattr(self, KBNums, '$!obj', 'hello');
        nqp::bindattr_n(self, KBNums, '$!x', 1.5e0);
        nqp::bindattr_n(self, KBNums, '$!y', 2.5e0);
        self
    }
    method show() {
        'x=' ~ (nqp::getattr_n(self, KBNums, '$!x') == 1.5e0 ?? '1.5' !! 'not 1.5')
        ~ ' y=' ~ (nqp::getattr_n(self, KBNums, '$!y') == 2.5e0 ?? '2.5' !! 'not 2.5')
    }
    method obj() { nqp::getattr(self, KBNums, '$!obj') }
}
