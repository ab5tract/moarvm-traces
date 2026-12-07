# KB2, OB40: objects with attributes of the two native types are made, then
# KBWidthB.moarvm is loaded, whose repossession stores the widths its
# compilation saw.
use KBWidthA;
my $ints := KBInts.new.fill;
my $nums := KBNums.new.fill;
my $box  := nqp::box_i(7, kb_int);
say('widths before: int ' ~ nqp::objprimbits(kb_int) ~ ', num ' ~ nqp::objprimbits(kb_num));
say('before: ' ~ $ints.show ~ ' obj=' ~ $ints.obj ~ '; ' ~ $nums.show ~ ' obj=' ~ $nums.obj ~ '; box=' ~ nqp::unbox_i($box));
nqp::loadbytecode('KBWidthB.moarvm');
say('widths after:  int ' ~ nqp::objprimbits(kb_int) ~ ', num ' ~ nqp::objprimbits(kb_num));
say('after:  ' ~ $ints.show ~ '; ' ~ $nums.show ~ '; box=' ~ nqp::unbox_i($box));
say('a new object:  ' ~ KBInts.new.fill.show ~ '; ' ~ KBNums.new.fill.show);
# The object attribute lies behind the native ones: a bind of the last
# native attribute at a wider width writes over its first bytes.
nqp::bindattr_i($ints, KBInts, '$!d', -1);
nqp::bindattr_n($nums, KBNums, '$!y', 2.5e0);
say('after a bind of the last native attribute: ints obj=' ~ $ints.obj);
say('after a bind of the last native attribute: nums obj=' ~ $nums.obj);
nqp::force_gc();
say('survived gc');
