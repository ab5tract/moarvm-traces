# P6O-X1: mk_storage_spec (P6opaque.c 715-729) adds CAN_BOX_INT once for the
# int box target and once more for the uint one. can_box is a set of bits
# (6model.h 98-100: INT 1, NUM 2, STR 4): a type with both reads as one that
# boxes a num, and not an int; with a num box target too, as one that boxes
# a str. Asked through the three syscalls that read the bits
# (disp/syscall.c 876-913), per type.
class P6OOnlyInt     { has int $!i is box_target; }
class P6OOnlyUint    { has uint $!u is box_target; }
class P6OIntUint     { has int $!i is box_target; has uint $!u is box_target; }
class P6OIntUintNum  { has int $!i is box_target; has uint $!u is box_target; has num $!n is box_target; }
for (P6OOnlyInt, P6OOnlyUint, P6OIntUint, P6OIntUintNum) -> $type {
    my $object := nqp::create($type);
    say($type.HOW.name($type) ~ ': can-unbox-to-int ' ~ nqp::syscall('can-unbox-to-int', $object)
        ~ ', can-unbox-to-num ' ~ nqp::syscall('can-unbox-to-num', $object)
        ~ ', can-unbox-to-str ' ~ nqp::syscall('can-unbox-to-str', $object));
}
say('end');
