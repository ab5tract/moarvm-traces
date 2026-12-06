#!/usr/bin/env python3
# apply-instrumentation.py MOARVM_DIR: the scratch instrumentation of the
# ported-bugs interlude's compose survey (plan Task 1 Step 4), applied to the
# working tree of MOARVM_DIR. It is never committed: `git diff` of the result
# is kept beside this file (instrumentation.patch) and the tree is put back
# with `git apply -R` of that patch.
#
# What it adds (C only; the scratch build is -Dzig-reprs=false):
#   - a byte `pb_flags` in MVMSTable's tail padding (the struct's size does
#     not change), with these bits:
#       1   composed      a compose with the REPR's key present returned
#       2   allocated     the REPR's `allocate` ran for the type
#       4   fast emitted  the specialiser emitted a fast allocation of the type
#       8   spec asked    get_storage_spec ran (P6int, P6num)
#       16  deserialized  deserialize_repr_data ran
#       32  direct        serialization.c allocated an object of the type
#                         without the REPR's `allocate`
#       64  flattened     P6opaque laid an attribute out from the type's spec
#   - a log (one line per event, appended with one write to the file named
#     by MVM_PB_COMPOSE_LOG; nothing is written when it is not set):
#       compose-begin / compose-end   of P6int, P6num and VMArray, with the
#                         flags, the state before and after, whether the
#                         REPR's key was present, and five frames of the
#                         caller
#       allocate-stub     the REPR's `allocate` ran on an STable without
#                         REPR data (first 50 per process)
#       flatten-stub      P6opaque asked a P6int/P6num STable without REPR
#                         data for its spec while it read a class (first 20
#                         per process and function)
#       splice-str-to-obj a splice of a string array into an object array
#                         with elements (first 50 per process with frames,
#                         then every 1000th)
#       splice-non-vmarray a splice from a source that is not a VMArray, with
#                         elements
# Exits 1, changing nothing, when a place it edits is not found exactly once.
import sys

moarvm_dir = sys.argv[1]
edits = {}

def edit(path, old, new, count=1):
    edits.setdefault(path, []).append((old, new, count))

# ---- MVMSTable: the flag byte.
edit('src/6model/6model.h',
     '''    MVMuint8 is_mixin_type;
};
''',
     '''    MVMuint8 is_mixin_type;

    /* PB survey (scratch instrumentation). */
    MVMuint8 pb_flags;
};
''')

# ---- The helper, in reprconv.
edit('src/6model/reprconv.h',
     'void MVM_repr_compose(MVMThreadContext *tc, MVMObject *type, MVMObject *obj);\n',
     '''void MVM_repr_compose(MVMThreadContext *tc, MVMObject *type, MVMObject *obj);
/* PB survey (scratch instrumentation). */
#define MVM_PB_COMPOSED      1
#define MVM_PB_ALLOCATED     2
#define MVM_PB_FAST_EMITTED  4
#define MVM_PB_SPEC_ASKED    8
#define MVM_PB_DESERIALIZED 16
#define MVM_PB_DIRECT_ALLOC 32
#define MVM_PB_FLATTENED    64
void MVM_pb_log(MVMThreadContext *tc, MVMSTable **st_address, MVMObject **object_address,
    const char *event, const char *detail, const char *state, MVMuint32 frame_count);
MVMObject * MVM_pb_allocate(MVMThreadContext *tc, MVMSTable *st);
''')
edit('src/6model/reprconv.c',
     '''void MVM_repr_compose(MVMThreadContext *tc, MVMObject *type, MVMObject *obj) {
''',
     '''/* PB survey (scratch instrumentation): one line per event, appended to the
 * file MVM_PB_COMPOSE_LOG names. The STable and the object are rooted while
 * the frames are described. */
#include <fcntl.h>
#include <unistd.h>
static int pb_log_fd = -2;
void MVM_pb_log(MVMThreadContext *tc, MVMSTable **st_address, MVMObject **object_address,
        const char *event, const char *detail, const char *state, MVMuint32 frame_count) {
    MVMSTable *st     = *st_address;
    MVMObject *object = object_address ? *object_address : NULL;
    char       line[3500];
    size_t     used;
    if (pb_log_fd == -2) {
        const char *path = getenv("MVM_PB_COMPOSE_LOG");
        pb_log_fd = path && *path ? open(path, O_WRONLY | O_CREAT | O_APPEND, 0644) : -1;
    }
    if (pb_log_fd < 0)
        return;
    used = snprintf(line, sizeof(line), "%d\\t%s\\t%s\\t%s\\t%p\\t%d\\t%s\\t%s\\t",
        (int)getpid(), event, st->REPR->name, st->debug_name ? st->debug_name : "",
        (void *)st, (int)st->pb_flags, detail, state);
    MVMROOT2(tc, st, object) {
        MVMFrame *frame = frame_count ? tc->cur_frame : NULL;
        MVMuint32 described = 0;
        MVMROOT(tc, frame) {
            while (frame != NULL && described < frame_count && used < sizeof(line) - 400) {
                char *frame_line = MVM_exception_backtrace_line(tc, frame, described,
                    tc->interp_cur_op ? *(tc->interp_cur_op) : NULL);
                char *text = frame_line;
                while (*text == ' ')
                    text++;
                used += snprintf(line + used, sizeof(line) - used, "%s%.380s",
                    described ? " <- " : "", text);
                MVM_free(frame_line);
                described++;
                frame = frame->caller;
            }
        }
    }
    if (used > sizeof(line) - 2)
        used = sizeof(line) - 2;
    line[used++] = '\\n';
    if (write(pb_log_fd, line, used) < 0)
        pb_log_fd = -1;
    *st_address = st;
    if (object_address)
        *object_address = object;
}
/* The `allocate` of P6int, P6num and VMArray in the scratch build. */
MVMObject * MVM_pb_allocate(MVMThreadContext *tc, MVMSTable *st) {
    static MVMuint32 stub_allocations = 0;
    if (!st->REPR_data && stub_allocations++ < 50)
        MVM_pb_log(tc, &st, NULL, "allocate-stub", "", "", 3);
    st->pb_flags |= MVM_PB_ALLOCATED;
    return MVM_gc_allocate_object(tc, st);
}

void MVM_repr_compose(MVMThreadContext *tc, MVMObject *type, MVMObject *obj) {
''')

