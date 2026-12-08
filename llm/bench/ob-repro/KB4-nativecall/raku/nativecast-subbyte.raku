# KB4 (new, from Raku, no nqp:: ops): nativecall_cast (nativecall.c) reads a
# cast target of a P6int type of 1, 2 or 4 bits at 64 bits (the default arm
# of its switch on the storage spec's bits, 696 and 755), past a source that
# is only one byte wide: a heap read out of bounds on an AddressSanitizer
# build, and a nonsense value otherwise.
use NativeCall;
my native nibble is repr('P6int') is Int is nativesize(4) { }
my $one_byte = CArray[uint8].new(7);
say 'nativecast(nibble, <one byte 7>): ', nativecast(nibble, $one_byte);
