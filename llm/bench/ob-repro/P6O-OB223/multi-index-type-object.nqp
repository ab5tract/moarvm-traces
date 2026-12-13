# P6O-OB223: the positional functions that take more than one index, on a
# type object. atposnd_*, atpos2d_*, atpos3d_*, bindposnd_*, bindpos2d_* and
# bindpos3d_* (interp.c) call MVM_repr_at_pos_multidim_*, _2d_*, _3d_* and
# the three bind forms (reprconv.c), whose helpers pass OBJECT_BODY of the
# object to the REPR's at_pos_multidim or bind_pos_multidim with no look at
# whether it is concrete; a read or a write through a multi-dimensional
# reference (decont_*, assign_*; NativeRef.c) calls the same functions. A
# type object has no body (it is sizeof(MVMObject), 24 bytes): VMArray's
# functions read the element count, the start and the slots pointer from
# the memory after it, MultiDimArray's the dimensions and the slots
# pointer. The one-index functions refuse a type object ("atpos_i requires
# a concrete object (got a ... type object instead)", OB23).
# P6O_OP: the op, by the name of the interpreter's op (atposnd_i ...
# bindpos3d_o; the _o forms are nqp's atposnd, bindposnd and so on), or
#   read_i, read_u, read_n, read_s     decont_* of a multidimref_* reference
#   write_i, write_u, write_n, write_s assign_* to one
#   all                                (P6O_ARRAY=concrete) every op
# P6O_ARRAY:
#   vmarray   the type object of a new VMArray type of the op's kind of
#             element (one index in a list of indices; the two- and
#             three-index ops are given 0, 0 and 0, 0, 0)
#   multidim  the type object of a new MultiDimArray type of the op's kind
#             of element, of three dimensions for a three-index op and of
#             two for the others
#   concrete  control: for each REPR and each pair of a storing and a
#             reading op, an array that exists; the store, then the read
# P6O_ROUNDS (with a type object): the op that many times in one process,
# each time in a handler; the distinct outcomes are counted. With 1000 the
# block of the op is hot and the specialiser has had it (the settings of
# run.sh: MVM_SPESH_BLOCKING=1). The ops have no JIT form.
# Each type object is made at run time with a list of integers allocated
# right after it, so that what lies after it is known.
class P6ORefHOW { }
class P6OArrayHOW { }
class P6OElement { }
sub make_ref_type($element_type) {
    my $ref_type := nqp::newtype(P6ORefHOW, 'NativeRef');
    nqp::composetype($ref_type, nqp::hash('nativeref', nqp::hash('type', $element_type, 'refkind', 'multidim')));
    nqp::setcontspec($ref_type, 'native_ref', nqp::null());
    $ref_type
}
nqp::sethllconfig('nqp', nqp::hash(
    'int_multidim_ref', make_ref_type(int), 'uint_multidim_ref', make_ref_type(uint64),
    'num_multidim_ref', make_ref_type(num), 'str_multidim_ref', make_ref_type(str)));
