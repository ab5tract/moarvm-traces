# OB78 review, OB81's state: KBWidthA's P6int STable (kb_int) is stubbed
# with a size by the demand of KBInts and its row is refused (row-start
# damage); then KBWidthB, which repossesses kb_int and kb_num at another
# int width, is loaded; then kb_int is used.
use KBWidthA;
try {
    say('ints: ' ~ KBInts.new.fill.show);
    CATCH { say('ints: caught: ' ~ nqp::substr(~$!, 0, 100)); }
}
try {
    nqp::loadbytecode('KBWidthB.moarvm');
    say('B loaded');
    CATCH { say('B: caught: ' ~ nqp::substr(~$!, 0, 140)); }
}
try {
    say('kb_int bits: ' ~ nqp::objprimbits(kb_int));
    say('box: ' ~ nqp::unbox_i(nqp::box_i(7, kb_int)));
    CATCH { say('kb_int: caught: ' ~ nqp::substr(~$!, 0, 140)); }
}
try {
    say('ints again: ' ~ KBInts.new.fill.show);
    CATCH { say('ints again: caught: ' ~ nqp::substr(~$!, 0, 140)); }
}
nqp::force_gc();
say('done');
