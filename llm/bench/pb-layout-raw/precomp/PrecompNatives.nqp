# The native types of the round trip of area E through precompiled files
# (ported-bugs interlude, Task 3): integer types of 4, 2 and 1 bits declared
# in NQP source, in a compilation unit of their own. A class in another
# unit (PrecompSubbyte.nqp) has attributes of these types; whoever loads that
# unit's file has these types whole (read from this unit's file) when it lays
# the class out from the serialized REPR data.
native precomp_nibble is repr('P6int') is nativesize(4) { }
native precomp_pair is repr('P6int') is nativesize(2) { }
native precomp_bit is repr('P6int') is nativesize(1) { }
native precomp_byte is repr('P6int') is nativesize(8) { }
