use MixTwo;
role Extra { has $!extra; }
my $o := MixTwo.new.fill;
say('before: ' ~ $o.show);
$o.HOW.mixin($o, Extra);
say('after:  ' ~ $o.show);
nqp::force_gc();
say('survived gc');
