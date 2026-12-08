# KB4, OB58 (from Raku, no nqp:: ops): a second compose of CArray[int64],
# through Metamodel::Primitives.compose_type, with an int8 element type,
# while an array of the first layout exists. The array is then read by the
# new layout.
use NativeCall;
my $array = CArray[int64].new(1, 2, 3);
say 'before: ', $array[0], ',', $array[1], ',', $array[2];
try {
    Metamodel::Primitives.compose_type(CArray[int64], { array => { type => int8 } });
    say 'CArray[int64] composed again with int8 elements';
    CATCH { default { say 'the second compose is refused: ', .message } }
}
say 'after:  ', $array[0], ',', $array[1], ',', $array[2];
