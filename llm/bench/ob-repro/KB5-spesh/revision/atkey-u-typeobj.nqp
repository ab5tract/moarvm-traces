# Revision probe (KB5 Step 0, after the review): the interpreter's atkey_u
# has no concreteness check (interp.c 5235-5241), where atkey_i, _n and _s
# have one (2355-2380). On a hash type object.
my $hash_type := nqp::what(nqp::hash());
for <i u> -> $kind {
    my $result := 'no throw';
    {
        if $kind eq 'i' { nqp::atkey_i($hash_type, 'key') } else { nqp::atkey_u($hash_type, 'key') }
        CATCH { $result := 'threw: ' ~ nqp::getmessage($!) }
    }
    say("atkey_$kind on a type object: $result");
}
