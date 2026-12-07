use NativeCall;
class KB2Struct is repr('CStruct') is export {
    has int32 $.a is rw;
    has num64 $.b is rw;
}
