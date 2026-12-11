# P6O-X7: the box_n and unbox_n/decont_n arms of P6opaque's specialiser
# hook (P6opaque.c 2377-2408, 2566-2593) ignore the width of the P6num box
# target: box_n becomes an 8-byte sp_bind_n, unbox_n an 8-byte sp_p6oget_n,
# where the getattr_n/bindattr_n arms require bits == 64 (2143, 2271). A
# num32 box target: the specialised box stores a double where P6num's
# get_num reads a float, the specialised unbox reads a float and the 4
# bytes after it as a double. P6ONum64Box is the control. The subs use the
# classes as constants, so that the specialiser knows the type.
class P6ONum32Box { has num32 $!v is box_target; }
class P6ONum64Box { has num64 $!v is box_target; }
sub box_loop_32() { my $last; my int $i := 0; while $i < 100000 { $last := nqp::box_n(1.5, P6ONum32Box); $i++ }; $last }
sub box_loop_64() { my $last; my int $i := 0; while $i < 100000 { $last := nqp::box_n(1.5, P6ONum64Box); $i++ }; $last }
sub unbox_loop($obj) { my num $read; my int $i := 0; while $i < 100000 { $read := nqp::unbox_n($obj); $i++ }; $read }
say('P6ONum64Box: box_n 1.5 in a loop, then getattr_n: ' ~ nqp::getattr_n(box_loop_64(), P6ONum64Box, '$!v'));
say('P6ONum32Box: box_n 1.5 in a loop, then getattr_n: ' ~ nqp::getattr_n(box_loop_32(), P6ONum32Box, '$!v'));
for (P6ONum64Box, P6ONum32Box) -> $t {
  my $plain := nqp::create($t);
  nqp::bindattr_n($plain, $t, '$!v', 2.5);
  say($t.HOW.name($t) ~ ': bindattr_n 2.5, then unbox_n in a loop: ' ~ unbox_loop($plain));
}
