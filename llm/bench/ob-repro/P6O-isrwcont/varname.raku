use Test; my $a = 1; is-deeply $a.VAR.+name, ("\$a",), "x";
