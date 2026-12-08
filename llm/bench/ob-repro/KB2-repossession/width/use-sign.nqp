# KB2, OB40: the signedness of a P6int type. A box of -1 of KBWidthA's
# integer type is made while the type is signed, then KBWidthB.moarvm is
# loaded, whose repossession stores the signedness its compilation saw. The
# load is tried, so that what the type is afterwards shows.
use KBWidthA;
my $box := nqp::box_i(-1, kb_int);
say('before: width ' ~ nqp::objprimbits(kb_int) ~ ', unsigned ' ~ nqp::objprimunsigned(kb_int) ~ ', box=' ~ nqp::unbox_i($box));
try {
    nqp::loadbytecode('KBWidthB.moarvm');
    say('loaded without an exception');
    CATCH { say('refused: ' ~ ~$!); }
}
say('after:  width ' ~ nqp::objprimbits(kb_int) ~ ', unsigned ' ~ nqp::objprimunsigned(kb_int) ~ ', box=' ~ nqp::unbox_i($box));
say('a new box: ' ~ nqp::unbox_i(nqp::box_i(-1, kb_int)));
nqp::force_gc();
say('survived gc');
