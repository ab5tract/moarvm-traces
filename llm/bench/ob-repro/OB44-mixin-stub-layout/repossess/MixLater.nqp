use MixOne;
BEGIN { nqp::settypecache(MixBase, [MixBase, NQPMu]); }
sub later_loaded() { 'MixLater loaded' }