# ---- P6int.
edit('src/6model/reprs/P6int.c',
     '''static const MVMStorageSpec * get_storage_spec(MVMThreadContext *tc, MVMSTable *st) {
    MVMP6intREPRData *repr_data = (MVMP6intREPRData *)st->REPR_data;
''',
     '''static const MVMStorageSpec * get_storage_spec(MVMThreadContext *tc, MVMSTable *st) {
    MVMP6intREPRData *repr_data = (MVMP6intREPRData *)st->REPR_data;
    st->pb_flags |= MVM_PB_SPEC_ASKED;
''')
edit('src/6model/reprs/P6int.c',
     '''static void compose(MVMThreadContext *tc, MVMSTable *st, MVMObject *info_hash) {
''',
     '''static void compose_inner(MVMThreadContext *tc, MVMSTable *st, MVMObject *info_hash);
static void pb_state(MVMSTable *st, char *state, size_t size) {
    MVMP6intREPRData *repr_data = (MVMP6intREPRData *)st->REPR_data;
    if (repr_data)
        snprintf(state, size, "bits=%d unsigned=%d", (int)repr_data->bits, (int)repr_data->is_unsigned);
    else
        snprintf(state, size, "no-repr-data");
}
static void compose(MVMThreadContext *tc, MVMSTable *st, MVMObject *info_hash) {
    char     state[64];
    MVMuint8 key_present = !MVM_is_null(tc, MVM_repr_at_key_o(tc, info_hash, tc->instance->str_consts.integer));
    pb_state(st, state, sizeof(state));
    MVM_pb_log(tc, &st, &info_hash, "compose-begin", key_present ? "key" : "no-key", state, 5);
    MVMROOT(tc, st) {
        compose_inner(tc, st, info_hash);
    }
    pb_state(st, state, sizeof(state));
    MVM_pb_log(tc, &st, NULL, "compose-end", key_present ? "key" : "no-key", state, 0);
    if (key_present)
        st->pb_flags |= MVM_PB_COMPOSED;
}
static void compose_inner(MVMThreadContext *tc, MVMSTable *st, MVMObject *info_hash) {
''')
edit('src/6model/reprs/P6int.c',
     '''static void deserialize_repr_data(MVMThreadContext *tc, MVMSTable *st, MVMSerializationReader *reader) {
''',
     '''static void deserialize_repr_data(MVMThreadContext *tc, MVMSTable *st, MVMSerializationReader *reader) {
    st->pb_flags |= MVM_PB_DESERIALIZED;
''')
edit('src/6model/reprs/P6int.c',
     '''                /* Turn into a sp_fastbox_i[_ic] instruction. */
''',
     '''                /* Turn into a sp_fastbox_i[_ic] instruction. */
                st->pb_flags |= MVM_PB_FAST_EMITTED;
''')
edit('src/6model/reprs/P6int.c',
     '''                /* Turn into a sp_fastbox_u[_ic] instruction. */
''',
     '''                /* Turn into a sp_fastbox_u[_ic] instruction. */
                st->pb_flags |= MVM_PB_FAST_EMITTED;
''')
edit('src/6model/reprs/P6int.c',
     '''    type_object_for,
    MVM_gc_allocate_object, /* serialization.c relies on this and the next line */
''',
     '''    type_object_for,
    MVM_pb_allocate, /* serialization.c relies on this and the next line */
''')

