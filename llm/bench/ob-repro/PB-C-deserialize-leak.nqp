# PB-C (ported-bugs interlude, area C; cfix-open-bugs.md OB36): P6int's and
# P6num's deserialize_repr_data allocate the REPR data and then read; a read
# that throws ("Read past end of serialization data buffer") leaves the block
# referenced by nothing.
#
# This program makes that read throw LOADS times, and PB-C-run.sh measures
# what the process keeps, from the allocator's own statistics. Per REPR, two
# crafted blobs of a context that holds one type:
#   in      the STable data ends inside the REPR data (P6int: after the
#           width, so the read of `unsigned` throws; P6num: before the width),
#           that is after the allocation;
#   before  the STable data ends one byte earlier still, inside the fields
#           every STable has, so the same throw comes before
#           deserialize_repr_data is called.
# Both fail through the same function and differ only in whether the REPR data
# had been allocated. (A failing load keeps other memory whichever way it
# fails; that is not this area's leak, and is why the two are compared.)
#
# Run: nqp-m PB-C-deserialize-leak.nqp LOADS P6int|P6num in|before
# It prints what one load of each blob says and then does LOADS loads of the
# chosen one. PB-C-run.sh runs it four times with MIMALLOC_SHOW_STATS=1 and
# prints, per REPR, the bytes that stay allocated per load of `in` over
# `before`, and the verdict.

sub outcome(&code) {
    my $result;
    try { $result := code(); CATCH { $result := 'DIED ' ~ nqp::getmessage($!) } }
    $result
}
my $byte_type := nqp::newtype(nqp::null(), 'P6int');
nqp::composetype($byte_type, nqp::hash('integer', nqp::hash('bits', 8, 'unsigned', 1)));
my $bytes_type := nqp::newtype(nqp::null(), 'VMArray');
nqp::composetype($bytes_type, nqp::hash('array', nqp::hash('type', $byte_type)));

sub read_u32($bytes, int $at) {
    nqp::atpos_i($bytes, $at) + nqp::atpos_i($bytes, $at + 1) * 256 + nqp::atpos_i($bytes, $at + 2) * 65536 + nqp::atpos_i($bytes, $at + 3) * 16777216
}
sub write_u32($bytes, int $at, int $value) {
    nqp::bindpos_i($bytes, $at, nqp::bitand_i($value, 255));
    nqp::bindpos_i($bytes, $at + 1, nqp::bitand_i(nqp::bitshiftr_i($value, 8), 255));
    nqp::bindpos_i($bytes, $at + 2, nqp::bitand_i(nqp::bitshiftr_i($value, 16), 255));
    nqp::bindpos_i($bytes, $at + 3, nqp::bitand_i(nqp::bitshiftr_i($value, 24), 255));
}
# Where the REPR data of the context's first STable (the type's: it is the
# first the writer meets) starts in $blob.
sub repr_data_start($blob) {
    read_u32($blob, 20) + read_u32($blob, read_u32($blob, 12) + 8)
}
# A copy of $blob whose STable data ends at $end_at: the bytes from there to
# the objects table are left out (the rest of the type's STable and the data
# of the STables after it, which are not read before the type's fails), and
# the seven header fields that locate what follows the STable data move with
# it.
sub with_stable_data_ending_at($blob, int $end_at) {
    my int $objects_table := read_u32($blob, 24);
    my $crafted := nqp::create($bytes_type);
    my int $index := 0;
    while $index < $end_at { nqp::push_i($crafted, nqp::atpos_i($blob, $index)); $index++ }
    $index := $objects_table;
    my int $blob_size := nqp::elems($blob);
    while $index < $blob_size { nqp::push_i($crafted, nqp::atpos_i($blob, $index)); $index++ }
    for (24, 32, 36, 44, 52, 56, 64) -> $header_field {
        write_u32($crafted, $header_field, read_u32($crafted, $header_field) + $end_at - $objects_table);
    }
    $crafted
}
my str $base64_digits := 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
sub bytes_to_base64($bytes) {
    my @parts := nqp::list_s();
    my int $byte_count := nqp::elems($bytes);
    my int $index := 0;
    while $index < $byte_count {
        my int $bytes_left := $byte_count - $index;
        my int $triple := nqp::atpos_i($bytes, $index) * 65536;
        $triple := $triple + nqp::atpos_i($bytes, $index + 1) * 256 if $bytes_left > 1;
        $triple := $triple + nqp::atpos_i($bytes, $index + 2) if $bytes_left > 2;
        nqp::push_s(@parts, nqp::substr($base64_digits, nqp::bitand_i(nqp::bitshiftr_i($triple, 18), 63), 1));
        nqp::push_s(@parts, nqp::substr($base64_digits, nqp::bitand_i(nqp::bitshiftr_i($triple, 12), 63), 1));
        nqp::push_s(@parts, $bytes_left > 1 ?? nqp::substr($base64_digits, nqp::bitand_i(nqp::bitshiftr_i($triple, 6), 63), 1) !! '=');
        nqp::push_s(@parts, $bytes_left > 2 ?? nqp::substr($base64_digits, nqp::bitand_i($triple, 63), 1) !! '=');
        $index := $index + 3;
    }
    nqp::join('', @parts)
}
sub MAIN(*@ARGS) {
    my int $load_count := +@ARGS[1];
    my str $repr_name := @ARGS[2];
    my str $variant := @ARGS[3];
    my $compose_info := $repr_name eq 'P6int' ?? nqp::hash('integer', nqp::hash('bits', 32)) !! nqp::hash('float', nqp::hash('bits', 32));
    # How many bytes of the REPR data the `in` blob keeps.
    my int $kept_repr_data_bytes := $repr_name eq 'P6int' ?? 1 !! 0;
    my $type := nqp::newtype(nqp::null(), $repr_name);
    nqp::setdebugtypename($type, 'leak_' ~ $repr_name);
    nqp::composetype($type, $compose_info);
    my @string_heap := nqp::list_s();
    my $write_context := nqp::createsc('PB_C_IN_' ~ $repr_name);
    nqp::scsetobj($write_context, 0, $type);
    nqp::setobjsc($type, $write_context);
    my $blob := nqp::serializetobuf($write_context, @string_heap, $bytes_type);
    my int $repr_data_at := repr_data_start($blob);
    my str $cut_in_repr_data := bytes_to_base64(with_stable_data_ending_at($blob, $repr_data_at + $kept_repr_data_bytes));
    my str $cut_before := bytes_to_base64(with_stable_data_ending_at($blob, $repr_data_at - 1));

    sub load(str $handle, str $base64) {
        outcome({
            my $read_context := nqp::createsc($handle);
            nqp::deserialize($base64, $read_context, @string_heap, nqp::list(), nqp::null());
            'read; bits=' ~ nqp::objprimbits(nqp::scgetobj($read_context, 0))
        })
    }
    say("$repr_name whole blob (control of the crafting): " ~ load('PB_C_WHOLE', bytes_to_base64($blob)));
    say("$repr_name in: " ~ load('PB_C_FAILING', $cut_in_repr_data));
    say("$repr_name before: " ~ load('PB_C_FAILING', $cut_before));
    my str $chosen := $variant eq 'in' ?? $cut_in_repr_data !! $cut_before;
    my int $load_index := 0;
    while $load_index < $load_count { load('PB_C_FAILING', $chosen); $load_index++ }
    nqp::force_gc();
    say("$repr_name: $load_count failing loads of `$variant` done");
}
