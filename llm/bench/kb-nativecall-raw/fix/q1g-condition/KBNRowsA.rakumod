use NativeCall;
class KBNInner is repr('CStruct') is export { has int32 $.a; has int32 $.b }
class KBNOuter is repr('CStruct') is export { has int64 $.x; HAS KBNInner $.in; HAS int32 @.arr[3] is CArray; has Str $.s }
class KBNPInner is repr('CPPStruct') is export { has int16 $.p }
class KBNPOuter is repr('CPPStruct') is export { HAS KBNPInner $.pi; has num64 $.n }
class KBNUnion is repr('CUnion') is export { has int64 $.l; has num32 $.f; HAS KBNInner $.in }
class KBNArr is export { has CArray[int32] $.c; has CArray[KBNInner] $.d }
