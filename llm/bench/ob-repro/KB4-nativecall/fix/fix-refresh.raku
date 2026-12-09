# Task 4, P7 rule 5 (OB101, OB104, the CUnion arm): what the refresh after a
# native call keeps and what it drops. NativeCall's `refresh` is the call's
# refresh; memset and memcpy from libc stand in for C that writes the struct.
# Each line is "ok N - ..." or "not ok N - ...".
use NativeCall;
my $test_number = 0;
sub check($condition, $description) {
    say ($condition ?? "ok " !! "not ok ") ~ ++$test_number ~ " - $description";
}

# 06-struct.t's MyStruct: an array bound in TWEAK, the member read after the call.
class MyStruct is repr('CStruct') {
    has long $.long;
    has CArray[long] $.arr;
    submethod TWEAK {
        my $arr := CArray[long].new;
        $arr[0] = 1;
        $arr[1] = 2;
        $!arr := $arr;
    }
}
my $my_struct = MyStruct.new;
my $before = $my_struct.arr;
refresh($my_struct);
check $my_struct.arr === $before, "a bound array is the same object after the refresh";
check ((try $my_struct.arr.elems) // -1) == 2, "and still knows its two elements";
check $my_struct.arr[0] == 1 && $my_struct.arr[1] == 2, "and reads 1, 2";

# C clears the pointer of a struct and of a union of the same shape.
class AsStruct is repr('CStruct') {
    has CArray[int32] $.arr;
    submethod TWEAK { $!arr := CArray[int32].new(11, 22, 33, 44) }
    method bind-arr(\value) { $!arr := value }
}
class AsUnion is repr('CUnion') {
    has CArray[int32] $.arr;
    has int64 $.number;
    submethod TWEAK { $!arr := CArray[int32].new(11, 22, 33, 44) }
}
sub clear-struct(AsStruct, int32, size_t --> Pointer) is native is symbol('memset') { * }
sub clear-union(AsUnion, int32, size_t --> Pointer) is native is symbol('memset') { * }
my $struct = AsStruct.new;
check $struct.arr.defined && $struct.arr[0] == 11, "a struct's bound array before the call";
clear-struct($struct, 0, 8);
check !$struct.arr.defined, "after C cleared the struct's pointer the member is the type object";
my $union = AsUnion.new;
clear-union($union, 0, 8);
check !$union.arr.defined, "after C cleared the union's pointer the member is the type object";
my $kept_union = AsUnion.new;
my $kept_union_array = $kept_union.arr;
refresh($kept_union);
check $kept_union.arr === $kept_union_array, "a union's bound array is kept while C did not change it";

# C replaces the pointer: the member answers an object of the new pointer.
sub copy-pointer(AsStruct, CArray[size_t], size_t --> Pointer) is native is symbol('memcpy') { * }
my $replaced = AsStruct.new;
my $first_array = $replaced.arr;
my $other_array = CArray[int32].new(5, 6, 7, 8);
my $holder = AsStruct.new;
$holder.bind-arr($other_array<>);
my $pointer_source = CArray[size_t].new(nativecast(CArray[size_t], $holder)[0]);
copy-pointer($replaced, $pointer_source, 8);
check !($replaced.arr === $first_array), "after C replaced the pointer the member is another object";
check $replaced.arr[0] == 5 && $replaced.arr[3] == 8, "which reads the new pointer's elements";

# OB104: an array of arrays that holds itself.
my $ring = CArray[CArray].new;
$ring[0] = $ring;
refresh($ring);
check $ring[0] === $ring, "an array that holds itself survives the refresh and is kept";

# A ring of structs and a list of 200,000 structs linked by pointer members.
class Node is repr('CStruct') {
    has int64 $.value;
    has Node $.next;
    method link(\next) { $!next := next }
}
my $node_a = Node.new(value => 1);
my $node_b = Node.new(value => 2);
$node_a.link($node_b<>);
$node_b.link($node_a<>);
refresh($node_a);
check $node_a.next === $node_b && $node_b.next === $node_a, "a ring of two structs survives and is kept";
my @nodes = (^200_000).map({ Node.new(value => $_) });
for ^(@nodes.elems - 1) -> $i { @nodes[$i].link(@nodes[$i + 1]<>) }
refresh(@nodes[0]);
my $same = 0;
for ^(@nodes.elems - 1) -> $i { $same++ if @nodes[$i].next === @nodes[$i + 1] }
check $same == 199_999, "a list of 200,000 structs survives and every node is the one it was ($same)";

# What a refresh drops is freed by nobody but the collector: no use after free.
my @structs = (^2_000).map({ my $s = MyStruct.new; refresh($s); $s });
for ^2 { my @churn = (^100_000).map({ CArray[long].new(99, 98) }).eager }
check @structs.grep({ .arr[0] == 1 && .arr[1] == 2 }).elems == 2_000, "2,000 structs read their arrays after a refresh and a churn";
