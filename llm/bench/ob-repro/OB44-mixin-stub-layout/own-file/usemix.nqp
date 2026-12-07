use MixOne;
role Extra { has $!extra; }
my $o := MixBase.new.fill;
say('before: ' ~ $o.show);
$o.HOW.mixin($o, Extra);
say('after:  ' ~ $o.show);
say('obj: ' ~ nqp::getattr($o, MixBase, '$!obj'));
nqp::force_gc();
say('survived gc');
