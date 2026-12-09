# New in the revision: how the three struct REPRs lay an inlined array out.
use NativeCall;
class InCStruct   is repr('CStruct')   { has int8 $.x; HAS int8 @.a[3] is CArray }
class InCPPStruct is repr('CPPStruct') { has int8 $.x; HAS int8 @.a[3] is CArray }
class InCUnion    is repr('CUnion')    { has int8 $.x; HAS int8 @.a[3] is CArray }
say "char x; char a[3] (C: 4, as a union 3): CStruct ", nativesizeof(InCStruct),
    ", CPPStruct ", nativesizeof(InCPPStruct), ", CUnion ", nativesizeof(InCUnion);
class NoShape is repr('CStruct') { has int8 $.x; HAS int32 @.a is CArray; has int8 $.y }
say "HAS int32 \@.a is CArray with no shape, between two int8: CStruct ", nativesizeof(NoShape);
class Elem is repr('CStruct') { has int64 $.p is rw; has int64 $.q is rw }
class OfStructs is repr('CStruct') { HAS Elem @.e[2] is CArray; has int64 $.t is rw }
say "an inlined array of two 16-byte structs, then an int64: CStruct ", nativesizeof(OfStructs);
