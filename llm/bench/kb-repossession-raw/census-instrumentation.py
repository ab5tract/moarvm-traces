#!/usr/bin/env python3
# census-instrumentation.py apply|remove: uncommitted instrumentation of
# src/6model/serialization.c and src/6model/reprs/P6opaque.c for Step 0 of
# Task 2 of "the other known bugs" (kb-repossession-proposal.md). Run from
# the MoarVM checkout; "remove" restores the two files' text exactly.
#
# The census. With MVM_KB2_CENSUS=<file> in the environment a process
# appends one tab-separated line to <file> (one write(2) each, O_APPEND) for
#   ST    every STable that deserialize_stable reads while it is being
#         repossessed: the reader's description, the REPR, the debug name,
#         whether the STable had REPR data, whether the REPR data read
#         differs from what it had (rendered as text before the free and
#         after deserialize_repr_data: for P6int and P6num width and
#         signedness, for the arrays the element type and kind, for
#         P6opaque the slots, their offsets and flattened types, then the
#         name map and the rest), what else of the row changed, and what
#         happened between the free of the old REPR data and the store of
#         the new ("the window"): STables and objects stubbed, STables and
#         objects read, how many of those objects are of the STable in the
#         window, references to the STable in the window that were
#         resolved, demands on a serialization context, and how many of
#         them took a mutex the thread did not hold (a point where a
#         collection started by another thread can run)
#   OBJ   every object repossessed: REPR, debug name, the sizes, whether its
#         type changes
#   BODY  every call of P6opaque's allocate_replaced_body: the sizes, how
#         many bytes the copy reads and how many the source and the new
#         block have
# The window counters are thread-local plain integers: a census.
#
# Two hooks for the reproductions, off unless the variable is set:
#   MVM_KB2_WINDOW_GC=<debug name>   in the window of the repossessed STable
#         with that debug name the thread marks itself blocked, as a mutex
#         it does not hold would make it, and stays so until another thread
#         has started a collection; it then joins as a blocked thread does.
#   MVM_KB2_WINDOW_NOTE=1            prints to stderr: the window's counters
#         when it closes; at once, each use of the STable whose window is
#         open (an object of it stubbed or read, a reference to it resolved);
#         the sizes of each allocate_replaced_body.
import sys

serialization_path = 'src/6model/serialization.c'
p6opaque_path = 'src/6model/reprs/P6opaque.c'

