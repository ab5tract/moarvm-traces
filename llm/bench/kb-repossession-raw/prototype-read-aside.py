#!/usr/bin/env python3
# prototype-read-aside.py apply|apply-with-hook|remove|remove-with-hook: a prototype of what
# kb-repossession-proposal.md proposes for Task 2 of "the other known bugs",
# for scratch builds only. It is not the fix: it was written to learn
# whether the proposal can be built without a change to a REPR function's
# signature or to the REPR table, what it does to the reproductions of
# ob-repro/KB2-repossession and whether the suites still pass. It is not
# reviewed and nothing of it is committed under src/. Run from the MoarVM
# checkout; `remove` restores the two files (git diff --quiet -- src).
#
# What it changes:
#   src/6model/serialization.c, deserialize_stable: for a repossessed
#     STable nothing is freed at the top. The type check cache, the
#     boolification spec, the debug name and the REPR data are read into a
#     second STable of the same REPR, made for the purpose and held as a
#     temporary root. When all four are read, the REPR data read is compared
#     with what the STable has (P6int, P6num: the storage spec; VMArray,
#     MultiDimArray: the kind and size of an element; P6opaque: the number of
#     attributes, each offset, each flattened STable and the name map); a
#     difference throws and leaves the STable's four as they were. Without a
#     difference the four are exchanged with the STable's own, and the old
#     ones are freed when the collector frees the second STable.
#   src/6model/serialization.c, repossess: the REPR that the row of the
#     repossessing unit names is compared with the STable's REPR before
#     anything is changed; the slot is checked against the table.
#   src/6model/reprs/P6opaque.c, allocate_replaced_body: the copy takes the
#     size of the block it copies from (the object's own body as it was
#     allocated, or the replaced body) and never more than the new block.
import subprocess
import sys

serialization_path = 'src/6model/serialization.c'
p6opaque_path = 'src/6model/reprs/P6opaque.c'

