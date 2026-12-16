# The unbox of an Int to a native int in a hot loop (sp_p6oget_bi once the frame
# is specialised): small values, and a big integer that fits 64 bits.
sub unbox-sum(Int $start, int $count) {
    my int $sum = 0;
    my Int $boxed = $start;
    my int $index = 0;
    while $index < $count {
        my int $native = $boxed;
        $sum = $sum + ($native +& 0xFFFF) * ($index +& 7);
        $boxed = $boxed + 1;
        $index = $index + 1;
    }
    $sum
}
say unbox-sum(-5, 400000);
say unbox-sum(2147483000, 400000);
say unbox-sum(4611686018427387904, 400000);
say unbox-sum(-4611686018427387904, 400000);
say (try { unbox-sum(9223372036854775000, 400000) }) // "refused: $!.message()";
