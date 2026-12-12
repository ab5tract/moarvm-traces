name-t: the one-sided spectest file of the C reference run (po-interlude.md section 4)
varname.raku     the reduced program (the last block of t/spec/S02-names/name.t, test 27):
                 use Test; my $a = 1; is-deeply $a.VAR.+name, ("$a",), "x";
gdb-varname.txt  RAKULIB=./lib LD_LIBRARY_PATH=<MoarVM>/.superpowers/pb/po-r-tdbg/lib gdb -batch -ex run -ex bt
                 ... on the runner's moar with rakudo.moarvm and varname.raku (po-r-tdbg: -Doptimize=debug
                 at f36b7896b, the same code as 6b556bd1d)
gdb-varname2.txt the same run: frame 1's cont header (flags1 1 = type object, size 24), its debug name
                 (Scalar), the descriptor offset (32), the STable size (48), the word at cont + 24
                 (0x1d00000013, read as the body's replaced pointer), and frame 2's op (isrwcont)
reduced runs     (one each, recorded in po-interlude.md): po-b-base exit 0 "ok 1 - x" in the default
                 setting, MVM_SPESH_DISABLE=1 and MVM_JIT_DISABLE=1; po-r-base exit 139 in all three;
                 without Test (say $a.VAR.+name) both sides print ($a), exit 0
