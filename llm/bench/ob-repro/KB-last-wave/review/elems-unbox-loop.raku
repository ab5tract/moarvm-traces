# The review's Raku probe (2026-12-09): elems on a concrete array in a
# hot routine, and an unbox of an Int and of a native-boxed value, so the
# spesh log shows whether the concrete-only rewrites still fire.
use nqp;
sub count-elems(@list) { my int $total = 0; for ^200 { $total += @list.elems }; $total }
sub raw-elems(\list) { nqp::elems(nqp::getattr(list, List, '$!reified')) }
sub unbox-int(Int $value) { nqp::unbox_i($value) }
sub unbox-num(Num $value) { nqp::unbox_n($value) }
sub unbox-str(Str $value) { nqp::unbox_s($value) }
my @array = 1..10;
my int $sum = 0;
for ^20000 {
    $sum += count-elems(@array);
    $sum += raw-elems(@array);
    $sum += unbox-int($_);
    $sum += unbox-num(1e0).Int;
    $sum += unbox-str("ab").chars;
}
say $sum;
