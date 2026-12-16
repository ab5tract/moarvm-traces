# P6opaque cost kinds (plan traces/llm/plans/2026-12-11-zig-p6opaque-repr.md,
# Task 7 Step 2, the cost row; spec 4.1): the kinds the P6 family's
# tools/bench/repr/p6-box-bench.nqp does not have. Its attr_<t>_bind and
# attr_<t>_read kinds (one P6opaque object with an attribute of each native
# width) are run from that program as they are.
#
# One line per kind, "<kind> <seconds>": wall time from nqp::time around the
# kind's loops only. As in p6-box-bench.nqp, the iterations run in a routine
# called once per 1,000 iterations (so that with the specialiser the routine
# is specialised on its argument types), and each kind checks what it did
# and dies if it is wrong.
#
#   attr_o_bind     bind an object attribute (bindattr_o) of a class of
#                   four attributes, the object one third
#   attr_o_read     read it (getattr_o)
#   autoviv_type    create an object and read an unbound attribute whose
#                   auto-viv value is a type object (bound as it is)
#   autoviv_obj     the same with a concrete auto-viv value, a P6opaque
#                   object of two attributes (each read binds a clone)
#   alloc           create an object of the four-attribute class and bind
#                   its object and int attributes; only the last object is
#                   kept, so every other dies young (run it on a build with
#                   a small nursery, -Dnursery-size=524288, for
#                   "short-lived allocation on a small nursery")
#
# Usage: nqp-m p6opaque-bench.nqp [KIND...]     (no KIND: all of them)

sub seconds_since(int $start_ns) {
    nqp::div_n(nqp::coerce_in(nqp::sub_i(nqp::time(), $start_ns)), 1000000000.0)
}
sub report(str $kind, $seconds) {
    say($kind ~ ' ' ~ nqp::sprintf('%.4f', [$seconds]));
}

my int $chunk := 1000;

my $int_type := nqp::newtype(nqp::null(), 'P6int');
nqp::composetype($int_type, nqp::hash('integer', nqp::hash('bits', 64)));
my $num_type := nqp::newtype(nqp::null(), 'P6num');
nqp::composetype($num_type, nqp::hash('float', nqp::hash('bits', 64)));
my $str_type := nqp::newtype(nqp::null(), 'P6str');
nqp::composetype($str_type, nqp::hash());

my $four_class := nqp::newtype(nqp::null(), 'P6opaque');
nqp::composetype($four_class, nqp::hash('attribute', nqp::list(nqp::list($four_class, nqp::list(
    nqp::hash('name', '$!i', 'type', $int_type),
    nqp::hash('name', '$!n', 'type', $num_type),
    nqp::hash('name', '$!o'),
    nqp::hash('name', '$!s', 'type', $str_type),
), nqp::list()))));

my $template_class := nqp::newtype(nqp::null(), 'P6opaque');
nqp::composetype($template_class, nqp::hash('attribute', nqp::list(nqp::list($template_class, nqp::list(
    nqp::hash('name', '$!a'), nqp::hash('name', '$!b', 'type', $int_type)), nqp::list()))));
my $template := nqp::create($template_class);
nqp::bindattr($template, $template_class, '$!a', $template_class);
nqp::bindattr_i($template, $template_class, '$!b', 7);
my $type_value := nqp::newtype(nqp::null(), 'P6opaque');
nqp::composetype($type_value, nqp::hash('attribute', nqp::list(nqp::list($type_value, nqp::list(), nqp::list()))));

my $viv_class := nqp::newtype(nqp::null(), 'P6opaque');
nqp::composetype($viv_class, nqp::hash('attribute', nqp::list(nqp::list($viv_class, nqp::list(
    nqp::hash('name', '$!t', 'auto_viv_container', $type_value),
    nqp::hash('name', '$!c', 'auto_viv_container', $template),
), nqp::list()))));

