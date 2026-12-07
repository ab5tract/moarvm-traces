sub outcome(&code) {
    my $result;
    try { $result := code(); CATCH { $result := 'DIED ' ~ nqp::getmessage($!) } }
    $result
}
sub spec_of($type) {
    'prim=' ~ nqp::objprimspec($type) ~ ' bits=' ~ nqp::objprimbits($type) ~ ' unsigned=' ~ nqp::objprimunsigned($type)
}
sub int_type() { nqp::newtype(nqp::null(), 'P6int') }
sub num_type() { nqp::newtype(nqp::null(), 'P6num') }
sub compose_int($type, %info) { outcome({ nqp::composetype($type, nqp::hash('integer', %info)); 'ok' }) }
# 1. element type of an array, never composed, then composed to 8 bits
my $element_type := int_type();
my $array_type := nqp::newtype(nqp::null(), 'VMArray');
nqp::composetype($array_type, nqp::hash('array', nqp::hash('type', $element_type)));
say("1 elem then compose 8: " ~ compose_int($element_type, nqp::hash('bits', 8)) ~ " / " ~ spec_of($element_type));
say("1b elem then compose 64 unsigned 0: " ~ compose_int($element_type, nqp::hash('bits', 64, 'unsigned', 0)) ~ " / " ~ spec_of($element_type));
# 2. composed int8, recompose integer without bits (C2 kept means 64)
my $byte_type := int_type();
say("2a: " ~ compose_int($byte_type, nqp::hash('bits', 8)));
say("2b no bits: " ~ compose_int($byte_type, nqp::hash()) ~ " / " ~ spec_of($byte_type));
say("2c unsigned 7: " ~ compose_int($byte_type, nqp::hash('bits', 8, 'unsigned', 7)) ~ " / " ~ spec_of($byte_type));
# 3. unsigned normalised on a fresh type
my $u_type := int_type();
say("3 unsigned 256: " ~ compose_int($u_type, nqp::hash('bits', 16, 'unsigned', 256)) ~ " / " ~ spec_of($u_type));
say("3b same again with unsigned 1: " ~ compose_int($u_type, nqp::hash('bits', 16, 'unsigned', 1)));
# 4. C type codes
my $long_type := int_type();
say("4 long code: " ~ compose_int($long_type, nqp::hash('bits', nqp::const::C_TYPE_LONG)) ~ " / " ~ spec_of($long_type));
my $ld_type := num_type();
say("4b longdouble: " ~ outcome({ nqp::composetype($ld_type, nqp::hash('float', nqp::hash('bits', nqp::const::C_TYPE_LONGDOUBLE))); 'ok' }) ~ " / " ~ spec_of($ld_type));
say("4c num then 64: " ~ outcome({ nqp::composetype($ld_type, nqp::hash('float', nqp::hash('bits', 64))); 'ok' }));
# 5. a string unsigned value
my $s_type := int_type();
say("5 unsigned str: " ~ compose_int($s_type, nqp::hash('bits', 32, 'unsigned', 'abc')) ~ " / " ~ spec_of($s_type));
say("5b then 32: " ~ compose_int($s_type, nqp::hash('bits', 32)) ~ " / " ~ spec_of($s_type));
# 6. allocated before compose, compose to same / other
my $used_type := int_type();
my $box := nqp::box_i(5, $used_type);
say("6a same: " ~ compose_int($used_type, nqp::hash('bits', 64)));
say("6b other: " ~ compose_int($used_type, nqp::hash('bits', 32)));
# 7. compose without the integer key on a used type
say("7 no key: " ~ outcome({ nqp::composetype($used_type, nqp::hash('attribute', nqp::list())); 'ok' }));
# 8. array: used, first compose to object then to int
my $a_type := nqp::newtype(nqp::null(), 'VMArray');
my $an_array := nqp::create($a_type);
my $obj_type := nqp::newtype(nqp::null(), 'P6opaque');
say("8a obj: " ~ outcome({ nqp::composetype($a_type, nqp::hash('array', nqp::hash('type', $obj_type))); 'ok' }));
say("8b int: " ~ outcome({ nqp::composetype($a_type, nqp::hash('array', nqp::hash('type', $byte_type))); 'ok' }));
my $a2 := nqp::newtype(nqp::null(), 'VMArray');
nqp::create($a2);
say("8c used then int8: " ~ outcome({ nqp::composetype($a2, nqp::hash('array', nqp::hash('type', $byte_type))); 'ok' }));
my $sub_type := int_type();
nqp::composetype($sub_type, nqp::hash('integer', nqp::hash('bits', 4)));
say("8d used then int4: " ~ outcome({ nqp::composetype($a2, nqp::hash('array', nqp::hash('type', $sub_type))); 'ok' }));
# 9. huge bits
my $h_type := int_type();
say("9 bits 2**40+8: " ~ compose_int($h_type, nqp::hash('bits', 1099511627784)) ~ " / " ~ spec_of($h_type));
say("9b bits -1: " ~ compose_int($h_type, nqp::hash('bits', -1)) ~ " / " ~ spec_of($h_type));