# ---- P6num.
edit('src/6model/reprs/P6num.c',
     '''static const MVMStorageSpec * get_storage_spec(MVMThreadContext *tc, MVMSTable *st) {
    MVMP6numREPRData *repr_data = (MVMP6numREPRData *)st->REPR_data;
''',
     '''static const MVMStorageSpec * get_storage_spec(MVMThreadContext *tc, MVMSTable *st) {
    MVMP6numREPRData *repr_data = (MVMP6numREPRData *)st->REPR_data;
    st->pb_flags |= MVM_PB_SPEC_ASKED;
''')
edit('src/6model/reprs/P6num.c',
     '''static void compose(MVMThreadContext *tc, MVMSTable *st, MVMObject *info_hash) {
''',
     '''static void compose_inner(MVMThreadContext *tc, MVMSTable *st, MVMObject *info_hash);
static void pb_state(MVMSTable *st, char *state, size_t size) {
    MVMP6numREPRData *repr_data = (MVMP6numREPRData *)st->REPR_data;
    if (repr_data)
        snprintf(state, size, "bits=%d", (int)repr_data->bits);
    else
        snprintf(state, size, "no-repr-data");
}
static void compose(MVMThreadContext *tc, MVMSTable *st, MVMObject *info_hash) {
    char     state[64];
    MVMuint8 key_present = !MVM_is_null(tc, MVM_repr_at_key_o(tc, info_hash, tc->instance->str_consts.float_str));
    pb_state(st, state, sizeof(state));
    MVM_pb_log(tc, &st, &info_hash, "compose-begin", key_present ? "key" : "no-key", state, 5);
    MVMROOT(tc, st) {
        compose_inner(tc, st, info_hash);
    }
    pb_state(st, state, sizeof(state));
    MVM_pb_log(tc, &st, NULL, "compose-end", key_present ? "key" : "no-key", state, 0);
    if (key_present)
        st->pb_flags |= MVM_PB_COMPOSED;
}
static void compose_inner(MVMThreadContext *tc, MVMSTable *st, MVMObject *info_hash) {
''')
edit('src/6model/reprs/P6num.c',
     '''static void deserialize_repr_data(MVMThreadContext *tc, MVMSTable *st, MVMSerializationReader *reader) {
''',
     '''static void deserialize_repr_data(MVMThreadContext *tc, MVMSTable *st, MVMSerializationReader *reader) {
    st->pb_flags |= MVM_PB_DESERIALIZED;
''')
edit('src/6model/reprs/P6num.c',
     '''                /* Prepend a fastcreate instruction. */
''',
     '''                /* Prepend a fastcreate instruction. */
                st->pb_flags |= MVM_PB_FAST_EMITTED;
''')
edit('src/6model/reprs/P6num.c',
     '''    type_object_for,
    MVM_gc_allocate_object,
''',
     '''    type_object_for,
    MVM_pb_allocate,
''')