helpers = r'''#include <moar.h>
#include <sha1.h>
/* KB2-CENSUS begin (uncommitted instrumentation) */
#include <stdio.h>
#include <stdarg.h>
#include <unistd.h>
#include <fcntl.h>
#define KB2_MAX_WINDOWS 32
#define KB2_TEXT 6000
#define KB2_NO_UNBOX_SLOT 0xFFFF /* MVM_P6OPAQUE_NO_UNBOX_SLOT of P6opaque.c */
typedef struct {
    MVMSTable *st;
    unsigned stubbed_stables, stubbed_objects, read_stables, read_objects;
    unsigned refs_to_window_stable, objects_stubbed_of_window_stable, objects_read_of_window_stable;
    unsigned demands, blocking_locks;
} KB2Window;
static __thread KB2Window kb2_windows[KB2_MAX_WINDOWS];
static __thread int kb2_window_depth;
typedef struct {
    int   was_repossessed;
    int   had_repr_data;
    char *debug_name;
    char *layout_text;
    char *names_text;
    char *other_text;
    MVMObject *what, *who;
    MVMuint8  mode_flags;
    MVMuint16 type_check_cache_length;
} KB2Snapshot;

void MVM_kb2_log(const char *format, ...) {
    static int log_fd = -2;
    char line[3 * KB2_TEXT + 2048];
    int length;
    va_list arguments;
    if (log_fd == -2) {
        const char *census_path = getenv("MVM_KB2_CENSUS");
        log_fd = census_path ? open(census_path, O_WRONLY | O_APPEND | O_CREAT, 0644) : -1;
    }
    if (log_fd < 0)
        return;
    length = snprintf(line, sizeof(line), "%d\t", (int)getpid());
    va_start(arguments, format);
    length += vsnprintf(line + length, sizeof(line) - length, format, arguments);
    va_end(arguments);
    if (length >= (int)sizeof(line)) {
        length = sizeof(line) - 1;
        line[length - 1] = '\n';
    }
    if (write(log_fd, line, length) < 0)
        log_fd = -1;
}
static int kb2_census_on(void) {
    static int census_on = -1;
    if (census_on < 0)
        census_on = getenv("MVM_KB2_CENSUS") || getenv("MVM_KB2_WINDOW_NOTE") ? 1 : 0;
    return census_on;
}
static void kb2_append(char *text, const char *format, ...) {
    size_t used = strlen(text);
    va_list arguments;
    if (used >= KB2_TEXT - 1)
        return;
    va_start(arguments, format);
    vsnprintf(text + used, KB2_TEXT - used, format, arguments);
    va_end(arguments);
}
static const char * kb2_name(MVMSTable *st) {
    return st && st->debug_name ? st->debug_name : "<no name>";
}
/* Renders the REPR data of an STable as text: what lays memory out in
 * layout_text, P6opaque's name map in names_text, the rest in other_text. */
static void kb2_render(MVMThreadContext *tc, MVMSTable *st, char *layout_text, char *names_text, char *other_text) {
    layout_text[0] = names_text[0] = other_text[0] = 0;
    if (!st->REPR_data) {
        kb2_append(layout_text, "none");
        return;
    }
    switch (st->REPR->ID) {
        case MVM_REPR_ID_P6int: {
            MVMP6intREPRData *repr_data = (MVMP6intREPRData *)st->REPR_data;
            kb2_append(layout_text, "bits=%d unsigned=%d", repr_data->bits, repr_data->is_unsigned);
            break;
        }
        case MVM_REPR_ID_P6num: {
            MVMP6numREPRData *repr_data = (MVMP6numREPRData *)st->REPR_data;
            kb2_append(layout_text, "bits=%d", repr_data->bits);
            break;
        }
        case MVM_REPR_ID_VMArray: {
            MVMArrayREPRData *repr_data = (MVMArrayREPRData *)st->REPR_data;
            kb2_append(layout_text, "kind=%d elem_size=%d", (int)repr_data->slot_type, (int)repr_data->elem_size);
            kb2_append(other_text, "elem_type=%p(%s)", (void *)repr_data->elem_type,
                repr_data->elem_type ? kb2_name(STABLE(repr_data->elem_type)) : "null");
            break;
        }
        case MVM_REPR_ID_MultiDimArray: {
            MVMMultiDimArrayREPRData *repr_data = (MVMMultiDimArrayREPRData *)st->REPR_data;
            kb2_append(layout_text, "dimensions=%d kind=%d elem_size=%d", (int)repr_data->num_dimensions,
                (int)repr_data->slot_type, (int)repr_data->elem_size);
            kb2_append(other_text, "elem_type=%p(%s)", (void *)repr_data->elem_type,
                repr_data->elem_type ? kb2_name(STABLE(repr_data->elem_type)) : "null");
            break;
        }
        case MVM_REPR_ID_MVMCArray: {
            MVMCArrayREPRData *repr_data = (MVMCArrayREPRData *)st->REPR_data;
            kb2_append(layout_text, "elem_size=%d elem_kind=%d", (int)repr_data->elem_size, (int)repr_data->elem_kind);
            kb2_append(other_text, "elem_type=%p", (void *)repr_data->elem_type);
            break;
        }
        case MVM_REPR_ID_NativeRef: {
            MVMNativeRefREPRData *repr_data = (MVMNativeRefREPRData *)st->REPR_data;
            kb2_append(layout_text, "primitive_type=%d ref_kind=%d unsigned=%d", (int)repr_data->primitive_type,
                (int)repr_data->ref_kind, (int)repr_data->is_unsigned);
            break;
        }
        case MVM_REPR_ID_MVMCStruct: {
            MVMCStructREPRData *repr_data = (MVMCStructREPRData *)st->REPR_data;
            kb2_append(layout_text, "struct_size=%d attributes=%d", (int)repr_data->struct_size, (int)repr_data->num_attributes);
            break;
        }
        case MVM_REPR_ID_P6opaque: {
            MVMP6opaqueREPRData *repr_data = (MVMP6opaqueREPRData *)st->REPR_data;
            MVMuint16 slot;
            kb2_append(layout_text, "slots=%d marks=%d:", (int)repr_data->num_attributes, (int)repr_data->gc_obj_mark_offsets_count);
            for (slot = 0; slot < repr_data->num_attributes; slot++) {
                MVMSTable *flattened = repr_data->flattened_stables[slot];
                if (flattened) {
                    const MVMStorageSpec *spec = flattened->REPR->get_storage_spec(tc, flattened);
                    kb2_append(layout_text, " %d@%d=%p(%s,%s,%d)", (int)slot, (int)repr_data->attribute_offsets[slot],
                        (void *)flattened, flattened->REPR->name, kb2_name(flattened), (int)spec->bits);
                }
                else {
                    kb2_append(layout_text, " %d@%d=obj", (int)slot, (int)repr_data->attribute_offsets[slot]);
                }
            }
            if (repr_data->name_to_index_mapping) {
                MVMP6opaqueNameMap *map_entry = repr_data->name_to_index_mapping;
                while (map_entry->class_key) {
                    MVMuint32 attribute;
                    kb2_append(names_text, "[%p:", (void *)map_entry->class_key);
                    for (attribute = 0; attribute < map_entry->num_attrs; attribute++) {
                        char *attribute_name = MVM_string_utf8_encode_C_string(tc, map_entry->names[attribute]);
                        kb2_append(names_text, " %s@%d", attribute_name, (int)map_entry->slots[attribute]);
                        MVM_free(attribute_name);
                    }
                    kb2_append(names_text, "]");
                    map_entry++;
                }
            }
            kb2_append(other_text, "mi=%d pos_del=%d ass_del=%d unbox=%d,%d,%d,%d", (int)repr_data->mi,
                (int)repr_data->pos_del_slot, (int)repr_data->ass_del_slot, (int)repr_data->unbox_int_slot,
                (int)repr_data->unbox_uint_slot, (int)repr_data->unbox_num_slot, (int)repr_data->unbox_str_slot);
            if (repr_data->unbox_slots) {
                MVMuint32 repr_id;
                kb2_append(other_text, " unbox_slots=");
                for (repr_id = 0; repr_id < MVM_REPR_MAX_COUNT; repr_id++)
                    if (repr_data->unbox_slots[repr_id] != KB2_NO_UNBOX_SLOT)
                        kb2_append(other_text, "%d:%d,", (int)repr_id, (int)repr_data->unbox_slots[repr_id]);
            }
            if (repr_data->auto_viv_values) {
                kb2_append(other_text, " auto_viv=");
                for (slot = 0; slot < repr_data->num_attributes; slot++)
                    kb2_append(other_text, "%p,", (void *)repr_data->auto_viv_values[slot]);
            }
            break;
        }
        default:
            kb2_append(layout_text, "present");
            break;
    }
}
static char * kb2_reader_description(MVMThreadContext *tc, MVMSerializationReader *reader) {
    MVMString *description = reader->root.sc->body->description;
    if (!description)
        description = reader->root.sc->body->handle;
    if (!description) {
        char *no_description = MVM_malloc(8);
        strcpy(no_description, "<none>");
        return no_description;
    }
    return MVM_string_utf8_encode_C_string(tc, description);
}
static void kb2_snapshot_take(MVMThreadContext *tc, MVMSTable *st, KB2Snapshot *snapshot) {
    char layout_text[KB2_TEXT], names_text[KB2_TEXT], other_text[KB2_TEXT];
    snapshot->was_repossessed = st->being_repossessed;
    if (!snapshot->was_repossessed)
        return;
    snapshot->debug_name = strdup(kb2_name(st));
    if (!kb2_census_on())
        return;
    kb2_render(tc, st, layout_text, names_text, other_text);
    snapshot->had_repr_data = st->REPR_data != NULL;
    snapshot->layout_text   = strdup(layout_text);
    snapshot->names_text    = strdup(names_text);
    snapshot->other_text    = strdup(other_text);
    snapshot->what          = st->WHAT;
    snapshot->who           = st->WHO;
    snapshot->mode_flags    = st->mode_flags;
    snapshot->type_check_cache_length = st->type_check_cache_length;
}
/* The window opens: the old REPR data has just been freed. */
static void kb2_window_open(MVMThreadContext *tc, MVMSTable *st, KB2Snapshot *snapshot, const char *debug_name) {
    const char *wanted_name = getenv("MVM_KB2_WINDOW_GC");
    if (!snapshot->was_repossessed)
        return;
    if (kb2_window_depth < KB2_MAX_WINDOWS) {
        memset(&kb2_windows[kb2_window_depth], 0, sizeof(KB2Window));
        kb2_windows[kb2_window_depth].st = st;
    }
    kb2_window_depth++;
    if (wanted_name && strcmp(wanted_name, debug_name) == 0) {
        AO_t seen_collections = MVM_load(&tc->instance->gc_seq_number);
        fprintf(stderr, "KB2 hook: in the window of %s (REPR %s), blocked until another thread starts a collection\n",
            debug_name, st->REPR->name);
        MVM_gc_mark_thread_blocked(tc);
        while (MVM_load(&tc->instance->gc_seq_number) == seen_collections)
            usleep(1000);
        MVM_gc_mark_thread_unblocked(tc);
        fprintf(stderr, "KB2 hook: a collection has run in the window of %s\n", debug_name);
    }
}
#define KB2_COUNT(field) do { \
    int kb2_level; \
    for (kb2_level = 0; kb2_level < kb2_window_depth && kb2_level < KB2_MAX_WINDOWS; kb2_level++) \
        kb2_windows[kb2_level].field++; \
} while (0)
#define KB2_COUNT_FOR(stable, field) do { \
    int kb2_level; \
    for (kb2_level = 0; kb2_level < kb2_window_depth && kb2_level < KB2_MAX_WINDOWS; kb2_level++) \
        if (kb2_windows[kb2_level].st == (stable)) \
            kb2_windows[kb2_level].field++; \
} while (0)
/* With MVM_KB2_WINDOW_NOTE: says at once that something uses an STable
 * whose window is open (a program may not live to see the window close). */
static void kb2_note_window_use(MVMSTable *stable, const char *what) {
    int kb2_level;
    if (kb2_window_depth <= 0 || !getenv("MVM_KB2_WINDOW_NOTE"))
        return;
    for (kb2_level = 0; kb2_level < kb2_window_depth && kb2_level < KB2_MAX_WINDOWS; kb2_level++)
        if (kb2_windows[kb2_level].st == stable)
            fprintf(stderr, "KB2 in the window of an STable of REPR %s (its old REPR data is freed, the new not stored): %s\n",
                stable->REPR->name, what);
}
static void kb2_note_demand(MVMThreadContext *tc, MVMSerializationContext *sc) {
    if (kb2_window_depth > 0) {
        MVMReentrantMutex *mutex = (MVMReentrantMutex *)sc->body->mutex;
        KB2_COUNT(demands);
        if (MVM_load(&mutex->body.holder_id) != tc->thread_id)
            KB2_COUNT(blocking_locks);
    }
}
/* The window closes: deserialize_repr_data has stored the new REPR data. */
static void kb2_window_close(MVMThreadContext *tc, MVMSerializationReader *reader, MVMSTable *st, KB2Snapshot *snapshot) {
    char layout_text[KB2_TEXT], names_text[KB2_TEXT], other_text[KB2_TEXT];
    KB2Window window;
    char *description;
    int layout_differs, names_differ, other_differs;
    if (!snapshot->was_repossessed)
        return;
    kb2_window_depth--;
    if (!kb2_census_on()) {
        free(snapshot->debug_name);
        return;
    }
    memset(&window, 0, sizeof(window));
    if (kb2_window_depth < KB2_MAX_WINDOWS)
        window = kb2_windows[kb2_window_depth];
    kb2_render(tc, st, layout_text, names_text, other_text);
    layout_differs = strcmp(layout_text, snapshot->layout_text) != 0;
    names_differ   = strcmp(names_text, snapshot->names_text) != 0;
    other_differs  = strcmp(other_text, snapshot->other_text) != 0;
    description = kb2_reader_description(tc, reader);
    MVM_kb2_log("ST\t%s\t%s\t%s\thad_repr_data=%d\tlayout_differs=%d\tnames_differ=%d\tother_differs=%d\t"
        "row: what_changed=%d who_changed=%d name_changed=%d mode=%d>%d type_check_cache=%d>%d size=%d\t"
        "window: stubbed_stables=%u stubbed_objects=%u read_stables=%u read_objects=%u refs_to_window_stable=%u "
        "objects_stubbed_of_window_stable=%u objects_read_of_window_stable=%u demands=%u blocking_locks=%u\t%s%s%s%s%s%s%s%s%s%s%s%s\n",
        description, st->REPR->name, snapshot->debug_name, snapshot->had_repr_data,
        layout_differs, names_differ, other_differs,
        st->WHAT != snapshot->what, st->WHO != snapshot->who, strcmp(kb2_name(st), snapshot->debug_name) != 0,
        (int)snapshot->mode_flags, (int)st->mode_flags, (int)snapshot->type_check_cache_length, (int)st->type_check_cache_length,
        (int)st->size,
        window.stubbed_stables, window.stubbed_objects, window.read_stables, window.read_objects,
        window.refs_to_window_stable, window.objects_stubbed_of_window_stable, window.objects_read_of_window_stable,
        window.demands, window.blocking_locks,
        layout_differs ? "old layout: " : "", layout_differs ? snapshot->layout_text : "",
        layout_differs ? " | new layout: " : "", layout_differs ? layout_text : "",
        names_differ ? " | old names: " : "", names_differ ? snapshot->names_text : "",
        names_differ ? " | new names: " : "", names_differ ? names_text : "",
        other_differs ? " | old other: " : "", other_differs ? snapshot->other_text : "",
        other_differs ? " | new other: " : "", other_differs ? other_text : "");
    if (getenv("MVM_KB2_WINDOW_NOTE"))
        fprintf(stderr, "KB2 window of %s (REPR %s): stubbed_stables=%u stubbed_objects=%u read_stables=%u read_objects=%u "
            "refs_to_window_stable=%u objects_stubbed_of_window_stable=%u objects_read_of_window_stable=%u demands=%u blocking_locks=%u\n",
            snapshot->debug_name, st->REPR->name,
            window.stubbed_stables, window.stubbed_objects, window.read_stables, window.read_objects,
            window.refs_to_window_stable, window.objects_stubbed_of_window_stable, window.objects_read_of_window_stable,
            window.demands, window.blocking_locks);
    MVM_free(description);
    free(snapshot->debug_name);
    free(snapshot->layout_text);
    free(snapshot->names_text);
    free(snapshot->other_text);
}
static void kb2_note_object_repossession(MVMThreadContext *tc, MVMSerializationReader *reader, MVMObject *orig_obj, MVMSTable *updated_st) {
    char *description;
    if (!kb2_census_on())
        return;
    description = kb2_reader_description(tc, reader);
    MVM_kb2_log("OBJ\t%s\t%s\t%s\tconcrete=%d\theader_size=%d\tst_size=%d\tupdated_st_size=%d\ttype_changes=%d\tupdated_type=%s\n",
        description, REPR(orig_obj)->name, kb2_name(STABLE(orig_obj)), IS_CONCRETE(orig_obj) ? 1 : 0,
        (int)orig_obj->header.size, (int)STABLE(orig_obj)->size, (int)updated_st->size,
        updated_st != STABLE(orig_obj), kb2_name(updated_st));
    MVM_free(description);
}
/* KB2-CENSUS end */
'''

