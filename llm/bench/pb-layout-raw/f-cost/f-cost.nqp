# Scratch: the time of a heap snapshot of a process that holds COUNT boxes of
# an own P6str type (area F: describe_refs looks its name up once per box).
sub MAIN(*@ARGS) {
    my str $snapshot_path := @ARGS[1];
    my int $box_count := +@ARGS[2];
    my $str_type := nqp::newtype(nqp::null(), 'P6str');
    nqp::setdebugtypename($str_type, 'f_cost_box');
    my @boxes := nqp::list();
    my int $box_index := 0;
    while $box_index < $box_count {
        nqp::push(@boxes, nqp::box_s('string number ' ~ $box_index, $str_type));
        $box_index++;
    }
    nqp::force_gc();
    my int $started := nqp::time();
    nqp::mvmstartprofile(nqp::hash('kind', 'heap', 'path', $snapshot_path));
    nqp::force_gc();
    nqp::mvmendprofile();
    say(nqp::elems(@boxes) ~ ' boxes: snapshot in ' ~ nqp::div_i(nqp::time() - $started, 1000000) ~ ' ms');
}
