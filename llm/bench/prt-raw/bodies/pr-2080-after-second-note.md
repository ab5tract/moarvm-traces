**Update, 2026-12-02:** two commits were added after the approval. The three approved commits are untouched (same SHAs; f3ff57945 is still the third).

- 3f018633e "Grow VMArray write_buf by the elements a write covers". This changes a successful result. `write_buf`'s offset counts elements and its count counts bytes, but a write that had to grow the array grew it to offset + count elements. It now grows to offset + ceil(count / elem_size). `buf16.new(1,2,3).write-uint64(1, 1)` leaves 5 elements where it left 9, and an 8-byte `writeint` into an empty int64 array leaves 1 where it left 8. The elements it no longer adds were zeros.
- 769301c78 "Name the num kinds in the VMArray read_buf and write_buf refusal". Message text only: "requires an integer type" becomes "requires an integer or num type", because num32 and num64 arrays are accepted.

Either can be dropped, or moved to a PR of its own, on request. The text below is updated where they change it: the refusal message, and the element counts in "Unable to allocate an array of N elements" (the program outputs were taken again). Merged into `main` at 19fc0d8d9, nqp's and Rakudo's test suites pass locally on Linux with gcc (also with `--no-jit`), and the programs below and the grid run with no AddressSanitizer report. The branch was pushed a second time with an unchanged tree because the first CI run lost `MVM_Ub_22_gcc` for a reason outside this change (the agent's package installation stalled until the job timed out).

This fixes three bugs in the bounds checks of VMArray's read_buf and write_buf. They are behind `nqp::readint`, `readuint`, `readnum`, `writeint`, `writeuint`, `writenum`, and Raku's `Blob.read-*` and `Buf.write-*` methods. Every rejected access throws an exception that already exists. A read that does not lie within the elements throws "read_buf out of bounds". A write at an offset so large that its byte position wraps around throws "Unable to allocate an array of N elements". That is what a write at an offset past the array size limit that does not wrap already throws; "Index out of bounds", which a negative offset gets, would be the other choice. A write to an element kind VMArray has no storage for throws "write_buf requires an integer or num type", the refusal object and string arrays already get (its wording is changed by the fifth commit, see the update above). One commit per bug, then the two commits of the update.

1. read_buf checked a read against `(start + elems) * elem_size`, but reads from `slots + (start + offset) * elem_size`. Once elements had been shifted off the front, a read could end up to `start * elem_size` bytes past the last element, and past the end of the allocation. The check now uses `elems * elem_size`, as write_buf's already did.
2. Both functions compared `offset * elem_size + count` in 64 bits. That wraps for an offset of `2**61` or more on an 8-byte kind, `2**62` on a 4-byte kind, and just under `2**63` on a 2-byte kind. The check then saw a small position, and the access went to an aliased slot or, near `2**63`, before the first element. Both now first check that the offset is not past elems, and then compare the bytes from the offset to the last element with count. Neither can wrap while the array stays within set_size_internal's limit of `2**63` bytes, which it does absent a separate overflow in growth. A write at such an offset now asks set_size_internal for the offset plus the elements the write covers, which is over its limit, so it throws. The array keeps its elements.
3. write_buf refused only the object and string kinds. On int1/int2/int4/uint1/uint2/uint4 (element size 0) every write of one byte or more called set_size_internal. A write within the old size only set elems; one that needed more slots than ssize reallocated them to 0 bytes and then threw "Unhandled slot type" before updating ssize. An array that had storage then wrote through the freed pointer on the next write within the old size. Such an array exists when its type is composed (or recomposed, which #2081 refuses) with such a kind while an array of it is alive, for example an array created before its type's first compose. On a type composed with such a kind from the start, the message changes from "Unhandled slot type" to the one above. A write of zero bytes (flags can ask for one) to any array of these kinds, which did nothing, now throws too. read_buf needs no change for this: its check already throws for any read of one byte or more there.

Bugs 1 and 2 are reachable from plain Raku:

```
my $b = Buf.new(1..8);
$b.shift for ^2;
say "elems {$b.elems}: {$b.list}";
for 5, 6 -> $off {
    say "read-uint8($off): ", (try $b.read-uint8($off)) // "died: {$!.message}";
}
say "read-uint32(4): ", (try $b.read-uint32(4)) // "died: {$!.message}";
for (buf64, 2**61 + 1), (buf32, 2**62 + 1) -> ($type, $off) {
    my $c = $type.new(1, 2, 3, 4);
    my $r = (try $type ~~ buf64 ?? $c.read-int64($off) !! $c.read-int32($off)) // "died: {$!.message}";
    my $w = (try { $type ~~ buf64 ?? $c.write-int64($off, 99) !! $c.write-int32($off, 99); 'ok' }) // "died: {$!.message}";
    say "{$type.^name} at $off: read $r; write $w; now {$c.list}";
}
my $d = buf16.new(1..8);
my $r = (try $d.read-uint32(2**63 - 1)) // "died: {$!.message}";
my $w = (try { $d.write-uint32(2**63 - 1, 0x22221111); 'ok' }) // "died: {$!.message}";
say "buf16 at {2**63 - 1}: read $r; write $w; now {$d.list}";
```

Before (the two reads past the end print whatever bytes follow the 8-byte block, different each run):

```
elems 6: 3 4 5 6 7 8
read-uint8(5): 8
read-uint8(6): 64
read-uint32(4): 2118125575
Buf[uint64] at 2305843009213693953: read 2; write ok; now 1 99 3 4
Buf[uint32] at 4611686018427387905: read 2; write ok; now 1 99 3 4
buf16 at 9223372036854775807: read 65536; write ok; now 8738 2 3 4 5 6 7 8
```

With AddressSanitizer, the program stops at `read-uint8(6)` with a heap-buffer-overflow in read_buf, 0 bytes after the 8-byte region. Run alone, the buf16 read is a heap-buffer-overflow 2 bytes before the 16-byte region.

After (plain and AddressSanitizer builds alike):

```
elems 6: 3 4 5 6 7 8
read-uint8(5): 8
read-uint8(6): died: MVMArray: read_buf out of bounds offset 6 start 2 elems 6 count 1
read-uint32(4): died: MVMArray: read_buf out of bounds offset 4 start 2 elems 6 count 4
Buf[uint64] at 2305843009213693953: read died: MVMArray: read_buf out of bounds offset 2305843009213693953 start 0 elems 4 count 8; write died: Unable to allocate an array of 2305843009213693954 elements; now 1 2 3 4
Buf[uint32] at 4611686018427387905: read died: MVMArray: read_buf out of bounds offset 4611686018427387905 start 0 elems 4 count 4; write died: Unable to allocate an array of 4611686018427387906 elements; now 1 2 3 4
buf16 at 9223372036854775807: read died: MVMArray: read_buf out of bounds offset 9223372036854775807 start 0 elems 8 count 4; write died: Unable to allocate an array of 9223372036854775809 elements; now 1 2 3 4 5 6 7 8
```

Bug 3, in nqp, with an array created from a type before the type's first compose, which then gives it the uint4 kind:

```
sub int_type(int $bits, int $u) {
    my $t := nqp::newtype(nqp::null(), 'P6int');
    nqp::composetype($t, nqp::hash('integer', nqp::hash('bits', $bits, 'unsigned', $u)));
    $t
}
my $t := nqp::newtype(nqp::null(), 'VMArray');
my $a := nqp::create($t);
nqp::push($a, nqp::hash()); nqp::push($a, nqp::hash()); nqp::push($a, nqp::hash());
my $r := 'returned';
try { nqp::composetype($t, nqp::hash('array', nqp::hash('type', int_type(4, 1)))); CATCH { $r := 'died: ' ~ nqp::getmessage($!) } }
say("first compose to uint4 with live array: $r");
sub try_write($a, int $off) {
    my $r := 'returned';
    try { nqp::writeint($a, $off, 1, 12); CATCH { $r := 'died: ' ~ nqp::getmessage($!) } }
    say("write at $off: $r; elems " ~ nqp::elems($a));
}
try_write($a, 0); try_write($a, 8); try_write($a, 0);
```

Before:

```
first compose to uint4 with live array: returned
write at 0: returned; elems 8
write at 8: died: MVMArray: Unhandled slot type; elems 8
write at 0: returned; elems 8
```

The last write goes through the pointer that `realloc(p, 0)` left; with AddressSanitizer it is a SEGV on address 0. After, on both builds:

```
first compose to uint4 with live array: returned
write at 0: died: MVMArray: write_buf requires an integer or num type; elems 3
write at 8: died: MVMArray: write_buf requires an integer or num type; elems 3
write at 0: died: MVMArray: write_buf requires an integer or num type; elems 3
```

I also checked the new conditions against the old ones over a grid: ten element kinds, start 0, 1 and 3, every offset from -1 to two past the end plus the large ones above, and sizes 0, 1, 2, 4 and 8, each a read and a write followed by the whole array. For the first three commits, output differs only where the old check let through a read past the elements or an offset that wraps; everywhere else it is identical. The fourth commit then changes 474 of the 4,401 lines: each is a write that grows the array and now ends with fewer elements (the ones no longer added were zeros), or a refused allocation that names a smaller count. `make test` of nqp and Rakudo gives the same per-file results as before.

Found while porting the VMArray REPR to Zig.

🤖 Generated with [Claude Code](https://claude.com/claude-code)