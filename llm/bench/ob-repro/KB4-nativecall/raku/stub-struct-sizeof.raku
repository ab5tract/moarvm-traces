# Review of KB4 (not in the proposal): MVM_nativecall_sizeof (nativecall.c
# 867-868) and MVM_nativecall_make_cstruct (nativecall.c 285-291) read a
# struct type's REPR data without testing it; a CStruct type stubbed with
# {...} has none until its full declaration composes it, and a BEGIN block
# runs in between. No nqp:: op. Run:
#   sh probe.sh kb5-zz stub-struct-sizeof.raku               (sizeof)
#   sh probe.sh kb5-zz stub-struct-sizeof.raku KB4R_CASE=cast
use NativeCall;
class S is repr('CStruct') is Any {...}
BEGIN {
    if %*ENV<KB4R_CASE> // '' eq 'cast' {
        say 'nativecast(S, <a pointer>) of a stubbed CStruct: ',
            nativecast(S, CArray[int64].new(1, 2)).raku;
    }
    else {
        say 'nativesizeof of a stubbed CStruct: ', nativesizeof(S);
    }
}
class S { has int64 $.x }
