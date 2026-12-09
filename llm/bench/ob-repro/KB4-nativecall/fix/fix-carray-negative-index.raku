# Task 4, Q7a (OB91): a negative index into a managed CArray is refused, in
# at_pos and in bind_pos; into memory that came from C it is C's to allow.
# Each line "ok N - ..." or "not ok N - ...".
use NativeCall;
my $test_number = 0;
sub check($condition, $description) {
    say ($condition ?? "ok " !! "not ok ") ~ ++$test_number ~ " - $description";
}
my $managed = CArray[int64].new(1, 2, 3);
my $read = try $managed.AT-POS(-2);
check !$read.defined && ($!.message // '') eq 'CArray: Index out of bounds', "a read at -2 of a managed array is refused: {$! ?? $!.message !! $read}";
my $written = try { $managed.ASSIGN-POS(-1, 9); True };
check !$written && ($!.message // '') eq 'CArray: Index out of bounds', "a write at -1 of a managed array is refused: {$! ?? $!.message !! 'accepted'}";
check $managed.list.join(',') eq '1,2,3', "the array is as it was";
my $strings = CArray[Str].new('a', 'b');
my $string_read = try $strings.AT-POS(-1);
check ($!.message // '') eq 'CArray: Index out of bounds', "a read at -1 of a managed array of strings is refused";
# Memory from C: a view one element into the managed array's storage.
my $base = nativecast(Pointer, $managed);
my $from_c = nativecast(CArray[int64], Pointer.new($base.Int + 8));
check $from_c.AT-POS(-1) == 1, "a read at -1 of an array that came from C is C's to allow ({$from_c.AT-POS(-1)})";
