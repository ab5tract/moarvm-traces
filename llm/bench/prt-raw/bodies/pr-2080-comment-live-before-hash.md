@lizmat this PR changed after your approval, so it needs another look.

Two commits were added on top of the three you approved. Those three are untouched (same SHAs; f3ff57945 is still the third).

- 3f018633e "Grow VMArray write_buf by the elements a write covers". `write_buf`'s offset counts elements and its count counts bytes, but a write that had to grow the array grew it to offset + count elements. It now grows to offset + ceil(count / elem_size). This changes a successful result: `buf16.new(1,2,3).write-uint64(1, 1)` leaves 5 elements where it left 9, and an 8-byte `writeint` into an empty int64 array leaves 1 where it left 8. The elements it no longer adds were zeros.
- c5ae2e338 "Name the num kinds in the VMArray read_buf and write_buf refusal". Message text only: "requires an integer type" becomes "requires an integer or num type", because num32 and num64 arrays are accepted.

They are here and not in a later PR because the first one changes the growth line this PR rewrites. If you would rather review them separately, say so and I will move them to a PR of their own.

The description is updated: the quoted message and the `Unable to allocate an array of N elements` numbers changed. CI is running on the new head.

