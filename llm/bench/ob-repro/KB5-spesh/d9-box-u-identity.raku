# D9 from Raku, without nqp:: ops: an element of a native uint array is
# boxed into Int with box_u when it is read, an element of a native int
# array with box_i. The int cache gives every box of 7 made by box_i one
# object; box_u allocates each time. .WHERE (the object's address) shows it;
# WHICH ("Int|7"), === and eqv compare values and do not. The specialiser
# does not rewrite Rakudo's box_u (its type operand is hllboxtype_i, not a
# known type), so the answer is the same with it on and off.
my uint @unsigned = 7, 7;
my int @signed = 7, 7;
sub same-address(\first, \second) { first.WHERE == second.WHERE }
my int $unsigned-same = 0;
my int $signed-same = 0;
for ^200000 {
    $unsigned-same++ if same-address(@unsigned[0], @unsigned[1]);
    $signed-same++ if same-address(@signed[0], @signed[1]);
}
say "int array, two reads of 7: one object in $signed-same of 200000";
say "uint array, two reads of 7: one object in $unsigned-same of 200000";
say "WHICH: {@signed[0].WHICH} {@unsigned[0].WHICH}; ===: {@signed[0] === @unsigned[0]}";
