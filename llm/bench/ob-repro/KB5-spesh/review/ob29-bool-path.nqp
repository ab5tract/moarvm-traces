# Review probe (KB5 Step 0 review), OB29: the proposal says (2.1, by reading)
# that the boolification arm (try_eliminate_bool_unbool_pair) has the same
# defect: 256 boxed into an int8 and boolified gives True. That arm is entered
# only from hllbool (optimize.c post_inline_visit_bb), not from box_i. This
# probe boxes 256 into an int8 type whose boolification unboxes the int, and
# boolifies the box, hot, in an `if` and with istrue.
my $int8_type := nqp::newtype(nqp::null(), 'P6int');
nqp::composetype($int8_type, nqp::hash('integer', nqp::hash('bits', 8)));
nqp::setboolspec($int8_type, 1, nqp::null());   # MVM_BOOL_MODE_UNBOX_INT
sub truth_of_box(int $value, $type) { nqp::box_i($value, $type) ?? 1 !! 0 }
sub truth_of_istrue(int $value, $type) { nqp::istrue(nqp::box_i($value, $type)) }
my int $first_if := truth_of_box(256, $int8_type);
my int $first_istrue := truth_of_istrue(256, $int8_type);
my int $iteration := 0;
while $iteration < 200000 {
    truth_of_box(256, $int8_type);
    truth_of_istrue(256, $int8_type);
    $iteration++;
}
say("int8 box of 256 in an if: first $first_if, after 200000 calls " ~ truth_of_box(256, $int8_type)
    ~ "; istrue: first $first_istrue, after " ~ truth_of_istrue(256, $int8_type));