serialization_edits = [
('''static void deserialize_stable(MVMThreadContext *tc, MVMSerializationReader *reader, MVMint32 i, MVMSTable *st) {
''',
'''/* KB2-PROTOTYPE: whether the REPR data read aside for a repossessed STable
 * describes the storage the STable has. */
static int kb2_same_storage_spec(const MVMStorageSpec *held, const MVMStorageSpec *read_aside) {
    return held->inlineable == read_aside->inlineable && held->bits == read_aside->bits
        && held->align == read_aside->align && held->boxed_primitive == read_aside->boxed_primitive
        && held->can_box == read_aside->can_box && held->is_unsigned == read_aside->is_unsigned;
}
static int kb2_same_layout(MVMThreadContext *tc, MVMSTable *st, MVMSTable *aside) {
    if (!st->REPR_data || !aside->REPR_data)
        return 1;
    switch (st->REPR->ID) {
        case MVM_REPR_ID_P6int:
        case MVM_REPR_ID_P6num:
            return kb2_same_storage_spec(st->REPR->get_storage_spec(tc, st), aside->REPR->get_storage_spec(tc, aside));
        /* The element storage spec that a REPR answers does not tell an
         * 8-bit integer array from a 64-bit one (a first form of this
         * prototype compared it and let that through), so the kind and the
         * element size are read from the REPR data. */
        case MVM_REPR_ID_VMArray: {
            MVMArrayREPRData *held = (MVMArrayREPRData *)st->REPR_data;
            MVMArrayREPRData *read_aside = (MVMArrayREPRData *)aside->REPR_data;
            return held->slot_type == read_aside->slot_type && held->elem_size == read_aside->elem_size;
        }
        case MVM_REPR_ID_MultiDimArray: {
            MVMMultiDimArrayREPRData *held = (MVMMultiDimArrayREPRData *)st->REPR_data;
            MVMMultiDimArrayREPRData *read_aside = (MVMMultiDimArrayREPRData *)aside->REPR_data;
            return held->num_dimensions == read_aside->num_dimensions
                && held->slot_type == read_aside->slot_type && held->elem_size == read_aside->elem_size;
        }
        case MVM_REPR_ID_P6opaque: {
            MVMP6opaqueREPRData *held = (MVMP6opaqueREPRData *)st->REPR_data;
            MVMP6opaqueREPRData *read_aside = (MVMP6opaqueREPRData *)aside->REPR_data;
            MVMP6opaqueNameMap *held_entry = held->name_to_index_mapping;
            MVMP6opaqueNameMap *read_entry = read_aside->name_to_index_mapping;
            MVMuint16 slot;
            if (held->num_attributes != read_aside->num_attributes)
                return 0;
            for (slot = 0; slot < held->num_attributes; slot++)
                if (held->attribute_offsets[slot] != read_aside->attribute_offsets[slot]
                        || held->flattened_stables[slot] != read_aside->flattened_stables[slot])
                    return 0;
            if (!held_entry || !read_entry)
                return held_entry == read_entry;
            for (; held_entry->class_key && read_entry->class_key; held_entry++, read_entry++) {
                MVMuint32 attribute;
                if (held_entry->class_key != read_entry->class_key || held_entry->num_attrs != read_entry->num_attrs)
                    return 0;
                for (attribute = 0; attribute < held_entry->num_attrs; attribute++)
                    if (held_entry->slots[attribute] != read_entry->slots[attribute]
                            || !MVM_string_equal(tc, held_entry->names[attribute], read_entry->names[attribute]))
                        return 0;
            }
            return !held_entry->class_key && !read_entry->class_key;
        }
        default:
            return 1;
    }
}
static void deserialize_stable(MVMThreadContext *tc, MVMSerializationReader *reader, MVMint32 i, MVMSTable *st) {
'''),
('''    MVMuint8 flags;
    MVMuint8 mode;

    /* Set STable read position, and set current read buffer to the correct thing. */
''',
'''    MVMuint8 flags;
    MVMuint8 mode;
    /* KB2-PROTOTYPE: what is read for a repossessed STable and replaces
     * something the STable holds goes into `aside`, a second STable of the
     * same REPR, until all of it is read. For any other STable `holder` is
     * the STable itself. */
    MVMSTable *aside  = NULL;
    MVMSTable *holder;

    /* Set STable read position, and set current read buffer to the correct thing. */
'''),
('''    if (st->being_repossessed) {
        if (st->REPR->gc_free_repr_data)
            st->REPR->gc_free_repr_data(tc, st);
        MVM_free_null(st->type_check_cache);
        MVM_free_null(st->boolification_spec);
        MVM_free_null(st->debug_name);
        st->being_repossessed = 0;
    }
''',
'''    MVM_gc_root_temp_push(tc, (MVMCollectable **)&st);
    if (st->being_repossessed) {
        aside = MVM_gc_allocate_stable(tc, st->REPR, NULL);
        aside->size = st->size;
        st->being_repossessed = 0;
    }
    MVM_gc_root_temp_push(tc, (MVMCollectable **)&aside);
    holder = aside ? aside : st;
'''),
('''    st->type_check_cache_length = 0;
    if (type_check_cache_length > 0) {
        st->type_check_cache = (MVMObject **)MVM_malloc(type_check_cache_length * sizeof(MVMObject *));
        for (i = 0; i < type_check_cache_length; i++) {
            MVM_ASSIGN_REF(tc, &(st->header), st->type_check_cache[i], MVM_serialization_read_ref(tc, reader));
            /* deserializing an object may trigger GC, so make sure a gc_mark
             * of the half-deserialized stable only sees the already
             * deserialized objects */
            st->type_check_cache_length = i + 1;
        }
    }
''',
'''    holder->type_check_cache_length = 0;
    if (type_check_cache_length > 0) {
        holder->type_check_cache = (MVMObject **)MVM_malloc(type_check_cache_length * sizeof(MVMObject *));
        for (i = 0; i < type_check_cache_length; i++) {
            MVMObject *cache_entry = MVM_serialization_read_ref(tc, reader);
            holder = aside ? aside : st;
            MVM_ASSIGN_REF(tc, &(holder->header), holder->type_check_cache[i], cache_entry);
            /* deserializing an object may trigger GC, so make sure a gc_mark
             * of the half-deserialized stable only sees the already
             * deserialized objects */
            holder->type_check_cache_length = i + 1;
        }
    }
    holder = aside ? aside : st;
'''),
('''        MVM_ASSIGN_REF(tc, &(st->header), boolification_spec->method, MVM_serialization_read_ref(tc, reader));
        /* Deserializing an object may trigger GC, so make sure a gc_mark of
         * the half-deserialized STable doesn't see the boolification_spec
         * until the method is actually there */
        st->boolification_spec = boolification_spec;
''',
'''        MVMObject *boolification_method = MVM_serialization_read_ref(tc, reader);
        holder = aside ? aside : st;
        MVM_ASSIGN_REF(tc, &(holder->header), boolification_spec->method, boolification_method);
        /* Deserializing an object may trigger GC, so make sure a gc_mark of
         * the half-deserialized STable doesn't see the boolification_spec
         * until the method is actually there */
        holder->boolification_spec = boolification_spec;
'''),
('''    st->debug_name = MVM_serialization_read_cstr(tc, reader, NULL);
    st->is_mixin_type = MVM_serialization_read_int(tc, reader);

    /* If the REPR has a function to deserialize representation data, call it. */
    if (st->REPR->deserialize_repr_data)
        st->REPR->deserialize_repr_data(tc, st, reader);
''',
'''    holder = aside ? aside : st;
    holder->debug_name = MVM_serialization_read_cstr(tc, reader, NULL);
    st->is_mixin_type = MVM_serialization_read_int(tc, reader);

    /* If the REPR has a function to deserialize representation data, call it. */
    if (st->REPR->deserialize_repr_data)
        st->REPR->deserialize_repr_data(tc, holder, reader);

    /* KB2-PROTOTYPE: everything is read. Refuse another layout, or exchange
     * what was read aside with what the STable holds; the old ones are
     * freed with `aside`, by the collector. */
    if (aside) {
        void                 *held_repr_data          = st->REPR_data;
        MVMObject           **held_type_check_cache   = st->type_check_cache;
        MVMuint16             held_cache_length       = st->type_check_cache_length;
        MVMBoolificationSpec *held_boolification_spec = st->boolification_spec;
        char                 *held_debug_name         = st->debug_name;
        if (!kb2_same_layout(tc, st, aside))
            fail_deserialize(tc, NULL, reader,
                "STable layout conflict detected during deserialization of type %s (%s).\\n"
                "(Probable attempt to load a module that was compiled against another build of a module it depends on).",
                held_debug_name ? held_debug_name : "<anon>", st->REPR->name);
        if (held_cache_length > aside->type_check_cache_length) {
            st->type_check_cache_length = aside->type_check_cache_length;
            st->type_check_cache        = aside->type_check_cache;
        }
        else {
            st->type_check_cache        = aside->type_check_cache;
            st->type_check_cache_length = aside->type_check_cache_length;
        }
        st->boolification_spec = aside->boolification_spec;
        st->debug_name         = aside->debug_name;
        st->REPR_data          = aside->REPR_data;
        if (aside->type_has_been_used)
            MVM_6model_note_type_used(st);
        aside->type_check_cache_length = 0;
        aside->REPR_data               = held_repr_data;
        aside->boolification_spec      = held_boolification_spec;
        aside->debug_name              = held_debug_name;
        aside->type_check_cache        = held_type_check_cache;
        aside->type_check_cache_length = held_cache_length;
        if (st->header.flags2 & MVM_CF_SECOND_GEN)
            MVM_gc_write_barrier_hit(tc, &(st->header));
    }
    MVM_gc_root_temp_pop_n(tc, 2);
'''),
('''        MVMSTable *orig_st = MVM_sc_get_stable(tc, orig_sc, read_int32(table_row, 12));

        /* Make sure we don't have a reposession conflict. */
''',
'''        MVMSTable *orig_st = MVM_sc_get_stable(tc, orig_sc, read_int32(table_row, 12));

        /* KB2-PROTOTYPE: the row of this unit for the STable must exist and
         * name the STable's REPR. */
        slot = read_int32(table_row, 4);
        if (slot >= (MVMuint32)reader->root.num_stables)
            fail_deserialize(tc, NULL, reader,
                "Invalid STable repossession slot %u encountered", slot);
        if (MVM_repr_get_by_name(tc, read_string_from_heap(tc, reader,
                read_int32(reader->root.stables_table + slot * STABLES_TABLE_ENTRY_SIZE, 0))) != orig_st->REPR)
            fail_deserialize(tc, NULL, reader,
                "STable conflict detected during deserialization.\\n"
                "(Probable attempt to load a mutated module or modules that cannot be loaded together).");

        /* Make sure we don't have a reposession conflict. */
'''),
]

