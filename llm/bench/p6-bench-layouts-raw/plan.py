#!/usr/bin/env python3
# plan.py SEED: draw the layouts of the many-layouts experiment and print
# the plan, tab-separated: prefix, side, zig build options, pads (the
# second argument of p6-bench-hunt-raw/stage2-build.sh).
# 8 layouts of the control's code (prefixes p6-c-lay1 .. p6-c-lay8,
# -Dzig-reprs=VMArray) and 8 of the head's code (p6-n-lay1 .. p6-n-lay8,
# default options), 16 independent draws from random.Random(SEED), the
# control's eight first. A layout is four pads:
#   - one section pad (bytes of nop that the linker puts between libuv's
#     code and the Zig object's): everything behind libuv moves by its size;
#   - three function pads, each at the top of a C file drawn without
#     replacement from the candidates: that file's code and all C code
#     behind it in build/sources.list moves by its size (and each adds a
#     frame description, which moves the whole of .text by 0x10 or 0x20).
# Every size is 16 * k bytes with k uniform in 1..256 (16 to 4,096 bytes;
# three in four are not multiples of 64). Finer than 16 is not possible with
# this mechanism: functions are aligned to 16.
# Candidates: the C files of the [core] section of build/sources.list whose
# first line is `#include "moar.h"` and that no line of the Zig sections
# replaces (those are not compiled in every build of both sides); not the
# generated src/gen/ files, not the one templated name, and not
# src/core/callsite.c, which carries every layout's section pad (the build
# script changes a file once).
import random, sys
moarvm_dir = '/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM'
seed = int(sys.argv[1])
section, core_files, replaced = None, [], set()
for line in open(moarvm_dir + '/build/sources.list'):
    line = line.strip()
    if not line or line.startswith('#'):
        continue
    if line.startswith('['):
        section = line.strip('[]')
    elif ':' in line:
        replaced.add(line.split(':', 1)[1].strip())
    elif section == 'core' and line.endswith('.c'):
        core_files.append(line)
candidates = [path for path in core_files if path not in replaced and '@' not in path and not path.startswith('src/gen/')
              and path != 'src/core/callsite.c'
              and open('%s/%s' % (moarvm_dir, path)).readline().rstrip('\n') == '#include "moar.h"']
sys.stderr.write('%d candidate files of %d in [core]\n' % (len(candidates), len(core_files)))
generator = random.Random(seed)
for side, options in (('c', '-Dzig-reprs=VMArray'), ('n', '')):
    for number in range(1, 9):
        section_bytes = 16 * generator.randint(1, 256)
        files = generator.sample(candidates, 3)
        sizes = [16 * generator.randint(1, 256) for _ in files]
        pads = ['src/core/callsite.c:%d:section' % section_bytes] + ['%s:%d:function' % pair for pair in zip(files, sizes)]
        print('\t'.join(['p6-%s-lay%d' % (side, number), 'control' if side == 'c' else 'head', options, ' '.join(pads)]))