sub attr_o_bind_chunk($object, $class, $value, int $iterations) {
    my int $index := 0;
    while $index < $iterations {
        nqp::bindattr($object, $class, '$!o', $value);
        $index++;
    }
}
sub attr_o_read_chunk($object, $class, int $iterations) {
    my int $sum := 0;
    my int $index := 0;
    while $index < $iterations {
        $sum := $sum + nqp::isconcrete(nqp::getattr($object, $class, '$!o'));
        $index++;
    }
    $sum
}
sub autoviv_type_chunk($class, $expected, int $iterations) {
    my int $sum := 0;
    my int $index := 0;
    while $index < $iterations {
        my $object := nqp::create($class);
        $sum := $sum + nqp::eqaddr(nqp::getattr($object, $class, '$!t'), $expected);
        $index++;
    }
    $sum
}
sub autoviv_obj_chunk($class, $template_type, int $iterations) {
    my int $sum := 0;
    my int $index := 0;
    while $index < $iterations {
        my $object := nqp::create($class);
        $sum := $sum + nqp::getattr_i(nqp::getattr($object, $class, '$!c'), $template_type, '$!b');
        $index++;
    }
    $sum
}
sub alloc_chunk($class, $value, int $first, int $past_last) {
    my $object;
    my int $index := $first;
    while $index < $past_last {
        $object := nqp::create($class);
        nqp::bindattr($object, $class, '$!o', $value);
        nqp::bindattr_i($object, $class, '$!i', $index);
        $index++;
    }
    $object
}

sub run_kind(str $kind, int $count) {
    my int $start_ns := nqp::time();
    my int $done := 0;
    my $seconds;
    if $kind eq 'attr_o_bind' {
        my $object := nqp::create($four_class);
        while $done < $count { attr_o_bind_chunk($object, $four_class, $template, $chunk); $done := $done + $chunk }
        $seconds := seconds_since($start_ns);
        nqp::die("attr_o_bind: wrong value") unless nqp::eqaddr(nqp::getattr($object, $four_class, '$!o'), $template);
    }
    elsif $kind eq 'attr_o_read' {
        my $object := nqp::create($four_class);
        nqp::bindattr($object, $four_class, '$!o', $template);
        my int $sum := 0;
        while $done < $count { $sum := $sum + attr_o_read_chunk($object, $four_class, $chunk); $done := $done + $chunk }
        $seconds := seconds_since($start_ns);
        nqp::die("attr_o_read: sum $sum, not $count") unless $sum == $count;
    }
    elsif $kind eq 'autoviv_type' {
        my int $sum := 0;
        while $done < $count { $sum := $sum + autoviv_type_chunk($viv_class, $type_value, $chunk); $done := $done + $chunk }
        $seconds := seconds_since($start_ns);
        nqp::die("autoviv_type: sum $sum, not $count") unless $sum == $count;
    }
    elsif $kind eq 'autoviv_obj' {
        my int $sum := 0;
        while $done < $count { $sum := $sum + autoviv_obj_chunk($viv_class, $template_class, $chunk); $done := $done + $chunk }
        $seconds := seconds_since($start_ns);
        nqp::die("autoviv_obj: sum $sum, not " ~ 7 * $count) unless $sum == 7 * $count;
    }
    elsif $kind eq 'alloc' {
        my $last;
        while $done < $count { $last := alloc_chunk($four_class, $template, $done, $done + $chunk); $done := $done + $chunk }
        $seconds := seconds_since($start_ns);
        nqp::die("alloc: last int wrong") unless nqp::getattr_i($last, $four_class, '$!i') == $count - 1;
    }
    else {
        nqp::die("p6opaque-bench.nqp: no kind $kind");
    }
    $seconds
}

# Name, then the iteration count (a multiple of 1,000).
my @kinds := nqp::list(
    'attr_o_bind', 60000000, 'attr_o_read', 60000000,
    'autoviv_type', 60000000, 'autoviv_obj', 28000000, 'alloc', 40000000,
);

sub MAIN(*@ARGS) {
    my %wanted;
    my int $is_program_name := 1;
    my int $wanted_count := 0;
    for @ARGS -> $argument {
        if $is_program_name { $is_program_name := 0 }
        else { %wanted{$argument} := 1; $wanted_count++ }
    }
    my int $kind_index := 0;
    my int $ran := 0;
    while $kind_index < nqp::elems(@kinds) {
        my str $kind := @kinds[$kind_index];
        if !$wanted_count || nqp::existskey(%wanted, $kind) {
            report($kind, run_kind($kind, @kinds[$kind_index + 1]));
            $ran++;
        }
        $kind_index := $kind_index + 2;
    }
    nqp::die("p6opaque-bench.nqp: no kind of that name (kinds: attr_o_bind attr_o_read autoviv_type autoviv_obj alloc)") unless $ran;
}
