#!/usr/bin/env python3
# plan.py SEED: draw the layouts of the P6opaque campaign's cost row (Task 7,
# "wall and RSS over eight layouts a side", p6-bench-layouts-raw/plan.py's
# method, unchanged but for the names and the two selections) and print the
# plan, tab-separated: prefix, side, zig build options, pads (the second
# argument of po-raw/cost/layouts/layout-build.sh).
# 8 layouts of the control's code (po-c-lay1 .. po-c-lay8,
# -Dzig-reprs=VMArray,P6int,P6num,P6str) and 8 of the head's code
# (po-o-lay1 .. po-o-lay8, the same plus P6opaque), 16 independent draws from
# random.Random(SEED), the control's eight first. A layout is four pads:
#   - one section pad (bytes of nop that the linker puts between libuv's
#     code and the Zig object's): everything behind libuv moves by its size;
#   - three function pads, each at the top of a C file drawn without
#     replacement from the candidates: that file's code and all C code
#     behind it in build/sources.list moves by its size.
# Every size is 16 * k bytes with k uniform in 1..256.
# Candidates: the C files of the [core] section of build/sources.list whose
# first line is `#include "moar.h"` and that no line of the Zig sections
# replaces (read from the working tree, which has the held-back P6opaque
# line: so src/6model/reprs/P6opaque.c, which the head does not compile, is
# not a candidate); not the generated src/gen/ files, not the one templated
# name, and not src/core/callsite.c, which carries every layout's section pad.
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
for side, options in (('c', '-Dzig-reprs=VMArray,P6int,P6num,P6str'), ('o', '-Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque')):
    for number in range(1, 9):
        section_bytes = 16 * generator.randint(1, 256)
        files = generator.sample(candidates, 3)
        sizes = [16 * generator.randint(1, 256) for _ in files]
        pads = ['src/core/callsite.c:%d:section' % section_bytes] + ['%s:%d:function' % pair for pair in zip(files, sizes)]
        print('\t'.join(['po-%s-lay%d' % (side, number), 'control' if side == 'c' else 'head', options, ' '.join(pads)]))
