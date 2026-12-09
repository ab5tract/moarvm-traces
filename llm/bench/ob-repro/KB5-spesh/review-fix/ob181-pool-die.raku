# OB181 probe: four start blocks (pool threads that stay alive), each throwing and catching.
await (^4).map: { start { my $c = 0; for ^5000 { try { die "x" }; $c++ if $! }; $c } };
say "done";