p6opaque_edits = [
('''    size_t  old_size = STABLE(obj)->size - sizeof(MVMObject);
    void   *new      = MVM_calloc(1, new_size);

    /* Copy existing to new.
     * XXX Need more care here, as may have to re-barrier pointers. */
    memcpy(new, old, old_size);
''',
'''    /* KB2-PROTOTYPE: the size of the block the copy reads: the replaced
     * body has the size of the object's type, the object's own body the
     * size it was allocated with. */
    size_t  old_size = (body->replaced ? STABLE(obj)->size : obj->header.size) - sizeof(MVMObject);
    void   *new      = MVM_calloc(1, new_size);

    /* Copy existing to new.
     * XXX Need more care here, as may have to re-barrier pointers. */
    memcpy(new, old, old_size < new_size ? old_size : new_size);
'''),
]

# With apply-with-hook: where the instrumented build of
# census-instrumentation.py has its hook (MVM_KB2_WINDOW_GC=<debug name>, at
# the place where the old REPR data used to be freed), and again when
# everything is read aside and nothing is exchanged yet, the thread is
# marked blocked until a collection that another thread starts has run.
hook_text = '''    if (aside && getenv("MVM_KB2_WINDOW_GC") && st->debug_name
            && strcmp(getenv("MVM_KB2_WINDOW_GC"), st->debug_name) == 0) {
        AO_t seen_collections = MVM_load(&tc->instance->gc_seq_number);
        fprintf(stderr, "KB2 hook: reading the row of %s (REPR %s), blocked until another thread starts a collection\\n",
            st->debug_name, st->REPR->name);
        MVM_gc_mark_thread_blocked(tc);
        while (MVM_load(&tc->instance->gc_seq_number) == seen_collections)
            usleep(1000);
        MVM_gc_mark_thread_unblocked(tc);
        fprintf(stderr, "KB2 hook: a collection has run\\n");
    }
'''
hook_edits = [
('''    holder = aside ? aside : st;

    /* Read the HOW, WHAT and WHO. */
''',
'''    holder = aside ? aside : st;
''' + hook_text + '''
    /* Read the HOW, WHAT and WHO. */
'''),
('''    if (aside) {
        void                 *held_repr_data          = st->REPR_data;
''',
hook_text + '''    if (aside) {
        void                 *held_repr_data          = st->REPR_data;
'''),
('''#include <moar.h>
#include <sha1.h>
''',
'''#include <moar.h>
#include <sha1.h>
#include <unistd.h> /* KB2-PROTOTYPE hook */
'''),
]

