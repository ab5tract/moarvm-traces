# P6O-X11-box, -copy_to, -delegates, -get_boxed_ref, -change_type: X11, a
# P6opaque function that reads st->REPR_data with no NULL check, reached
# with the only P6opaque that has none, the type object of an uncomposed
# type (nqp::newtype without composetype; a concrete object needs allocate,
# which refuses an uncomposed type, P6opaque.c 94-96). P6O_CASE names the
# op; each runs in a try and prints what it returned or threw:
#   unbox_i unbox_n unbox_s unbox_u box_i   the box functions (554-695)
#   clone                                   copy_to (117-123)
#   elems push atkey                        the delegates (1812-1964)
#   bigint                                  get_boxed_ref (684-695), through
#                                           tostr_I's get_bigint_body
#   rebless rebless-uncomposed-mixin        change_type (1740-1764): a
#                                           composed object to the type
#                                           object, and to an uncomposed
#                                           mixin type
class P6OHandMadeHOW { }
my $type := nqp::newtype(P6OHandMadeHOW, 'P6opaque');
my $which := nqp::atkey(nqp::getenvhash(), 'P6O_CASE');
my $result := 'no result';
try {
    if    $which eq 'unbox_i'  { $result := nqp::unbox_i($type) }
    elsif $which eq 'unbox_n'  { $result := nqp::unbox_n($type) }
    elsif $which eq 'unbox_s'  { $result := nqp::unbox_s($type) }
    elsif $which eq 'unbox_u'  { $result := nqp::unbox_u($type) }
    elsif $which eq 'box_i'    { $result := nqp::box_i(5, $type) }
    elsif $which eq 'clone'    { $result := nqp::clone($type); $result := nqp::isconcrete($result) ?? 'a concrete clone' !! 'the type object' }
    elsif $which eq 'elems'    { $result := nqp::elems($type) }
    elsif $which eq 'push'     { nqp::push($type, 1); $result := 'pushed' }
    elsif $which eq 'atkey'    { $result := nqp::atkey($type, 'k') }
    elsif $which eq 'bigint'   { $result := nqp::tostr_I($type) }
    elsif $which eq 'rebless'  { my $c := nqp::newtype(P6OHandMadeHOW, 'P6opaque'); nqp::composetype($c, nqp::hash('attribute', nqp::list())); nqp::rebless(nqp::create($c), $type); $result := 'reblessed' }
    elsif $which eq 'rebless-uncomposed-mixin' { my $c := nqp::newtype(P6OHandMadeHOW, 'P6opaque'); nqp::composetype($c, nqp::hash('attribute', nqp::list())); nqp::rebless(nqp::create($c), nqp::newmixintype(P6OHandMadeHOW, 'P6opaque')); $result := 'reblessed' }
    elsif $which eq 'getattrref' { $result := nqp::getattr($type, $type, '$!x') }
    $result := 'returned ' ~ $result;
    CATCH { $result := 'caught: ' ~ nqp::getmessage($!) }
}
say($which ~ ': ' ~ $result);
say('end');
