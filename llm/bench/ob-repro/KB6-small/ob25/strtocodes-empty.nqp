# OB25: nqp::strtocodes of an empty string, in each normalization form.
# MVM_unicode_string_to_codepoints asks MVM_malloc for num_graphs * 4 bytes,
# 0 for "", before it looks at the string. On mimalloc (kb5-zz, kb5-c4) and
# on the C library of an AddressSanitizer build (kb5-a4, kb5-az) malloc(0)
# returns a block, so every line prints "returned; elems 0". Under
# force-null.gdb, where the zero-byte request returns NULL as C allows, the
# first call panics.
sub u32_array_type() {
    my $t := nqp::newtype(nqp::null(), "VMArray"); my $e := nqp::newtype(nqp::null(), "P6int");
    nqp::composetype($e, nqp::hash("integer", nqp::hash("bits", 32, "unsigned", 1)));
    nqp::composetype($t, nqp::hash("array", nqp::hash("type", $e)));
    $t
}
my $t := u32_array_type();
for <NFC NFD NFKC NFKD> -> $form_name {
    my $form := $form_name eq 'NFC' ?? nqp::const::NORMALIZE_NFC
             !! $form_name eq 'NFD' ?? nqp::const::NORMALIZE_NFD
             !! $form_name eq 'NFKC' ?? nqp::const::NORMALIZE_NFKC
             !! nqp::const::NORMALIZE_NFKD;
    my $out := nqp::create($t); nqp::push_i($out, 10);
    my $r := 'returned';
    try { nqp::strtocodes("", $form, $out); CATCH { $r := 'DIED ' ~ nqp::getmessage($!) } }
    say("strtocodes of \"\" $form_name: $r; elems " ~ nqp::elems($out));
}
