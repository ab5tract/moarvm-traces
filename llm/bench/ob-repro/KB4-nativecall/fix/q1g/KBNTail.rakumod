# Task 4, Q1g (i-b): a precompiled struct whose inlined array's room is
# longer than its dimension; with the tail its view has the dimension.
use NativeCall;
class KBNTailHolder is repr('CStruct') is export {
    has int32 $.head is rw;
    HAS int8 @.a[3] is CArray;
    has int32 $.t is rw;
}
class KBNTailUnusedLast is repr('CPPStruct') is export {
    HAS int16 @.b[5] is CArray;
}
