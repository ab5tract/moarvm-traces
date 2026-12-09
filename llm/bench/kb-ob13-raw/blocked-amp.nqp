# OB13 amplifier (diagnosis only): blocked-stress.nqp, except that after 200
# iterations of warm-up (enough for the loop to be specialized and JIT
# compiled) the thread sleeps 50 ms at a time, and the main thread sleeps
# 0.5 s. With the amplifier patch (100 ms hold after the frees of global
# destruction) a thread asleep in nqp::sleep when its code is freed wakes
# before the process exits.
my $t := nqp::newthread({
    my $n := 0;
    while 1 {
        nqp::sleep($n < 200 ?? 0.001 !! 0.05);
        my @a := nqp::list();
        my $j := 0;
        while $j < 200 {
            nqp::push(@a, nqp::hash('k', ~$j));
            $j++;
        }
        $n++;
    }
}, 1);
nqp::threadrun($t);
nqp::sleep(0.5);
say("main returning");
