# nqp: the backtrace of an exception read after the throwing frames returned.
sub inner() { nqp::die('boom') }
sub middle() { inner() }
sub adhoc-inner() { nqp::atpos(nqp::hash(), 0) }
sub adhoc-middle() { adhoc-inner() }
sub catch(&code) { my $e; try { code(); CATCH { $e := $! } }; $e }
sub names($e) {
    my @out;
    for nqp::backtrace($e) -> $f {
        my $code := $f<sub>;
        my $name := nqp::isnull($code) ?? '' !! nqp::getcodename($code);
        @out.push($name) if $name eq 'inner' || $name eq 'middle' || $name eq 'adhoc-inner' || $name eq 'adhoc-middle';
    }
    nqp::join(' ', @out)
}
say('die:   ' ~ names(catch({ middle() })));
say('adhoc: ' ~ names(catch({ adhoc-middle() })));
my $e := catch({ middle() });
say('again: ' ~ names(catch({ nqp::rethrow($e) })));
