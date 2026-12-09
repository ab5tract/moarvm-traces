# I2 of the review, the part it read and did not run: CStruct's compose
# (CStruct.c 243-245) reads the REPR data of the element struct of an inlined
# CArray member without testing it; the element type here is a struct stubbed
# with {...}.
use NativeCall;
class Elem is repr('CStruct') is Any { ... }
class Holder is repr('CStruct') { HAS Elem @.e[2] is CArray; has int32 $.t }
BEGIN say "Holder composed with an inlined array of a stubbed struct: nativesizeof ", nativesizeof(Holder);
class Elem is repr('CStruct') is Any { has int64 $.p; has int64 $.q }