my $requested_op := nqp::atkey(nqp::getenvhash(), 'P6O_OP');
my $requested_array := nqp::atkey(nqp::getenvhash(), 'P6O_ARRAY');
my $requested_rounds := nqp::atkey(nqp::getenvhash(), 'P6O_ROUNDS');
sub outcome($code) {
    my $result;
    try {
        $result := 'returned ' ~ $code();
        CATCH { $result := 'refused: ' ~ nqp::getmessage($!) }
    }
    $result
}
sub attempt($label, $code) {
    say($label ~ ': ' ~ outcome($code));
}
my $indices;
my $element := P6OElement.new;
my uint $unsigned_value := 4;
my %operations := nqp::hash(
    'atposnd_i', -> $array { nqp::atposnd_i($array, $indices) },
    'atposnd_u', -> $array { nqp::atposnd_u($array, $indices) },
    'atposnd_n', -> $array { nqp::atposnd_n($array, $indices) },
    'atposnd_s', -> $array { my str $found := nqp::atposnd_s($array, $indices); nqp::isnull_s($found) ?? 'a null string' !! "the string '$found'" },
    'atposnd_o', -> $array { my $found := nqp::atposnd($array, $indices); nqp::isnull($found) ?? 'a null' !! 'an object' },
    'atpos2d_i', -> $array { nqp::atpos2d_i($array, 0, 0) },
    'atpos2d_u', -> $array { nqp::atpos2d_u($array, 0, 0) },
    'atpos2d_n', -> $array { nqp::atpos2d_n($array, 0, 0) },
    'atpos2d_s', -> $array { my str $found := nqp::atpos2d_s($array, 0, 0); nqp::isnull_s($found) ?? 'a null string' !! "the string '$found'" },
    'atpos2d_o', -> $array { my $found := nqp::atpos2d($array, 0, 0); nqp::isnull($found) ?? 'a null' !! 'an object' },
    'atpos3d_i', -> $array { nqp::atpos3d_i($array, 0, 0, 0) },
    'atpos3d_u', -> $array { nqp::atpos3d_u($array, 0, 0, 0) },
    'atpos3d_n', -> $array { nqp::atpos3d_n($array, 0, 0, 0) },
    'atpos3d_s', -> $array { my str $found := nqp::atpos3d_s($array, 0, 0, 0); nqp::isnull_s($found) ?? 'a null string' !! "the string '$found'" },
    'atpos3d_o', -> $array { my $found := nqp::atpos3d($array, 0, 0, 0); nqp::isnull($found) ?? 'a null' !! 'an object' },
    'bindposnd_i', -> $array { nqp::bindposnd_i($array, $indices, 4); 'stored' },
    'bindposnd_u', -> $array { nqp::bindposnd_u($array, $indices, $unsigned_value); 'stored' },
    'bindposnd_n', -> $array { nqp::bindposnd_n($array, $indices, 4.5e0); 'stored' },
    'bindposnd_s', -> $array { nqp::bindposnd_s($array, $indices, 'four'); 'stored' },
    'bindposnd_o', -> $array { nqp::bindposnd($array, $indices, $element); 'stored' },
    'bindpos2d_i', -> $array { nqp::bindpos2d_i($array, 0, 0, 4); 'stored' },
    'bindpos2d_u', -> $array { nqp::bindpos2d_u($array, 0, 0, $unsigned_value); 'stored' },
    'bindpos2d_n', -> $array { nqp::bindpos2d_n($array, 0, 0, 4.5e0); 'stored' },
    'bindpos2d_s', -> $array { nqp::bindpos2d_s($array, 0, 0, 'four'); 'stored' },
    'bindpos2d_o', -> $array { nqp::bindpos2d($array, 0, 0, $element); 'stored' },
    'bindpos3d_i', -> $array { nqp::bindpos3d_i($array, 0, 0, 0, 4); 'stored' },
    'bindpos3d_u', -> $array { nqp::bindpos3d_u($array, 0, 0, 0, $unsigned_value); 'stored' },
    'bindpos3d_n', -> $array { nqp::bindpos3d_n($array, 0, 0, 0, 4.5e0); 'stored' },
    'bindpos3d_s', -> $array { nqp::bindpos3d_s($array, 0, 0, 0, 'four'); 'stored' },
    'bindpos3d_o', -> $array { nqp::bindpos3d($array, 0, 0, 0, $element); 'stored' },
    'read_i', -> $array { nqp::decont_i(nqp::multidimref_i($array, $indices)) },
    'read_u', -> $array { nqp::decont_u(nqp::multidimref_u($array, $indices)) },
    'read_n', -> $array { nqp::decont_n(nqp::multidimref_n($array, $indices)) },
    'read_s', -> $array { my str $found := nqp::decont_s(nqp::multidimref_s($array, $indices)); nqp::isnull_s($found) ?? 'a null string' !! "the string '$found'" },
    'write_i', -> $array { nqp::assign_i(nqp::multidimref_i($array, $indices), 4); 'stored' },
    'write_u', -> $array { nqp::assign_u(nqp::multidimref_u($array, $indices), $unsigned_value); 'stored' },
    'write_n', -> $array { nqp::assign_n(nqp::multidimref_n($array, $indices), 4.5e0); 'stored' },
    'write_s', -> $array { nqp::assign_s(nqp::multidimref_s($array, $indices), 'four'); 'stored' }
);
my @kinds := ['i', 'u', 'n', 's', 'o'];
my $after;
# The array type of an op: its REPR, its kind of element (the op's last
# letter), its dimensions; the list of indices for the ops that take one.
sub make_array_type($op_name, $array_kind) {
    my $array_type := nqp::newtype(P6OArrayHOW, $array_kind eq 'multidim' ?? 'MultiDimArray' !! 'VMArray');
    $after := nqp::list_i(7, 8, 9);
    my $kind := nqp::substr($op_name, nqp::chars($op_name) - 1);
    my $dimensions := nqp::index($op_name, '3d') >= 0 ?? 3 !! 2;
    my %array_info := nqp::hash();
    if $kind eq 'i' { %array_info<type> := int }
    elsif $kind eq 'u' { %array_info<type> := uint64 }
    elsif $kind eq 'n' { %array_info<type> := num }
    elsif $kind eq 's' { %array_info<type> := str }
    if $array_kind eq 'multidim' {
        %array_info<dimensions> := $dimensions;
        $indices := $dimensions == 3 ?? nqp::list_i(0, 0, 0) !! nqp::list_i(0, 0);
    }
    else {
        $indices := nqp::list_i(0);
    }
    nqp::composetype($array_type, nqp::hash('array', %array_info));
    $array_type
}
sub describe_after() {
    nqp::elems($after) ~ ' (' ~ nqp::atpos_i($after, 0) ~ ' ' ~ nqp::atpos_i($after, 1) ~ ' ' ~ nqp::atpos_i($after, 2) ~ ')'
}
if $requested_array eq 'concrete' {
    for ['vmarray', 'multidim'] -> $array_kind {
        my @pairs;
        for ['nd', '2d', '3d'] -> $family {
            for @kinds -> $kind { nqp::push(@pairs, ['bindpos' ~ $family ~ '_' ~ $kind, 'atpos' ~ $family ~ '_' ~ $kind]) }
        }
        for ['i', 'u', 'n', 's'] -> $kind { nqp::push(@pairs, ['write_' ~ $kind, 'read_' ~ $kind]) }
        for @pairs -> @pair {
            my $array := nqp::create(make_array_type(@pair[0], $array_kind));
            if $array_kind eq 'multidim' {
                nqp::setdimensions($array, nqp::elems($indices) == 3 ?? nqp::list_i(2, 2, 2) !! nqp::list_i(2, 2));
            }
            for @pair -> $op_name {
                attempt($op_name ~ ', ' ~ $array_kind, { %operations{$op_name}($array) });
            }
        }
    }
}
else {
    my $type_object := make_array_type($requested_op, $requested_array);
    if $requested_rounds {
        my $operation := %operations{$requested_op};
        my %count_of_outcome;
        my @outcomes;
        my $round := 0;
        while $round < $requested_rounds {
            my $result := outcome({ $operation($type_object) });
            if nqp::existskey(%count_of_outcome, $result) {
                %count_of_outcome{$result} := %count_of_outcome{$result} + 1;
            }
            else {
                %count_of_outcome{$result} := 1;
                nqp::push(@outcomes, $result);
            }
            $round := $round + 1;
        }
        for @outcomes -> $result {
            say($requested_op ~ ', ' ~ $requested_array ~ ' type object, ' ~ %count_of_outcome{$result} ~ ' times: ' ~ $result);
        }
    }
    else {
        attempt($requested_op ~ ', ' ~ $requested_array ~ ' type object', { %operations{$requested_op}($type_object) });
    }
    attempt('the list after the type object', { describe_after() });
    nqp::force_gc(); nqp::force_gc();
    say('after two collections: ' ~ describe_after());
}
say('end');
