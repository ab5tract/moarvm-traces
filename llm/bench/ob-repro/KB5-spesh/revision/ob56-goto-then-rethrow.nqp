# Revision probe (KB5 Step 0, after the review, C1): the one case that Q1 (b)
# loses. An exception object of a loop-control category is thrown inside a
# while loop, so the loop's GOTO handler (unwind_and_goto) in the same frame
# catches it; that throw sets the origin and walks nothing (only INVOKE
# handlers walk). Later the same frame rethrows the same object as a CATCH
# exception, caught by an nqp CATCH (an INVOKE handler) two frames up; today
# that rethrow walks the origin chain while it is live, so a backtrace taken
# after the frames have exited still names them. Under (b) the rethrow walks
# nothing, which is what case "goto only" shows today: no INVOKE handling at
# all before the frames exit.
my $saved;
sub origin_frame($rethrow) {
    my $exception := nqp::newexception();
    nqp::setmessage($exception, 'boom');
    nqp::setextype($exception, nqp::const::CONTROL_LAST);
    $saved := $exception;
    my $guard := 0;
    while $guard < 1 { $guard := 1; nqp::throw($exception); last if $guard > 5 }   # the "last" makes nqp give the loop its handlers
    if $rethrow {
        nqp::setextype($exception, 1);   # MVM_EX_CAT_CATCH
        nqp::rethrow($exception);
    }
    'returned'
}
sub level_two($rethrow)   { origin_frame($rethrow) }
sub level_three($rethrow) { my $result := 'none'; { $result := level_two($rethrow); CATCH { $result := 'caught' } }; $result }
sub level_four($rethrow)  { level_three($rethrow) }
sub frame_names($exception) {
    my @names;
    for nqp::backtrace($exception) -> $row { nqp::push(@names, nqp::getcodename($row<sub>) || '<anon>') }
    nqp::join(' ', @names)
}
for (1, 0) -> $rethrow {
    my $result := level_four($rethrow);
    say(($rethrow ?? 'goto then rethrow' !! 'goto only') ~ ": $result; backtrace after exit: " ~ frame_names($saved));
}