# ---- VMArray.
edit('src/6model/reprs/VMArray.c',
     '''static void compose(MVMThreadContext *tc, MVMSTable *st, MVMObject *info_hash) {
''',
     '''static void compose_inner(MVMThreadContext *tc, MVMSTable *st, MVMObject *info_hash);
static void pb_state(MVMSTable *st, char *state, size_t size) {
    MVMArrayREPRData *repr_data = (MVMArrayREPRData *)st->REPR_data;
    if (repr_data)
        snprintf(state, size, "slot_type=%d elem_size=%d elem_type=%s", (int)repr_data->slot_type,
            (int)repr_data->elem_size, repr_data->elem_type ? "set" : "null");
    else
        snprintf(state, size, "no-repr-data");
}
static void compose(MVMThreadContext *tc, MVMSTable *st, MVMObject *info_hash) {
    char       state[96];
    MVMObject *array_info  = MVM_repr_at_key_o(tc, info_hash, tc->instance->str_consts.array);
    MVMuint8   key_present = !MVM_is_null(tc, array_info)
        && !MVM_is_null(tc, MVM_repr_at_key_o(tc, array_info, tc->instance->str_consts.type));
    pb_state(st, state, sizeof(state));
    MVM_pb_log(tc, &st, &info_hash, "compose-begin", key_present ? "key" : "no-key", state, 5);
    MVMROOT(tc, st) {
        compose_inner(tc, st, info_hash);
    }
    pb_state(st, state, sizeof(state));
    MVM_pb_log(tc, &st, NULL, "compose-end", key_present ? "key" : "no-key", state, 0);
    if (key_present)
        st->pb_flags |= MVM_PB_COMPOSED;
}
static void compose_inner(MVMThreadContext *tc, MVMSTable *st, MVMObject *info_hash) {
''')
edit('src/6model/reprs/VMArray.c',
     '''        if (REPR(from)->ID != MVM_REPR_ID_VMArray)
            MVM_exception_throw_adhoc(tc,
''',
     '''        if (REPR(from)->ID != MVM_REPR_ID_VMArray)
            MVM_pb_log(tc, &st, &from, "splice-non-vmarray", REPR(from)->name, "", 5);
        if (REPR(from)->ID != MVM_REPR_ID_VMArray)
            MVM_exception_throw_adhoc(tc,
''')
edit('src/6model/reprs/VMArray.c',
     '''        s_kind = slot_type_to_kind(s_repr_data->slot_type);
        d_kind = slot_type_to_kind(repr_data->slot_type);
        if (s_kind != d_kind
''',
     '''        s_kind = slot_type_to_kind(s_repr_data->slot_type);
        d_kind = slot_type_to_kind(repr_data->slot_type);
        if (s_kind == MVM_reg_str && d_kind == MVM_reg_obj) {
            static MVMuint32 string_to_object_splices = 0;
            MVMuint32 seen = string_to_object_splices++;
            if (seen < 50 || seen % 1000 == 0) {
                MVMROOT(tc, root) {
                    MVM_pb_log(tc, &st, &from, "splice-str-to-obj", seen < 50 ? "frames" : "every-1000th", "", seen < 50 ? 5 : 0);
                }
                /* The array may have moved. */
                body = (MVMArrayBody *)OBJECT_BODY(root);
            }
        }
        if (s_kind != d_kind
''')
edit('src/6model/reprs/VMArray.c',
     '''static void deserialize_repr_data(MVMThreadContext *tc, MVMSTable *st, MVMSerializationReader *reader) {
''',
     '''static void deserialize_repr_data(MVMThreadContext *tc, MVMSTable *st, MVMSerializationReader *reader) {
    st->pb_flags |= MVM_PB_DESERIALIZED;
''')
edit('src/6model/reprs/VMArray.c',
     '''            ins->info                = MVM_op_get_op(MVM_OP_sp_fastcreate);
            ins->operands            = MVM_spesh_alloc(tc, g, 3 * sizeof(MVMSpeshOperand));
            ins->operands[0]         = target;
            ins->operands[1].lit_i16 = sizeof(MVMArray);
''',
     '''            st->pb_flags |= MVM_PB_FAST_EMITTED;
            ins->info                = MVM_op_get_op(MVM_OP_sp_fastcreate);
            ins->operands            = MVM_spesh_alloc(tc, g, 3 * sizeof(MVMSpeshOperand));
            ins->operands[0]         = target;
            ins->operands[1].lit_i16 = sizeof(MVMArray);
''')
edit('src/6model/reprs/VMArray.c',
     '''    type_object_for,
    MVM_gc_allocate_object, /* serialization.c relies on this and the next line */
''',
     '''    type_object_for,
    MVM_pb_allocate, /* serialization.c relies on this and the next line */
''')

# ---- The specialiser's slurpy array.
edit('src/spesh/args.c',
     '''                MVMSpeshOperand target    = param_sp_ins->operands[0];
                param_sp_ins->info        = MVM_op_get_op(MVM_OP_sp_fastcreate);
''',
     '''                MVMSpeshOperand target    = param_sp_ins->operands[0];
                STABLE(array_type)->pb_flags |= MVM_PB_FAST_EMITTED;
                param_sp_ins->info        = MVM_op_get_op(MVM_OP_sp_fastcreate);
''')