serialization_pieces = [
("""#include <moar.h>
#include <sha1.h>
""", helpers),
("""MVMSTable * MVM_serialization_read_stable_ref(MVMThreadContext *tc, MVMSerializationReader *reader) {
    MVMint32 idx;
    MVMSerializationContext *sc = read_locate_sc_and_index(tc, reader, &idx);
    return MVM_sc_get_stable(tc, sc, idx);
}
""", """MVMSTable * MVM_serialization_read_stable_ref(MVMThreadContext *tc, MVMSerializationReader *reader) {
    MVMint32 idx;
    MVMSerializationContext *sc = read_locate_sc_and_index(tc, reader, &idx);
    MVMSTable *kb2_stable = MVM_sc_get_stable(tc, sc, idx); /* KB2-CENSUS */
    KB2_COUNT_FOR(kb2_stable, refs_to_window_stable); /* KB2-CENSUS */
    kb2_note_window_use(kb2_stable, "a reference to the STable is resolved for a REPR that reads serialized data"); /* KB2-CENSUS */
    return kb2_stable; /* KB2-CENSUS */
}
"""),
("""    /* Check we don't already have the STable (due to repossession). */
    MVMSTable *st = MVM_sc_try_get_stable(tc, reader->root.sc, i);
    if (!st) {
""", """    /* Check we don't already have the STable (due to repossession). */
    MVMSTable *st = MVM_sc_try_get_stable(tc, reader->root.sc, i);
    KB2_COUNT(stubbed_stables); /* KB2-CENSUS */
    if (!st) {
"""),
("""    MVMint32 concrete;
    MVMSTable *st = read_object_table_entry(tc, reader, i, &concrete);

    /* Allocate and store stub object, unless it's already there due to a
     * repossession. */
    MVMObject *obj = MVM_sc_try_get_object(tc, reader->root.sc, i);
""", """    MVMint32 concrete;
    MVMSTable *st = read_object_table_entry(tc, reader, i, &concrete);

    /* Allocate and store stub object, unless it's already there due to a
     * repossession. */
    MVMObject *obj = MVM_sc_try_get_object(tc, reader->root.sc, i);
    KB2_COUNT(stubbed_objects); /* KB2-CENSUS */
    KB2_COUNT_FOR(st, objects_stubbed_of_window_stable); /* KB2-CENSUS */
    kb2_note_window_use(st, "an object of the type is stubbed"); /* KB2-CENSUS */
"""),
("""    char *st_table_row = reader->root.stables_table + i * STABLES_TABLE_ENTRY_SIZE;
    MVMuint8 flags;
    MVMuint8 mode;

    /* Set STable read position, and set current read buffer to the correct thing. */
""", """    char *st_table_row = reader->root.stables_table + i * STABLES_TABLE_ENTRY_SIZE;
    MVMuint8 flags;
    MVMuint8 mode;
    KB2Snapshot kb2_snapshot; /* KB2-CENSUS */
    KB2_COUNT(read_stables); /* KB2-CENSUS */
    kb2_snapshot_take(tc, st, &kb2_snapshot); /* KB2-CENSUS */

    /* Set STable read position, and set current read buffer to the correct thing. */
"""),
("""        MVM_free_null(st->debug_name);
        st->being_repossessed = 0;
    }

    /* Read the HOW, WHAT and WHO. */
""", """        MVM_free_null(st->debug_name);
        st->being_repossessed = 0;
    }
    kb2_window_open(tc, st, &kb2_snapshot, kb2_snapshot.was_repossessed ? kb2_snapshot.debug_name : ""); /* KB2-CENSUS */

    /* Read the HOW, WHAT and WHO. */
"""),
("""    if (st->REPR->deserialize_repr_data)
        st->REPR->deserialize_repr_data(tc, st, reader);

    /* Call post deserialize handlerse. */
""", """    if (st->REPR->deserialize_repr_data)
        st->REPR->deserialize_repr_data(tc, st, reader);
    kb2_window_close(tc, reader, st, &kb2_snapshot); /* KB2-CENSUS */

    /* Call post deserialize handlerse. */
"""),
("""        /* Delegate to its deserialization REPR function. */
        reader->current_object = obj;
""", """        KB2_COUNT(read_objects); /* KB2-CENSUS */
        KB2_COUNT_FOR(STABLE(obj), objects_read_of_window_stable); /* KB2-CENSUS */
        kb2_note_window_use(STABLE(obj), "an object of the type is read (the REPR's deserialize)"); /* KB2-CENSUS */
        /* Delegate to its deserialization REPR function. */
        reader->current_object = obj;
"""),
("""    /* Obtain lock and check we didn't lose a race to deserialize this
     * object. */
    MVMSerializationReader *sr = sc->body->sr;
""", """    /* Obtain lock and check we didn't lose a race to deserialize this
     * object. */
    MVMSerializationReader *sr = sc->body->sr;
    kb2_note_demand(tc, sc); /* KB2-CENSUS */
"""),
("""    /* Obtain lock and ensure we didn't lose a race to deserialize this
     * STable. */
    MVMSerializationReader *sr = sc->body->sr;
""", """    /* Obtain lock and ensure we didn't lose a race to deserialize this
     * STable. */
    MVMSerializationReader *sr = sc->body->sr;
    kb2_note_demand(tc, sc); /* KB2-CENSUS */
"""),
("""    /* Obtain lock and ensure we didn't lose a race to deserialize this
     * code object. */
    MVMSerializationReader *sr = sc->body->sr;
""", """    /* Obtain lock and ensure we didn't lose a race to deserialize this
     * code object. */
    MVMSerializationReader *sr = sc->body->sr;
    kb2_note_demand(tc, sc); /* KB2-CENSUS */
"""),
("""        updated_st = read_object_table_entry(tc, reader, slot, NULL);
        if (updated_st != orig_obj->st)
""", """        updated_st = read_object_table_entry(tc, reader, slot, NULL);
        kb2_note_object_repossession(tc, reader, orig_obj, updated_st); /* KB2-CENSUS */
        if (updated_st != orig_obj->st)
"""),
]

