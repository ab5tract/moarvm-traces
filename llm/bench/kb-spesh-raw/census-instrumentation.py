#!/usr/bin/env python3
# census-instrumentation.py apply|remove EXPORT_DIR: uncommitted
# instrumentation for the census of Task 5 (kb-spesh-proposal.md, section 7,
# run C1), for a scratch build made from an export of MoarVM 240095695
# (git archive into a mktemp -d directory, built the way
# kb-spesh-raw/ob56/build-export.sh builds), never the working tree. It
# changes no behaviour. "remove" restores every file's text exactly.
#
# Two of the proposal's fixes rest on "nobody does this"; the census counts
# what the suites and the builds do:
#
#   TRACKATTR repr=<P6int|P6num|P6str|object> bits=<n>
#       every MVM_p6opaque_attr_offset_and_arg_type (the only caller is
#       MVM_disp_program_record_track_attr): P5 (OB31) refuses a native
#       attribute narrower than 64 bits there.
#   TYPEOBJ <function> repr=<REPR name> type=<debug name> caller=<where>
#       a type object reaching one of the reprconv.c functions that the
#       lego JIT calls for OB23's ops (MVM_repr_at_pos_*, bind_pos_*,
#       push_*, unshift_*, pop_*, shift_*, at_key_*, bind_key_*,
#       exists_key, delete_key, elems, pos_set_elems, pos_splice,
#       exists_pos, pos_slice, without the multidim, 2d and 3d forms). Today
#       every one but at_pos_o and at_key_o hands a type object to the REPR;
#       option (ii) of Q5 would make them all throw, for every C caller.
#       caller= tells a C caller from JIT-compiled code (added after the
#       review of the proposal, m9 and point 4): the return address of the
#       MVM_repr_* function is given to dladdr; "jit" when it lies in no
#       loaded object (JIT code is in anonymous memory), else
#       "<object basename>+0x<offset>:<nearest exported symbol>", the offset
#       resolved with addr2line against the prefix's libmoar.so afterwards.
#
# With MVM_KB5_CENSUS naming a file every process appends to it (O_APPEND,
# one write(2) per line), each line starting with <pid>.<start time>:
#   <tag> PROCESS <command line>     once, before its first event
#   <tag> FIRST <key>                the first time a key is seen
#   <tag> COUNT <n> <key>            at exit, per key
# A process that ends by a signal writes no COUNT lines.
import pathlib
import sys

MARK = '/* KB5-CENSUS */'

