# Review of KB4 (not in the proposal): CArray's at_pos and bind_pos
# (CArray.c 265-290, 367-376) test a managed array's index against elems and
# allocated only from above; a negative index reads and writes before the
# block. No nqp:: op. On kb5-zz the read gives a value that is no element;
# the AddressSanitizer build reported nothing in the one run made. Run:
#   sh probe.sh kb5-zz carray-negative-index.raku
use NativeCall;
my $array = CArray[int64].new(1, 2, 3);
my $index = -2;
say 'CArray[int64].new(1,2,3)[-2] read: ', $array[$index];
$array[$index] = 99;
say 'wrote 99 at -2; [0] is ', $array[0];
