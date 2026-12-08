#!/bin/sh
# toolchain-probe.sh WORK_DIR: what settled where the AddressSanitizer
# runtime of the port's -Dasan build comes from (record: kb-asan.md,
# section 2). Compiles a five-line use after free with `zig cc
# -fsanitize=address`, then links it three ways: by zig alone, with the
# system clang's shared runtime, with gcc's. Prints every command, what it
# printed and its exit status. WORK_DIR is an empty directory of the
# caller's (mktemp -d); nothing else is written.
work_dir=$1
[ -d "$work_dir" ] || { echo "usage: toolchain-probe.sh WORK_DIR" >&2; exit 64; }
cd "$work_dir" || exit 1
show() { echo "\$ $*"; "$@" 2>&1 | cut -c1-220 | head -"${max_lines:-40}"; echo "(exit status of the command: see next line)"; }
run() { echo "\$ $*"; "$@" > command-output.txt 2>&1; exit_status=$?; cut -c1-220 command-output.txt | head -"${max_lines:-40}"; echo "exit: $exit_status"; echo; }
cat > use-after-free.c <<'PROGRAM'
#include <stdlib.h>
#include <stdio.h>
int main(int argc, char **argv) {
    char *block = malloc(16);
    block[0] = 'a';
    free(block);
    printf("%c\n", block[argc - 1]);
    return 0;
}
PROGRAM
run zig version
run zig cc --version
run clang --version
run gcc --version
echo "# 1. zig alone: compile and link"
run zig cc -g -O1 -fsanitize=address use-after-free.c -o use-after-free-zig-alone
echo "# 2. zig compiles the object; what it asks of a runtime"
run zig cc -g -O1 -fsanitize=address -c use-after-free.c -o use-after-free.o
echo "\$ nm use-after-free.o | grep asan"; nm use-after-free.o | grep -i asan; echo
echo "# 3. the runtimes on this machine and the interface version they export"
run ls /usr/lib/zig
clang_runtime=$(clang -print-file-name=libclang_rt.asan.so)
run clang -print-file-name=libclang_rt.asan.so
run clang -print-file-name=libclang_rt.asan-x86_64.so
for runtime in "$clang_runtime" /usr/lib/libasan.so.8; do
    echo "\$ nm -D $runtime | grep version_mismatch"; nm -D "$runtime" | grep version_mismatch; echo
done
echo "# 4. zig's object linked by zig cc with the system clang's shared runtime"
run zig cc use-after-free.o -o use-after-free-clang-runtime "$clang_runtime" "-Wl,-rpath,$(dirname "$clang_runtime")"
max_lines=24 run ./use-after-free-clang-runtime
echo "# 5. zig's object linked by zig cc with gcc's shared runtime"
run zig cc use-after-free.o -o use-after-free-gcc-runtime /usr/lib/libasan.so.8
max_lines=12 run ./use-after-free-gcc-runtime
echo "# 6. zig's object linked with the system clang's static runtime"
run zig cc use-after-free.o -o use-after-free-static-runtime -Wl,--whole-archive "$(clang -print-file-name=libclang_rt.asan.a)" -Wl,--no-whole-archive -lpthread -ldl -lm -lrt
echo "# 7. leak detection: a block that is lost"
cat > leak.c <<'PROGRAM'
#include <stdlib.h>
int main(void) { char *lost_block = malloc(100); lost_block = 0; return lost_block != 0; }
PROGRAM
run zig cc -g -O0 -fsanitize=address -c leak.c -o leak.o
run zig cc leak.o -o leak "$clang_runtime" "-Wl,-rpath,$(dirname "$clang_runtime")"
run ./leak
rm -f command-output.txt
