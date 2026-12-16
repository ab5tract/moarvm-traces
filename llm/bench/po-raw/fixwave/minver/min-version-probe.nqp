# Probe of serialization.c's MIN_VERSION: a blob that holds only a format
# version (four bytes, little endian) given to nqp::deserialize. A version
# the reader supports gets past the version check to the next one (the
# header's length); one it does not support is refused by the version check.
sub try_version(str $label, str $base64) {
    my $sc := nqp::createsc("min-version-probe-$label");
    my $message := 'no exception';
    try {
        nqp::deserialize($base64, $sc, nqp::list_s(), nqp::list(), nqp::null());
        CATCH { $message := nqp::getmessage($!) }
    }
    say("version $label: $message");
}
try_version('22', 'FgAAAA==');
try_version('23', 'FwAAAA==');
try_version('24', 'GAAAAA==');
try_version('25', 'GQAAAA==');
