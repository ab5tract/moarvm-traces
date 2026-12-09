# OB42: a heap snapshot of a process with specialised code. Run with
# MVM_SPESH_BLOCKING=1 (and MVM_SPESH_DISABLE unset): nqp-m
# candidate-snapshot.nqp SNAPSHOT_FILE. A sub called often with objects of
# one class gets a candidate whose type tuple names that class; the snapshot
# is then read by ../../PB-F-heap-snapshot-refs.py for the candidates' type
# (MVMSpeshCandidate): every reference of a candidate is of kind unknown
# today, because the REPR's table has no describe_refs and the snapshot
# falls back on gc_mark.
class Point {
    has $!x;
    method x() { $!x }
    method set($x) { $!x := $x; self }
}
sub sum_of_points($first_point, $second_point) {
    nqp::add_i($first_point.x, $second_point.x)
}
sub MAIN(*@ARGS) {
    my str $snapshot_path := @ARGS[1];
    my $first_point := Point.new.set(1);
    my $second_point := Point.new.set(2);
    my int $total := 0;
    my int $call_index := 0;
    while $call_index < 100000 {
        $total := nqp::add_i($total, sum_of_points($first_point, $second_point));
        $call_index++;
    }
    nqp::mvmstartprofile(nqp::hash('kind', 'heap', 'path', $snapshot_path));
    nqp::force_gc();
    nqp::mvmendprofile();
    say("total $total; wrote a heap snapshot");
}