CENSUS_C = r'''
/* KB5-CENSUS */
#include <fcntl.h>
#include <unistd.h>
#include <time.h>
#include <dlfcn.h>
#define KB5_CENSUS_KEYS 512
static uv_mutex_t kb5_census_mutex;
static int kb5_census_state; /* 0 not set up, 1 on, -1 off */
static int kb5_census_fd = -1;
static char kb5_census_tag[64];
static char *kb5_census_key[KB5_CENSUS_KEYS];
static unsigned long long kb5_census_count[KB5_CENSUS_KEYS];
static int kb5_census_keys;
static void kb5_census_line(const char *text) {
    char line[1024];
    int length = snprintf(line, sizeof(line), "%s %s\n", kb5_census_tag, text);
    if (length > (int)sizeof(line) - 1) { length = sizeof(line) - 1; line[length - 1] = '\n'; }
    if (write(kb5_census_fd, line, length) < 0) { /* nothing to do */ }
}
static void kb5_census_exit(void) {
    char text[700];
    int key_index;
    uv_mutex_lock(&kb5_census_mutex);
    for (key_index = 0; key_index < kb5_census_keys; key_index++) {
        snprintf(text, sizeof(text), "COUNT %llu %s", kb5_census_count[key_index], kb5_census_key[key_index]);
        kb5_census_line(text);
    }
    uv_mutex_unlock(&kb5_census_mutex);
}
static int kb5_census_on(void) {
    if (kb5_census_state == 0) {
        const char *path = getenv("MVM_KB5_CENSUS");
        uv_mutex_init(&kb5_census_mutex);
        if (path && *path && (kb5_census_fd = open(path, O_WRONLY | O_APPEND | O_CREAT, 0644)) >= 0) {
            char command_line[600];
            char text[700];
            ssize_t read_length = 0;
            int cmdline_fd = open("/proc/self/cmdline", O_RDONLY);
            ssize_t index;
            if (cmdline_fd >= 0) {
                read_length = read(cmdline_fd, command_line, sizeof(command_line) - 1);
                close(cmdline_fd);
            }
            if (read_length < 0) read_length = 0;
            for (index = 0; index < read_length; index++)
                if (command_line[index] == '\0' || command_line[index] == '\n') command_line[index] = ' ';
            command_line[read_length] = '\0';
            snprintf(kb5_census_tag, sizeof(kb5_census_tag), "%d.%lld", (int)getpid(), (long long)time(NULL));
            snprintf(text, sizeof(text), "PROCESS %s", command_line);
            kb5_census_line(text);
            atexit(kb5_census_exit);
            kb5_census_state = 1;
        }
        else {
            kb5_census_state = -1;
        }
    }
    return kb5_census_state == 1;
}
void MVM_kb5_census(const char *key) {
    int key_index;
    if (!kb5_census_on())
        return;
    uv_mutex_lock(&kb5_census_mutex);
    for (key_index = 0; key_index < kb5_census_keys; key_index++)
        if (strcmp(kb5_census_key[key_index], key) == 0)
            break;
    if (key_index == kb5_census_keys && kb5_census_keys < KB5_CENSUS_KEYS) {
        char text[700];
        kb5_census_key[key_index] = strdup(key);
        kb5_census_count[key_index] = 0;
        kb5_census_keys++;
        snprintf(text, sizeof(text), "FIRST %s", key);
        kb5_census_line(text);
    }
    if (key_index < kb5_census_keys)
        kb5_census_count[key_index]++;
    uv_mutex_unlock(&kb5_census_mutex);
}
static void kb5_census_type_object(MVMThreadContext *tc, const char *function_name, MVMObject *obj,
        void *return_address) {
    char key[500];
    char caller[200];
    if (obj && !IS_CONCRETE(obj)) {
        Dl_info caller_info;
        if (dladdr(return_address, &caller_info) && caller_info.dli_fname) {
            const char *object_name = strrchr(caller_info.dli_fname, '/');
            snprintf(caller, sizeof(caller), "%s+0x%lx:%s", object_name ? object_name + 1 : caller_info.dli_fname,
                (unsigned long)((char *)return_address - (char *)caller_info.dli_fbase),
                caller_info.dli_sname ? caller_info.dli_sname : "?");
        }
        else {
            snprintf(caller, sizeof(caller), "jit");
        }
        snprintf(key, sizeof(key), "TYPEOBJ %s repr=%s type=%s caller=%s", function_name,
            REPR(obj)->name, MVM_6model_get_debug_name(tc, obj), caller);
        MVM_kb5_census(key);
    }
}
'''

# The setup above is single-threaded only in so far as kb5_census_on runs
# first on the main thread: every counted function is first reached while
# the VM starts, before any user thread exists.

TRACK_ANCHOR = '''    *offset_out = repr_data->attribute_offsets[slot];
    MVMSTable *flattened = repr_data->flattened_stables[slot];
'''
TRACK_ADDED = TRACK_ANCHOR + '''    { /* KB5-CENSUS */
        char kb5_key[200];
        if (flattened == NULL)
            snprintf(kb5_key, sizeof(kb5_key), "TRACKATTR repr=object bits=64");
        else if (flattened->REPR->ID == MVM_REPR_ID_P6int)
            snprintf(kb5_key, sizeof(kb5_key), "TRACKATTR repr=P6int bits=%d", (int)((MVMP6intREPRData *)flattened->REPR_data)->bits);
        else if (flattened->REPR->ID == MVM_REPR_ID_P6num)
            snprintf(kb5_key, sizeof(kb5_key), "TRACKATTR repr=P6num bits=%d", (int)((MVMP6numREPRData *)flattened->REPR_data)->bits);
        else
            snprintf(kb5_key, sizeof(kb5_key), "TRACKATTR repr=%s bits=-", flattened->REPR->name);
        MVM_kb5_census(kb5_key);
    }
'''
TRACK_DECL_ANCHOR = 'void MVM_p6opaque_attr_offset_and_arg_type(MVMThreadContext *tc, MVMObject *type,\n'
TRACK_DECL = 'void MVM_kb5_census(const char *key); ' + MARK + '\n'

