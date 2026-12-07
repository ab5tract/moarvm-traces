# The classes of the round trip of area E through precompiled files
# (ported-bugs interlude, Task 3): attributes of the 4-, 2- and 1-bit types
# of PrecompNatives.nqp between wider ones, and a class whose last attribute
# is 4 bits wide. Compiled to a .moarvm file, the classes are objects of the
# file's serialization context and their attribute types are objects of the
# other file's; the loader lays the classes out from the serialized REPR
# data (deserialize_stable_size and deserialize_repr_data).
use PrecompNatives;
class PrecompSubbyte {
    has precomp_byte $!before;
    has precomp_nibble $!four;
    has precomp_byte $!after4;
    has precomp_pair $!two;
    has precomp_byte $!after2;
    has precomp_bit $!one;
    has precomp_byte $!after1;
    has int $!wide;
    has precomp_byte $!end;
    method bind_all() {
        nqp::bindattr_i(self, PrecompSubbyte, '$!before', 17);
        nqp::bindattr_i(self, PrecompSubbyte, '$!after4', 100);
        nqp::bindattr_i(self, PrecompSubbyte, '$!after2', 101);
        nqp::bindattr_i(self, PrecompSubbyte, '$!after1', 102);
        nqp::bindattr_i(self, PrecompSubbyte, '$!wide', 0x0123456789ABCDEF);
        nqp::bindattr_i(self, PrecompSubbyte, '$!end', 103);
        nqp::bindattr_i(self, PrecompSubbyte, '$!four', 7);
        nqp::bindattr_i(self, PrecompSubbyte, '$!two', 3);
        nqp::bindattr_i(self, PrecompSubbyte, '$!one', 1);
        self
    }
    method widths() {
        'nibble=' ~ nqp::objprimbits(precomp_nibble) ~ ' pair=' ~ nqp::objprimbits(precomp_pair)
            ~ ' bit=' ~ nqp::objprimbits(precomp_bit) ~ ' byte=' ~ nqp::objprimbits(precomp_byte)
    }
    method show() {
        my @parts := nqp::list_s();
        for ('$!before', '$!four', '$!after4', '$!two', '$!after2', '$!one', '$!after1', '$!wide', '$!end') -> $name {
            nqp::push_s(@parts, nqp::substr($name, 2) ~ '=' ~ nqp::getattr_i(self, PrecompSubbyte, $name));
        }
        nqp::join(' ', @parts)
    }
}
class PrecompSubbyteLast {
    has int $!wide;
    has precomp_nibble $!last;
    method bind_all() {
        nqp::bindattr_i(self, PrecompSubbyteLast, '$!wide', -2);
        nqp::bindattr_i(self, PrecompSubbyteLast, '$!last', 7);
        self
    }
    method show() {
        'wide=' ~ nqp::getattr_i(self, PrecompSubbyteLast, '$!wide') ~ ' last=' ~ nqp::getattr_i(self, PrecompSubbyteLast, '$!last')
    }
}
