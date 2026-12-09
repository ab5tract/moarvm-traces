# KB5 copy of ob-repro/OB46-objprimspec-fold/primspec.nqp (the reviewer's program), unchanged below.
my $late_type := nqp::newtype(nqp::null(), 'P6int');
sub ask() { nqp::objprimspec($late_type) }
my int $index := 0;
my int $sum := 0;
while $index < 200000 { $sum := $sum + ask(); $index++ }
say("before compose: " ~ ask() ~ " (interpreted would say " ~ nqp::objprimspec($late_type) ~ ")");
my $result;
try { nqp::composetype($late_type, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', 1))); $result := 'compose ok'; CATCH { $result := 'DIED ' ~ nqp::getmessage($!) } }
say($result);
say("after compose, specialised ask: " ~ ask() ~ "; direct: " ~ nqp::objprimspec($late_type));