COUNTED_PREFIXES = ('at_pos_', 'bind_pos_', 'push_', 'unshift_', 'pop_', 'shift_', 'at_key_',
                    'bind_key_')
COUNTED_NAMES = ('exists_key', 'delete_key', 'elems', 'pos_set_elems', 'pos_splice', 'exists_pos',
                 'pos_slice')


def counted(function_name):
    stem = function_name[len('MVM_repr_'):]
    if any(part in stem for part in ('multidim', '_2d_', '_3d_')):
        return False
    return stem in COUNTED_NAMES or any(stem.startswith(prefix) and len(stem) == len(prefix) + 1
                                       for prefix in COUNTED_PREFIXES)


def apply(export_dir):
    reprconv = export_dir / 'src/6model/reprconv.c'
    p6opaque = export_dir / 'src/6model/reprs/P6opaque.c'
    for path in (reprconv, p6opaque):
        if MARK in path.read_text():
            sys.exit('census-instrumentation.py: %s is already instrumented' % path)
        (path.parent / (path.name + '.kb5-census-orig')).write_text(path.read_text())
    text = reprconv.read_text()
    first_function = text.index('void MVM_repr_init(')
    text = text[:first_function] + CENSUS_C.lstrip('\n') + '\n' + text[first_function:]
    lines = text.split('\n')
    counted_count = 0
    output = []
    for line in lines:
        output.append(line)
        if line.endswith('{') and 'MVM_repr_' in line and '(MVMThreadContext *tc, MVMObject *' in line \
                and not line.startswith((' ', '\t', '/', 'static')):
            name = line[line.index('MVM_repr_'):line.index('(')]
            argument = line.split('(MVMThreadContext *tc, MVMObject *', 1)[1].split(',')[0].split(')')[0]
            if counted(name):
                output.append('    kb5_census_type_object(tc, "%s", %s, __builtin_return_address(0)); %s' % (name, argument, MARK))
                counted_count += 1
    reprconv.write_text('\n'.join(output))
    text = p6opaque.read_text()
    if text.count(TRACK_ANCHOR) != 1 or text.count(TRACK_DECL_ANCHOR) != 1:
        sys.exit('census-instrumentation.py: the anchors in P6opaque.c are not as at 240095695')
    text = text.replace(TRACK_DECL_ANCHOR, TRACK_DECL + TRACK_DECL_ANCHOR)
    text = text.replace(TRACK_ANCHOR, TRACK_ADDED)
    p6opaque.write_text(text)
    print('census-instrumentation.py: %d reprconv.c functions counted, P6opaque.c instrumented' % counted_count)


def remove(export_dir):
    for relative in ('src/6model/reprconv.c', 'src/6model/reprs/P6opaque.c'):
        path = export_dir / relative
        original = path.parent / (path.name + '.kb5-census-orig')
        if not original.exists():
            sys.exit('census-instrumentation.py: no %s' % original)
        path.write_text(original.read_text())
        original.unlink()
    print('census-instrumentation.py: removed')


if len(sys.argv) != 3 or sys.argv[1] not in ('apply', 'remove'):
    sys.exit('usage: census-instrumentation.py apply|remove EXPORT_DIR')
export_root = pathlib.Path(sys.argv[2]).resolve()
if (export_root / '.git').exists():
    sys.exit('census-instrumentation.py: %s is a checkout; give an export (git archive)' % export_root)
(apply if sys.argv[1] == 'apply' else remove)(export_root)
