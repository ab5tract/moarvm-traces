# KB4, D12 (from Raku, no nqp:: ops): nativesizeof of a native type of 1, 2
# or 4 bits answers 0 (nativecall.c:874 reads bits/8 from the REPR data),
# so pointer arithmetic over such a type moves by 0 bytes.
use NativeCall;
my native nibble is repr('P6int') is Int is nativesize(4) { }
my native byte is repr('P6int') is Int is nativesize(8) { }
say 'nativesizeof(nibble, 4 bits): ', nativesizeof(nibble);
say 'nativesizeof(byte, 8 bits):   ', nativesizeof(byte);
my $bytes = CArray[uint8].new(1, 2, 3, 4);
my $pointer = nativecast(Pointer[nibble], $bytes);
say 'Pointer[nibble].add(2) moves by ', $pointer.add(2) - $pointer, ' bytes (8 expected for a byte)';
