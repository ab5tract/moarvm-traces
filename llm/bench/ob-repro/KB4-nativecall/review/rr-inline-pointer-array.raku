# Re-review of the revised KB4 proposal, P7 rule 3 ("a bind copies
# min(room, elems * elem_size) bytes from the value; the value is not kept"):
# an inlined array whose elements are pointers (Str, CArray, CPointer) is
# accepted at compose today, with a pointer per element. Under the rule the
# copy puts into the room pointers that the bound value owns (a managed
# CArray of Str frees its strings in gc_cleanup, CArray.c 154-158) while
# nothing keeps the value alive. This shows the declarations compose and
# what the room holds after construction; the use-after-free itself is by
# reading (there is no code of the rule). Plain Raku.
#   sh probe.sh kb5-zz rr-inline-pointer-array.raku
use NativeCall;
class WithStrings is repr('CStruct') { has int64 $.h; HAS Str @.s[2] is CArray; has int64 $.t }
class WithArrays  is repr('CStruct') { has int64 $.h; HAS CArray[int32] @.x[2] is CArray; has int64 $.t }
class WithPointers is repr('CStruct') { has int64 $.h; HAS Pointer @.p[2] is CArray; has int64 $.t }
say "nativesizeof: WithStrings ", nativesizeof(WithStrings), ", WithArrays ", nativesizeof(WithArrays),
    ", WithPointers ", nativesizeof(WithPointers);