p6opaque_pieces = [
("""    size_t  new_size = new_type->size - sizeof(MVMObject);
    size_t  old_size = STABLE(obj)->size - sizeof(MVMObject);
    void   *new      = MVM_calloc(1, new_size);
""", """    size_t  new_size = new_type->size - sizeof(MVMObject);
    size_t  old_size = STABLE(obj)->size - sizeof(MVMObject);
    void   *new      = MVM_calloc(1, new_size);
    { /* KB2-CENSUS begin */
        extern void MVM_kb2_log(const char *format, ...);
        size_t inline_size = obj->header.size - sizeof(MVMObject);
        MVM_kb2_log("BODY\\t%s\\t%s\\theader_size=%d\\told_st_size=%d\\tnew_st_size=%d\\thad_replaced=%d\\tcopies=%d\\tinline_body_has=%d\\tnew_block_has=%d\\treads_past_inline_body=%d\\twrites_past_new_block=%d\\n",
            STABLE(obj)->debug_name ? STABLE(obj)->debug_name : "<no name>",
            new_type->debug_name ? new_type->debug_name : "<no name>",
            (int)obj->header.size, (int)STABLE(obj)->size, (int)new_type->size, body->replaced ? 1 : 0,
            (int)old_size, (int)inline_size, (int)new_size,
            !body->replaced && old_size > inline_size ? (int)(old_size - inline_size) : 0,
            old_size > new_size ? (int)(old_size - new_size) : 0);
        if (getenv("MVM_KB2_WINDOW_NOTE"))
            fprintf(stderr, "KB2 allocate_replaced_body: %s -> %s, the object was allocated with %d bytes of body, "
                "has_replaced_body=%d, the copy reads %d bytes into a new block of %d\\n",
                STABLE(obj)->debug_name ? STABLE(obj)->debug_name : "<no name>",
                new_type->debug_name ? new_type->debug_name : "<no name>",
                (int)inline_size, body->replaced ? 1 : 0, (int)old_size, (int)new_size);
    } /* KB2-CENSUS end */
"""),
]

def rewrite(path, pieces, action):
    text = open(path).read()
    for plain, instrumented in pieces:
        old, new = (plain, instrumented) if action == 'apply' else (instrumented, plain)
        assert text.count(old) == 1, (path, text.count(old), old[:70])
        text = text.replace(old, new)
    open(path, 'w').write(text)

action = sys.argv[1]
assert action in ('apply', 'remove')
rewrite(serialization_path, serialization_pieces, action)
rewrite(p6opaque_path, p6opaque_pieces, action)
print(action, 'done')
