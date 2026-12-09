#!/bin/sh
# ob151-raku.sh WRITER READER: a Raku module whose last declaration is a
# CStruct with an inlined array, padded with KBR_PAD int8 members (0..7),
# precompiled on prefix WRITER and loaded on READER, in a fresh directory
# with a private NativeCall (as ../run-raku.sh); the precompiled files land in
# its lib/.precomp. Prints the last STable row
# of the module's precompiled file (last-row.py) and what the load did.
here=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$here/../../../../../.." && pwd)
rakudo_dir=$(cd "$moarvm_dir/../.." && pwd)
work_dir=$(mktemp -d /tmp/kbr-ob151r.XXXXXX)
mkdir -p "$work_dir/lib"
cp -f "$rakudo_dir/lib/NativeCall.rakumod" "$work_dir/lib/"; cp -rf "$rakudo_dir/lib/NativeCall" "$work_dir/lib/"
cd "$work_dir" || exit 1
ulimit -c 0
for pad in ${KBR_PADS:-0 1 2 3 4 5 6 7}; do
    rm -rf mod; mkdir mod
    for old in $(grep -l KBRLast lib/.precomp/*/*/* 2>/dev/null); do rm -f "$old"; done
    { echo 'use NativeCall;'
      echo 'class KBRLast is repr("CStruct") is export {'
      echo '    HAS int8 @.a[3] is CArray;'
      i=0; while [ $i -lt $pad ]; do echo "    has int8 \$.p$i;"; i=$((i+1)); done
      echo '}'; } > mod/KBRLast.rakumod
    printf 'use KBRLast;\nmy $s = KBRLast.new;\nsay "loaded; elems: ", (try $s.a.elems) // "dies: $!";\n' > use-last.raku
    env LD_LIBRARY_PATH="$moarvm_dir/.superpowers/pb/$1/lib" timeout 300 "$rakudo_dir/rakudo-m" -I"$work_dir/lib" -Imod use-last.raku > first.txt 2>&1
    precomp_file=$(grep -l KBRLast lib/.precomp/*/*/* 2>/dev/null | grep -v '\.repo-id$\|\.lock$' | head -1)
    [ -n "$precomp_file" ] && python3 - "$precomp_file" > one.moarvm <<'PY'
import sys
data = open(sys.argv[1], 'rb').read()
sys.stdout.buffer.write(data[data.index(b'MOARVM\r\n'):])
PY
    echo "pad $pad: written $(tail -1 first.txt); $(python3 "$here/last-row.py" one.moarvm)"
    env LD_LIBRARY_PATH="$moarvm_dir/.superpowers/pb/$2/lib" timeout 300 "$rakudo_dir/rakudo-m" -I"$work_dir/lib" -Imod use-last.raku 2>&1 | head -4 | sed 's/^/    read: /'
done
cd / && rm -rf "$work_dir"
