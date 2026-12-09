# New in the revision: CUnion's bind_attribute has arms for a CArray, a
# CStruct, a CPointer and a string member only; a value bound to a member
# whose type is a CPPStruct or a CUnion (a pointer member, not inlined)
# writes a NULL pointer and keeps the value as what the member answers.
use NativeCall;
class Target is repr('CUnion') { has int64 $.a is rw }
class CppTarget is repr('CPPStruct') { has int64 $.a is rw }
class StructTarget is repr('CStruct') { has int64 $.a is rw }
class Holder is repr('CUnion') {
    has Target $.to-union;
    has CppTarget $.to-cpp;
    has StructTarget $.to-struct;
    method bind-union($value)  { $!to-union := $value<> }
    method bind-cpp($value)    { $!to-cpp := $value<> }
    method bind-struct($value) { $!to-struct := $value<> }
}
sub pointer-word($holder) { nativecast(CArray[uint64], $holder)[0] == 0 ?? 'NULL' !! 'a pointer' }
my $holder = Holder.new;
$holder.bind-struct(StructTarget.new);
say "after binding a CStruct value to a pointer member of a CUnion, the union holds: ", pointer-word($holder);
$holder.bind-union(Target.new);
say "after binding a CUnion value:    ", pointer-word($holder);
$holder.bind-struct(StructTarget.new);
$holder.bind-cpp(CppTarget.new);
say "after binding a CPPStruct value: ", pointer-word($holder);
