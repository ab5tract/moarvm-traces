# OB181 probe: one thread, many throws caught by try (an INVOKE handler).
my $caught = 0;
for ^20000 { try { die "x" }; $caught++ if $! }
say "caught $caught";
