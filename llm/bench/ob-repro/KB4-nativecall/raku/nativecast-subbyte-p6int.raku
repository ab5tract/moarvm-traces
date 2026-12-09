# OB83, the second arm (point 4 of the review): a 4-bit native type that is
# not an Int reaches nativecall_cast's P6int arm (nativecall.c 724-759),
# whose default reads 8 bytes as the P6opaque arm's does (the kept
# nativecast-subbyte.raku, a type that is an Int, takes that one).
use NativeCall;
my native OwnNibble is repr('P6int') is Any is nativesize(4) { }
my $one_byte = CArray[uint8].new(7);
my $box := nativecast(OwnNibble, $one_byte);
say 'nativecast(OwnNibble, <one byte 7>) made a ', $box.^name;
