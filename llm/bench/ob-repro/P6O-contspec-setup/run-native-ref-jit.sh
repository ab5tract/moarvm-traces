#!/bin/sh
# P6O-contspec-setup/run-native-ref-jit.sh: OB227 and the JIT (po-spesh.md
# section 10, P2 of the review of OB225's siblings). Since the Zig hooks
# leave decont_* of a type with a container spec as it is, the JIT may
# reach jit/graph.c 1197-1253 with a native_ref type that is no NativeRef,
# and MVM_container_devirtualize_fetch_for_jit (containers.c 766) reads its
# REPR data as a NativeRef's.
#
# Since 0bbe7c736 the C hooks leave that decont too (OB225 fixed in them;
# po-spesh.md section 12), so po-f-base reaches the same code and prints
# what po-c-base prints. out-7eecc5948/native-ref-jit/ has the outputs
# from before, when the C hooks lowered the decont and po-f-base read the
# box's own value.
#
# native-ref-on-a-box.nqp (OB227's probe, its decont once, in the
# mainline) and native-ref-hot.nqp (the decont in a routine that is
# specialised and compiled before the decont first runs), each case with
# MVM_SPESH_BLOCKING=1 and the JIT on (jit) or MVM_JIT_DISABLE=1 (nojit).
# Prefixes po-f-base, po-c-base, po-o-base. Outputs in out/native-ref-jit/
# (P6O-lib.sh's form). Then the hot cases that end on a signal run again
# under gdb on the host: out/native-ref-jit/gdb.<prefix>.<case>.<jit|nojit>.txt
# has the signal, the faulting instruction, rax and the backtrace.
#   run-native-ref-jit.sh
probe_dir=$(cd "$(dirname "$0")" && pwd)
P6O_PREFIXES=${P6O_PREFIXES:-po-f-base po-c-base po-o-base}
P6O_SETTINGS=spesh
P6O_OUT_DIR=$probe_dir/out/native-ref-jit
. "$probe_dir/../P6O-lib.sh"
probe_cases() {
    for probe_case in p6int-64 p6int-1-unsigned p6str; do
        p6o_run "once, jit" native-ref-on-a-box.nqp PROBE_CASE=$probe_case
        p6o_run "once, nojit" native-ref-on-a-box.nqp PROBE_CASE=$probe_case MVM_JIT_DISABLE=1
        p6o_run "hot, jit" native-ref-hot.nqp PROBE_CASE=$probe_case
        p6o_run "hot, nojit" native-ref-hot.nqp PROBE_CASE=$probe_case MVM_JIT_DISABLE=1
    done
}
p6o_run_all

for prefix_name in $p6o_prefixes; do
    for probe_case in p6int-1-unsigned p6str; do
        for jit_setting in jit nojit; do
            jit_assignment=; [ $jit_setting = nojit ] && jit_assignment=MVM_JIT_DISABLE=1
            # shellcheck disable=SC2086
            ( cd "$probe_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$prefix_root/$prefix_name/lib" MVM_SPESH_BLOCKING=1 PROBE_CASE=$probe_case $jit_assignment \
                timeout -k 5 300 systemd-run --user --scope -q -p MemoryMax=4G \
                gdb -q -batch -ex 'set pagination off' -ex 'set debuginfod enabled off' -ex run -ex 'x/2i $pc' -ex 'info registers rax' -ex 'bt 8' \
                    --args "$ordinary_nqp_bin" native-ref-hot.nqp ) 2>&1 \
                | sed -n -e '/received signal/,$p' -e '/^setcontspec\|^warm-up\|^decont/p' -e '/exited normally\|exited with code/p' \
                | sed -e "s|$prefix_root/||g" -e 's/(LWP [0-9]*)/(LWP)/; s/Thread 0x[0-9a-f]*/Thread ADDRESS/' \
                > "$out_dir/gdb.$prefix_name.$probe_case.$jit_setting.txt"
        done
    done
done
