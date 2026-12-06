# PB-F (ported-bugs interlude, area F; p6-differences.md C9): P6str has a
# reference in its body and no describe_refs, so a heap snapshot records the
# string a P6str box holds through the fallback (the REPR's gc_mark and a
# reference of kind "unknown", with no description).
#
# This program writes a heap snapshot of a process that holds 40 boxes of an
# own P6str type named pb_f_str_box:
#     nqp-m PB-F-p6str-describe-refs.nqp SNAPSHOT_FILE
# and PB-F-heap-snapshot-refs.py SNAPSHOT_FILE pb_f_str_box reads it: it
# prints the references of those boxes by kind and description and the
# verdict ("verdict: BUG ..." while a box has a reference of kind unknown,
# "verdict: fixed ..." when every reference is described).
sub MAIN(*@ARGS) {
    my str $snapshot_path := @ARGS[1];
    my $str_type := nqp::newtype(nqp::null(), 'P6str');
    nqp::setdebugtypename($str_type, 'pb_f_str_box');
    my @boxes := nqp::list();
    my int $box_index := 0;
    while $box_index < 40 {
        nqp::push(@boxes, nqp::box_s('string number ' ~ $box_index, $str_type));
        $box_index++;
    }
    nqp::mvmstartprofile(nqp::hash('kind', 'heap', 'path', $snapshot_path));
    nqp::force_gc();
    nqp::mvmendprofile();
    say('wrote a heap snapshot with ' ~ nqp::elems(@boxes) ~ ' live boxes of pb_f_str_box');
}
