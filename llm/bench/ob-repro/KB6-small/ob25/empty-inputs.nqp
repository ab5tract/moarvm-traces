# OB25, widened: string, encoding and array operations on empty inputs, for
# zero-size-census.py (which records every zero-byte request and where it
# came from). Each step prints one line, so the census can be read beside
# the program's progress.
sub u8_array_type() {
    my $t := nqp::newtype(nqp::null(), "VMArray"); my $e := nqp::newtype(nqp::null(), "P6int");
    nqp::composetype($e, nqp::hash("integer", nqp::hash("bits", 8, "unsigned", 1)));
    nqp::composetype($t, nqp::hash("array", nqp::hash("type", $e)));
    $t
}
sub u32_array_type() {
    my $t := nqp::newtype(nqp::null(), "VMArray"); my $e := nqp::newtype(nqp::null(), "P6int");
    nqp::composetype($e, nqp::hash("integer", nqp::hash("bits", 32, "unsigned", 1)));
    nqp::composetype($t, nqp::hash("array", nqp::hash("type", $e)));
    $t
}
my $buf_type := u8_array_type();
my $codes_type := u32_array_type();
sub step($name, $code) {
    my $r := 'returned';
    try { $code(); CATCH { $r := 'DIED ' ~ nqp::getmessage($!) } }
    say("STEP $name: $r");
}
for <utf8 utf8-c8 utf16 utf16le utf16be ascii iso-8859-1 windows-1252 windows-1251 windows-932 gb2312 gb18030> -> $encoding {
    step("encode \"\" $encoding", { nqp::encode("", $encoding, nqp::create($buf_type)) });
    step("decode empty $encoding", { nqp::decode(nqp::create($buf_type), $encoding) });
}
step("strtocodes \"\" NFC", { nqp::strtocodes("", nqp::const::NORMALIZE_NFC, nqp::create($codes_type)) });
step("normalizecodes empty", { nqp::normalizecodes(nqp::create($codes_type), nqp::const::NORMALIZE_NFD, nqp::create($codes_type)) });
step("strfromcodes empty", { nqp::strfromcodes(nqp::create($codes_type)) });
step("join of none", { nqp::join(",", nqp::list_s()) });
step("join of empties", { nqp::join("", nqp::list_s("", "")) });
step("x 0", { nqp::x("abc", 0) });
step("x of \"\"", { nqp::x("", 5) });
step("flip \"\"", { nqp::flip("") });
step("lc uc fc tc \"\"", { nqp::lc(""); nqp::uc(""); nqp::fc(""); nqp::tc("") });
step("substr to 0", { nqp::substr("abc", 1, 0) });
step("concat of empties", { nqp::concat("", "") });
step("split", { nqp::split(",", "") });
step("indexingoptimized", { nqp::indexingoptimized("") });
step("chr ord", { nqp::chars(nqp::chr(65)) });
step("sprintf", { nqp::sprintf("", []) });
step("coerce num", { nqp::numify("") });
step("setelems 0", { my $a := nqp::create($codes_type); nqp::setelems($a, 0); nqp::push_i($a, 1); nqp::setelems($a, 0) });
step("list_s splice", { my $a := nqp::list_s(); nqp::splice($a, nqp::list_s(), 0, 0) });
step("slice", { nqp::slice(nqp::list(1), 0, -1) });
step("hash", { my %h; nqp::elems(%h) });
step("capture of none", { nqp::elems(nqp::list()) });
step("unicmp", { nqp::unicmp_s("", "", 85, 0, 0) });
step("codes", { nqp::codes("") });
step("eqat", { nqp::eqat("", "", 0) });
step("index", { nqp::index("", "", 0) });
step("radix", { nqp::radix(10, "", 0, 0) });
