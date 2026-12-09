# Review probe, finding (5): what nqp::coerce_us gives for -1 in each form.
my int  $i := -1;
my uint $u := nqp::sub_i(0, 1);
say('literal -1:            ' ~ nqp::coerce_us(-1));
say('int variable -1:       ' ~ nqp::coerce_us($i));
say('uint variable 2**64-1: ' ~ nqp::coerce_us($u));
say('uint 2**63:            ' ~ nqp::coerce_us(nqp::bitshiftl_i(1, 63)));
