**Update, 2026-12-02:** one commit was added after the two described below, which are untouched (bf768a9cb is still the second): aa5bd54fd "Do not leak nqp::encode's buffer when growing the target throws". On the append path the encoded bytes were held in a C local across the resize. If the resize threw (a size over the array limit, or "Array may not be used concurrently" with `MVM_ARRAY_CONC_DEBUG`), the buffer was never freed. An empty array of the target's type now owns the buffer from before the resize until the bytes are copied, so the collector frees it after a throw. It changes no result: the programs and the grid below print the same with and without it. It costs one small allocation per append; a full rebuild of nqp ran the same number of instructions with and without it, within the run-to-run spread. It was found by reading and has no reproducer: the throw needs an existing array near the size limit of `2**60` elements. It can be dropped, or moved to a PR of its own, on request. Merged into `main` at 19fc0d8d9, nqp's and Rakudo's test suites pass locally on Linux with gcc, CI's valgrind step passes 5 times out of 5 in an Ubuntu 24.04 container, and the encode programs run with no AddressSanitizer report.

When `nqp::encode` (and `encoderep`, `encodeconf`, `encoderepconf`) is given an array that already has storage, `MVM_string_encode_to_buf_config` appends the encoded bytes to it. One behaviour choice comes first. When the number of bytes is not a multiple of the element size, the array now gets one more element for the last bytes, with its spare bytes zero (the high-order bytes on a little-endian machine). This applies to appending and to a fresh array. The other choice would be to refuse such a byte count with an exception. Byte counts that fill whole elements are not affected.

1. The append copied the bytes to `slots + prev_elems`, an element count used as a byte offset from the start of the storage. That ignored both the element size and start, so the bytes landed on top of existing elements, and the last new elements stayed zero. `prev_elems` was also a MVMuint32, so it truncated the element count of arrays of 2**32 elements or more.
2. The append grew the array by `output_size / elem_size` elements, rounded down, but copied all `output_size` bytes. When the grown element count reached the end of the storage, the last bytes were written past it: a heap overflow of up to elem_size - 1 bytes.

   Both are fixed in the first commit. They are in the same three lines, and neither fix makes sense without the other. The array grows by the rounded-up count. The destination, `(start + prev_elems) * elem_size` bytes into the storage, is computed after the resize, because the resize may move the elements to the front or reallocate. The spare bytes of the last element are zeroed explicitly: slots past elems are not always zero, since an array whose buffer was adopted (a normalizecodes result, or an asynchronous socket or process read) can have room there that was never written.
3. When the array has no storage yet, the encoded buffer is adopted, and elems was the same rounded-down count. The trailing bytes were not overrun but silently dropped. This is reachable from plain Raku: `Encoding::Encoder::Builtin.new('utf8', blob16).encode-chars('abc')` gave one element, 0x6261, and lost the 'c'. The second commit rounds up here too, so the result does not depend on whether the array already had storage. It reallocates the buffer to whole elements and zeroes the spare bytes. It can be dropped on its own if refusing such byte counts is preferred.

NQP's own MoarVM backend uses the append path to build the string heap (a uint8 buffer at start 0, the one shape the old code got right); it gets the same bytes as before. In nqp:

```
sub int_array(int $bits) {
    my $int := nqp::newtype(nqp::null(), 'P6int');
    nqp::composetype($int, nqp::hash('integer', nqp::hash('bits', $bits, 'unsigned', 1)));
    my $t := nqp::newtype(nqp::null(), 'VMArray');
    nqp::composetype($t, nqp::hash('array', nqp::hash('type', $int)));
    $t
}
sub hex(int $n) {
    my $s := ''; my $d := '0123456789abcdef';
    while $n > 0 { $s := nqp::substr($d, $n % 16, 1) ~ $s; $n := nqp::div_i($n, 16) }
    $s eq '' ?? '0' !! $s
}
sub show($what, $a) {
    my @e; my int $i := 0;
    while $i < nqp::elems($a) { nqp::push(@e, hex(nqp::atpos_i($a, $i))); $i++ }
    say("$what: " ~ nqp::elems($a) ~ " elements: " ~ nqp::join(' ', @e));
}
my $u16 := int_array(16);
my $u8  := int_array(8);

my $a := nqp::create($u16);
nqp::push_i($a, 1); nqp::push_i($a, 2);
show('uint16 1 2, append "ab" as utf16', nqp::encode('ab', 'utf16', $a));

my $b := nqp::create($u8);
nqp::push_i($b, 1); nqp::push_i($b, 2); nqp::push_i($b, 3); nqp::shift_i($b);
show('uint8 2 3 (after a shift), append "ab" as utf8', nqp::encode('ab', 'utf8', $b));

show('fresh uint16, "abc" as utf8', nqp::encode('abc', 'utf8', nqp::create($u16)));

my $c := nqp::create($u16);
nqp::setelems($c, 8); nqp::setelems($c, 0);
show('uint16 with room for 8, none used, append 17 bytes of utf8', nqp::encode('abcdefghijklmnopq', 'utf8', $c));
```

Before (plain build):

```
uint16 1 2, append "ab" as utf16: 4 elements: 1 61 62 0
uint8 2 3 (after a shift), append "ab" as utf8: 4 elements: 2 61 62 0
fresh uint16, "abc" as utf8: 1 elements: 6261
uint16 with room for 8, none used, append 17 bytes of utf8: 8 elements: 6261 6463 6665 6867 6a69 6c6b 6e6d 706f
```

In the last line the 17th byte went one byte past the 16-byte buffer. Whether that crashes the plain build depends on what follows the buffer. A program doing only that step crashed in each of four runs, but this one did not. With AddressSanitizer it is a heap-buffer-overflow WRITE of size 17, 0 bytes after the 16-byte region, in `MVM_string_encode_to_buf_config`.

After (plain and AddressSanitizer builds alike):

```
uint16 1 2, append "ab" as utf16: 4 elements: 1 2 61 62
uint8 2 3 (after a shift), append "ab" as utf8: 4 elements: 2 3 61 62
fresh uint16, "abc" as utf8: 2 elements: 6261 63
uint16 with room for 8, none used, append 17 bytes of utf8: 9 elements: 6261 6463 6665 6867 6a69 6c6b 6e6d 706f 71
```

I also checked a grid: every integer element kind, against fresh, filled, shifted, popped and emptied targets and normalizecodes results, with 0 to 5 bytes, plus one byte more than an emptied target's storage. Each result is compared with the target's elements followed by the bytes packed into zero-padded elements. After the fix 258 of 258 cases match, and every case that matched before is unchanged. `make test` of nqp and Rakudo gives the same per-file results as before.

Found while auditing, for the port of the VMArray REPR to Zig, the places outside the REPR that build or adopt an array's storage directly.

🤖 Generated with [Claude Code](https://claude.com/claude-code)