def edit(path, edits, apply):
    text = open(path).read()
    for original, changed in edits:
        source, target = (original, changed) if apply else (changed, original)
        if text.count(source) != 1:
            sys.exit('%s: expected one occurrence, found %d, of:\n%s' % (path, text.count(source), source[:200]))
        text = text.replace(source, target)
    open(path, 'w').write(text)

if len(sys.argv) != 2 or sys.argv[1] not in ('apply', 'apply-with-hook', 'remove', 'remove-with-hook'):
    sys.exit('usage: prototype-read-aside.py apply|apply-with-hook|remove|remove-with-hook')
apply = sys.argv[1].startswith('apply')
with_hook = sys.argv[1].endswith('-with-hook')
if apply and subprocess.call(['git', 'diff', '--quiet', '--', 'src']) != 0:
    sys.exit('src/ has changes: not applying')
if with_hook and not apply:
    edit(serialization_path, hook_edits, apply)
edit(serialization_path, serialization_edits, apply)
edit(p6opaque_path, p6opaque_edits, apply)
if with_hook and apply:
    edit(serialization_path, hook_edits, apply)
print(sys.argv[1], 'done')
if not apply:
    print('git diff --quiet -- src:', subprocess.call(['git', 'diff', '--quiet', '--', 'src']))
