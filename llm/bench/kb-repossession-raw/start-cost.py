#!/usr/bin/env python3
# start-cost.py RAKUDO_DIR RUNS NAME=LIBMOAR_DIR...: the wall time and the
# peak resident set of `rakudo-m -e ''` (a start that reads CORE.c with its
# 70 STable repossessions and exits), per libmoar, the libraries taken in
# turn within each round. Prints per library the median and the range of
# both. A rough figure for kb-repossession-proposal.md section 5.4, not a
# benchmark: one machine, no pinning, the load as it is.
import os
import statistics
import subprocess
import sys
import time

rakudo_dir, runs = sys.argv[1], int(sys.argv[2])
libraries = [argument.split('=', 1) for argument in sys.argv[3:]]
times = {name: [] for name, _ in libraries}
peaks = {name: [] for name, _ in libraries}
for round_number in range(runs + 2):
    for name, library_dir in libraries:
        environment = {key: value for key, value in os.environ.items()
                       if not key.startswith(('MVM_', 'RAKU', 'NQP_', 'PERL6'))}
        environment['LD_LIBRARY_PATH'] = library_dir
        started = time.perf_counter()
        process = subprocess.Popen([rakudo_dir + '/rakudo-m', '-e', ''], env=environment, cwd=rakudo_dir)
        _, status, usage = os.wait4(process.pid, 0)
        elapsed = time.perf_counter() - started
        if status != 0:
            sys.exit('%s: exit status %d' % (name, status))
        if round_number >= 2:           # the first two rounds warm the caches
            times[name].append(elapsed * 1000)
            peaks[name].append(usage.ru_maxrss)
for name, _ in libraries:
    print('%-8s wall ms: median %.1f, min %.1f, max %.1f; peak RSS KiB: median %d, min %d, max %d; runs %d' % (
        name, statistics.median(times[name]), min(times[name]), max(times[name]),
        statistics.median(peaks[name]), min(peaks[name]), max(peaks[name]), len(times[name])))
