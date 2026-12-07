# OB44: the sizes of the objects. Run in a directory that holds MixOne.moarvm
# (same-file/ or own-file/): nqp-m sizes.nqp SNAPSHOT_FILE. It keeps three
# objects of MixBase and three of the mixin type MixBase+{Extra} (the type the
# mixin makes, taken from the type object, so that no object is reblessed) and
# writes a heap snapshot; heap-snapshot-sizes.py prints the sizes it records.
# run.sh also makes a one-process form of this file (the class's source in
# front, this file without its first statement).
use MixOne;
role Extra { has $!extra; }
sub MAIN(*@ARGS) {
    my str $snapshot_path := @ARGS[1];
    my $mixin_type := MixBase.HOW.mixin(MixBase, Extra);
    my @kept;
    my int $object_index := 0;
    while $object_index < 3 {
        nqp::push(@kept, MixBase.new.fill);
        nqp::push(@kept, nqp::create($mixin_type));
        $object_index++;
    }
    nqp::mvmstartprofile(nqp::hash('kind', 'heap', 'path', $snapshot_path));
    nqp::force_gc();
    nqp::mvmendprofile();
    say('wrote a heap snapshot with ' ~ nqp::elems(@kept) ~ ' objects; the mixin type is ' ~ $mixin_type.HOW.name($mixin_type));
}
