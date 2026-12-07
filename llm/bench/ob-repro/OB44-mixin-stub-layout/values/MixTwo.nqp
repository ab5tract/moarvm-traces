# OB44, the layouts without a copy: a class of two 8-bit attributes and
# nothing else. Read from this file with its attribute type a stub, each
# attribute has eight bytes (the object's body is 8 + 16 bytes); the mixin
# type, composed in the process, has them at bytes 0 and 1 and the role's
# attribute at byte 8 (8 + 16 bytes too). The sizes are equal, so the rebless
# copies nothing and only the STable changes: $!b is then read at byte 1 of
# what was laid out with $!b at byte 8 (it reads 0), and the role's object
# attribute lies on the eight bytes that hold $!b's 2, which the collector
# then takes for a pointer.
native mix_byte is repr('P6int') is nativesize(8) { }
class MixTwo {
    has mix_byte $!a;
    has mix_byte $!b;
    method fill() {
        nqp::bindattr_i(self, MixTwo, '$!a', 1);
        nqp::bindattr_i(self, MixTwo, '$!b', 2);
        self
    }
    method show() {
        'a=' ~ nqp::getattr_i(self, MixTwo, '$!a') ~ ' b=' ~ nqp::getattr_i(self, MixTwo, '$!b')
    }
}
