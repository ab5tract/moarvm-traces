#!/bin/sh
# A compile of src/6model/reprs/P6opaque.c with DEBUG_HELPERS, with
# the zig build's C flags and include paths (from its command line).
cd /home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM || exit 1
zig cc -c -o .superpowers/pb/po-t2/scratch/P6opaque-debug-helpers.o -std=gnu99 -Wextra -Wall -Wno-unused-parameter -Wno-unused-function -Wno-missing-braces \
  -Werror=pointer-arith -D_REENTRANT -D_FILE_OFFSET_BITS=64 -D_GNU_SOURCE -DMVM_TRACING=0 -DMVM_CGOTO=1 \
  -DMVM_HEAPSNAPSHOT_FORMAT=3 -DMVM_GC_DEBUG=0 -DMVM_NURSERY_SIZE=16777216 -DNDEBUG -DMVM_BUILD_SHARED -DDEBUG_HELPERS \
  -I .zig-cache/o/c7fd13ac2d43a37b4f3f036e26e5a99a -I src -I 3rdparty/libuv/include -I 3rdparty/libuv/src \
  -I 3rdparty/libtommath -I 3rdparty/dyncall/dynload -I 3rdparty/dyncall/dyncall -I 3rdparty/dyncall/dyncallback \
  -I 3rdparty/mimalloc/include -I 3rdparty/mimalloc/src -I 3rdparty/sha1 -isystem 3rdparty/mimalloc \
  -isystem 3rdparty/zmij -isystem 3rdparty/ffc.h -isystem 3rdparty/dynasm -isystem 3rdparty/cmp -isystem 3rdparty \
  -I .zig-cache/o/a852e96d1b84b843bf1a1a893d42fd24 -I .zig-cache/o/31862b6f660dd84890962575457bffc9 \
  src/6model/reprs/P6opaque.c
echo "zig cc exit $?"; nm .superpowers/pb/po-t2/scratch/P6opaque-debug-helpers.o | grep -i dump_p6opaque