# ---- serialization.c: the allocations that do not go through `allocate`.
edit('src/6model/serialization.c',
     '''    MVMObject *result = MVM_gc_allocate_object(tc, STABLE(tc->instance->boot_types.BOOTArray));
''',
     '''    MVMObject *result = MVM_gc_allocate_object(tc, STABLE(tc->instance->boot_types.BOOTArray));
    STABLE(tc->instance->boot_types.BOOTArray)->pb_flags |= MVM_PB_DIRECT_ALLOC;
''')
edit('src/6model/serialization.c',
     '''    MVMObject *result = MVM_gc_allocate_object(tc, STABLE(tc->instance->boot_types.BOOTIntArray));
''',
     '''    MVMObject *result = MVM_gc_allocate_object(tc, STABLE(tc->instance->boot_types.BOOTIntArray));
    STABLE(tc->instance->boot_types.BOOTIntArray)->pb_flags |= MVM_PB_DIRECT_ALLOC;
''')
edit('src/6model/serialization.c',
     '''    MVMObject *result = MVM_gc_allocate_object(tc, STABLE(tc->instance->boot_types.BOOTStrArray));
''',
     '''    MVMObject *result = MVM_gc_allocate_object(tc, STABLE(tc->instance->boot_types.BOOTStrArray));
    STABLE(tc->instance->boot_types.BOOTStrArray)->pb_flags |= MVM_PB_DIRECT_ALLOC;
''')
edit('src/6model/serialization.c',
     '''                result = MVM_gc_allocate_object(tc, STABLE(tc->instance->boot_types.BOOTInt));
''',
     '''                result = MVM_gc_allocate_object(tc, STABLE(tc->instance->boot_types.BOOTInt));
                STABLE(tc->instance->boot_types.BOOTInt)->pb_flags |= MVM_PB_DIRECT_ALLOC;
''')

# ---- P6opaque: what it lays out from a flattened type's spec.
edit('src/6model/reprs/P6opaque.c',
     '''                    MVM_ASSIGN_REF(tc, &(st->header), repr_data->flattened_stables[cur_slot], STABLE(type));
''',
     '''                    MVM_ASSIGN_REF(tc, &(st->header), repr_data->flattened_stables[cur_slot], STABLE(type));
                    STABLE(type)->pb_flags |= MVM_PB_FLATTENED;
''')
edit('src/6model/reprs/P6opaque.c',
     '''            MVMSTable *st = MVM_serialization_read_stable_ref(tc, reader);
            const MVMStorageSpec *ss = st->REPR->get_storage_spec(tc, st);
''',
     '''            MVMSTable *st = MVM_serialization_read_stable_ref(tc, reader);
            const MVMStorageSpec *ss = st->REPR->get_storage_spec(tc, st);
            st->pb_flags |= MVM_PB_FLATTENED;
            if (!st->REPR_data && (st->REPR->ID == MVM_REPR_ID_P6int || st->REPR->ID == MVM_REPR_ID_P6num)) {
                static MVMuint32 stubs_logged = 0;
                if (stubs_logged++ < 20)
                    MVM_pb_log(tc, &st, NULL, "flatten-stub", "deserialize_stable_size", "", 0);
            }
''')
edit('src/6model/reprs/P6opaque.c',
     '''            MVMSTable *cur_st = repr_data->flattened_stables[i];
            const MVMStorageSpec *spec = cur_st->REPR->get_storage_spec(tc, cur_st);
            /* Set up flags for initialization and GC. */
''',
     '''            MVMSTable *cur_st = repr_data->flattened_stables[i];
            const MVMStorageSpec *spec = cur_st->REPR->get_storage_spec(tc, cur_st);
            cur_st->pb_flags |= MVM_PB_FLATTENED;
            if (!cur_st->REPR_data && (cur_st->REPR->ID == MVM_REPR_ID_P6int || cur_st->REPR->ID == MVM_REPR_ID_P6num)) {
                static MVMuint32 stubs_logged = 0;
                if (stubs_logged++ < 20)
                    MVM_pb_log(tc, &cur_st, NULL, "flatten-stub", "deserialize_repr_data", "", 0);
            }
            /* Set up flags for initialization and GC. */
''')

texts = {}
for path, path_edits in edits.items():
    text = open(moarvm_dir + '/' + path).read()
    for old, new, count in path_edits:
        if text.count(old) != count:
            sys.exit('%s: %d occurrences (wanted %d) of:\n%s' % (path, text.count(old), count, old))
        text = text.replace(old, new)
    texts[path] = text
for path, text in texts.items():
    open(moarvm_dir + '/' + path, 'w').write(text)
    print('edited', path)
