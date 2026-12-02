**Update, 2026-12-01:** rebased onto `main` at 19fc0d8d9, which now has #2087 (it changes how a bound stdin is closed, in the same file). There was no conflict and this PR's commit is unchanged: `git range-diff` reports the same patch, 4bad6ad49 before and 012627602 now. #2087 adds no path that reads a pipe, so the keys checked here still cover every reader. CI on the head before the rebase failed in `MVM_gcc_njit_libffi`. Azure no longer has those logs, so the cause is not known. On the new base the programs behave as described below (all six modes of the second one, and with no AddressSanitizer report), and nqp's and Rakudo's test suites pass locally on Linux with gcc, both in the default configuration and with `--has-libffi --no-jit`.

The async process read handler allocates an object of the config's `buf_type` for every chunk of output. It then writes the libuv buffer into that object as a VMArray body: slots, start, ssize and elems, all in bytes. It never checked that `buf_type` is a VMArray of 8-bit integers, as `asyncreadbytes` and `decodertakebytes` do. It also looked `buf_type` up in the caller's config hash again at every read.

- With an int64 array type, 100 bytes of output came back as 100 eight-byte elements, and reading the last one went past the buffer.
- With a non-array type, the four fields were written over that object's body.
- With no `buf_type` key, the event loop thread died on "Cannot create an instance of null type" and took the process with it.
- A type that was right at the spawn could be swapped for any other by rebinding the key afterwards.

Now `nqp::spawnprocasync` checks `buf_type` before it sets anything up, whenever the config asks for output to be read: `merge_bytes`, `stdout_bytes`, `stderr_bytes`, or `pty`, whose terminal is read through stdout. It throws "spawnprocasync buf_type must be an array" (a missing key included) or "... must be an array of uint8 or int8". The checked type is kept in the spawn info and marked by the task's gc_mark, and the read handler uses it instead of the hash. A config that reads no output is not checked, as before, since its `buf_type` is never used.

One case that used to run is now refused, and you may prefer otherwise: a config that sets up an output pipe (`merge_bytes`, `stdout_bytes`, `stderr_bytes` or `pty`) now needs a valid `buf_type` at the spawn, even if it never permits a read. Before, such a config ran as long as nothing was read. Checking at the first read instead would keep that working, but would report a wrong type from the event loop rather than to the caller.

The keys that decide which pipes are read are themselves read from the hash again by the event loop when it sets the process up. So one more case needs covering: a reading key added after spawnprocasync returned, with no `buf_type` given at the spawn. In that case the setup now reports "spawnprocasync buf_type was not given when the process was spawned" through the `error` callback, like other setup failures, and does not start the process.

Rakudo's Proc::Async always passes buf8 and is not affected. In nqp, run with `int64`, `missing` or `rebind`:

```
# nqp o.nqp int64|missing|rebind
my class Queue is repr('ConcBlockingQueue') { }
sub int_array(int $bits) {
    my $int := nqp::newtype(nqp::null(), 'P6int');
    nqp::composetype($int, nqp::hash('integer', nqp::hash('bits', $bits, 'unsigned', 1)));
    my $t := nqp::newtype(nqp::null(), 'VMArray');
    nqp::composetype($t, nqp::hash('array', nqp::hash('type', $int)));
    $t
}
sub MAIN($prog, $case) {
    my $queue := nqp::create(Queue);
    my $done := 0; my $eof := 0; my @got;
    my $config := nqp::hash(
        'done',  -> $status { $done := 1 },
        'error', -> $err, $code? { say("error: $err"); $done := 1; $eof := 1 },
        'stdout_bytes', -> $seq, $data, $err {
            nqp::isconcrete($data) ?? nqp::push(@got, $data) !! ($eof := 1)
        });
    $config<buf_type> := int_array(64) if $case eq 'int64';
    $config<buf_type> := int_array(8)  if $case eq 'rebind';
    my $task;
    try {
        # 100 bytes on stdout
        $task := nqp::spawnprocasync($queue, '/bin/sh', nqp::list('/bin/sh', '-c', 'printf "%099d\n" 7'),
            nqp::cwd(), nqp::getenvhash(), $config);
        CATCH { say("spawnprocasync died: " ~ nqp::getmessage($!)) }
    }
    return 0 unless nqp::isconcrete($task);
    $config<buf_type> := int_array(64) if $case eq 'rebind';
    nqp::permit($task, 1, -1);
    while !$done || !$eof {
        my $t := nqp::shift($queue);
        if nqp::islist($t) { my $code := nqp::shift($t); $code(|$t) } else { $t() }
    }
    my $buf := @got[0];
    say("read " ~ nqp::elems($buf) ~ " elements; element 0: " ~ nqp::atpos_i($buf, 0)
        ~ ", element 99: " ~ nqp::atpos_i($buf, 99));
}
```

Before (plain build; element 99 is whatever lies 664 bytes past the 128-byte buffer):

```
$ nqp o.nqp int64
read 100 elements; element 0: 3472328296227680304, element 99: 256
$ nqp o.nqp missing
MoarVM exception in event loop thread treated as oops: Cannot create an instance of null type
$ nqp o.nqp rebind
read 100 elements; element 0: 3472328296227680304, element 99: 256
```

With AddressSanitizer, `int64` and `rebind` are a heap-buffer-overflow READ in `MVM_VMArray_at_pos`.

After (plain and AddressSanitizer builds alike):

```
$ nqp o.nqp int64
spawnprocasync died: spawnprocasync buf_type must be an array of uint8 or int8
$ nqp o.nqp missing
spawnprocasync died: spawnprocasync buf_type must be an array
$ nqp o.nqp rebind
read 100 elements; element 0: 48, element 99: 10
```

`make test` of nqp and Rakudo gives the same per-file results as before.

Found while auditing, for the port of the VMArray REPR to Zig, the places outside the REPR that build or adopt an array's storage directly.

🤖 Generated with [Claude Code](https://claude.com/claude-code)


