#!/usr/bin/env python3
# census-instrumentation.py apply|remove: uncommitted instrumentation of
# src/6model/reprs/P6opaque.c as it is at 5d1498624 (the tip before Task 3
# of "the other known bugs"), for scratch builds (kbt-*) of the C control
# (-Dzig-reprs=false). Run from the MoarVM checkout; "remove" restores the
# file's text exactly. The form is that of
# kb-repossession-raw/final-instrumentation.py. It changes no behaviour: it
# asks the code the questions that kb-p6opaque-proposal.md leaves to the
# evidence agent ("Runs for the evidence agent").
#
# With MVM_KB3_CENSUS=<file> in the environment a process appends one
# tab-separated line to <file> (one write(2) each, O_APPEND) for
#   CHANGE   every change_type that passed the check of the class keys:
#            the two types' debug names, their sizes, the number of classes
#            both types' name maps hold in common, the number of attributes
#            the proposed check compares, and "same" or "differs-<what>":
#            what the proposed check (proposal, P8) would have refused
#            (count: a class's number of attributes; slot; name; offset;
#            flattened: the STable of a flattened attribute)
#   READ     every deserialize_repr_data that reached the place of the
#            assert: the debug name, the number of attributes, the size the
#            STable holds, the size the layout computed here comes to, 1
#            when the row has an unbox list, the list's pairs that name a
#            flattened attribute of the REPR they give, the pairs (0,0)
#            that do not (padding), the other pairs (which the proposed
#            reader refuses), and the number of slot numbers of the row (box
#            slots, delegate slots, the name map's slots) that are not
#            below the number of attributes
#   COMPOSE  every compose that succeeded: the debug name, the number of
#            attributes, the size
#   INITED   every is_attribute_initialized of a flattened attribute: the
#            type's debug name and the REPR of the attribute's type
#   OFFSET   every MVM_p6opaque_attr_offset whose attribute is not found
import sys

p6opaque_path = 'src/6model/reprs/P6opaque.c'

pieces = [
("""#include "moar.h"

#ifndef MAX
""", """#include "moar.h"
/* KB3-CENSUS begin (uncommitted instrumentation) */
#include <stdio.h>
#include <stdarg.h>
#include <unistd.h>
#include <fcntl.h>
static void kb3_log(const char *format, ...) {
    static int census_fd = -2;
    char line[1024];
    va_list args;
    int length;
    if (census_fd == -2) {
        const char *census_path = getenv("MVM_KB3_CENSUS");
        census_fd = census_path ? open(census_path, O_WRONLY | O_CREAT | O_APPEND, 0644) : -1;
    }
    if (census_fd < 0)
        return;
    va_start(args, format);
    length = vsnprintf(line, sizeof(line), format, args);
    va_end(args);
    if (length > (int)sizeof(line) - 1) {
        length = (int)sizeof(line) - 1;
        line[length - 1] = '\\n';
    }
    if (write(census_fd, line, length) < 0)
        return;
}
/* KB3-CENSUS end */

#ifndef MAX
"""),
("""    slot = try_get_slot(tc, repr_data, class_handle, name);
    if (slot >= 0)
        return NULL != get_obj_at_offset(data, repr_data->attribute_offsets[slot]);
""", """    slot = try_get_slot(tc, repr_data, class_handle, name);
    /* KB3-CENSUS begin */
    if (slot >= 0 && repr_data->flattened_stables[slot])
        kb3_log("INITED\\t%s\\t%s\\n", MVM_6model_get_stable_debug_name(tc, st), repr_data->flattened_stables[slot]->REPR->name);
    /* KB3-CENSUS end */
    if (slot >= 0)
        return NULL != get_obj_at_offset(data, repr_data->attribute_offsets[slot]);
"""),
("""    /* Install representation data. */
    st->REPR_data = repr_data;
}
""", """    /* KB3-CENSUS begin */
    kb3_log("COMPOSE\\t%s\\t%u\\t%u\\n", MVM_6model_get_stable_debug_name(tc, st), (unsigned)repr_data->num_attributes, (unsigned)st->size);
    /* KB3-CENSUS end */
    /* Install representation data. */
    st->REPR_data = repr_data;
}
"""),
("""            MVMuint16 slot = MVM_serialization_read_int(tc, reader);
            if (slot > repr_data->num_attributes) {
""", """            MVMuint16 slot = MVM_serialization_read_int(tc, reader);
            /* KB3-CENSUS begin */
            if (slot < repr_data->num_attributes && repr_data->flattened_stables[slot]
                    && repr_data->flattened_stables[slot]->REPR->ID == repr_id)
                kb3_pairs_named++;
            else if (repr_id == 0 && slot == 0)
                kb3_pairs_padding++;
            else
                kb3_pairs_other++;
            /* KB3-CENSUS end */
            if (slot > repr_data->num_attributes) {
"""),
("""    MVMint16 cur_initialize_slot, cur_gc_mark_slot, cur_gc_cleanup_slot;

    MVMP6opaqueREPRData *repr_data = MVM_calloc(1, sizeof(MVMP6opaqueREPRData));

    repr_data->num_attributes = (MVMuint16)MVM_serialization_read_int(tc, reader);
""", """    MVMint16 cur_initialize_slot, cur_gc_mark_slot, cur_gc_cleanup_slot;
    /* KB3-CENSUS begin */
    unsigned kb3_pairs_named = 0, kb3_pairs_padding = 0, kb3_pairs_other = 0;
    /* KB3-CENSUS end */

    MVMP6opaqueREPRData *repr_data = MVM_calloc(1, sizeof(MVMP6opaqueREPRData));

    repr_data->num_attributes = (MVMuint16)MVM_serialization_read_int(tc, reader);
"""),
("""    assert(cur_offset <= st->size + sizeof(MVMP6opaqueBody) - sizeof(MVMP6opaque));
""", """    assert(cur_offset <= st->size + sizeof(MVMP6opaqueBody) - sizeof(MVMP6opaque));
    /* KB3-CENSUS begin */
    {
        MVMuint64 kb3_size = cur_offset;
        unsigned  kb3_slots_outside = 0;
        MVMuint16 kb3_class;
        MVMuint32 kb3_name;
        align_to(&kb3_size, ALIGNOF(void *));
        kb3_size = sizeof(MVMP6opaque) + (kb3_size - sizeof(MVMP6opaqueBody));
        if (repr_data->unbox_int_slot  >= (MVMint32)repr_data->num_attributes) kb3_slots_outside++;
        if (repr_data->unbox_uint_slot >= (MVMint32)repr_data->num_attributes) kb3_slots_outside++;
        if (repr_data->unbox_num_slot  >= (MVMint32)repr_data->num_attributes) kb3_slots_outside++;
        if (repr_data->unbox_str_slot  >= (MVMint32)repr_data->num_attributes) kb3_slots_outside++;
        if (repr_data->pos_del_slot    >= (MVMint32)repr_data->num_attributes) kb3_slots_outside++;
        if (repr_data->ass_del_slot    >= (MVMint32)repr_data->num_attributes) kb3_slots_outside++;
        for (kb3_class = 0; kb3_class < num_classes; kb3_class++)
            for (kb3_name = 0; kb3_name < repr_data->name_to_index_mapping[kb3_class].num_attrs; kb3_name++)
                if (repr_data->name_to_index_mapping[kb3_class].slots[kb3_name] >= repr_data->num_attributes)
                    kb3_slots_outside++;
        kb3_log("READ\\t%s\\t%u\\t%u\\t%" PRIu64 "\\t%d\\t%u\\t%u\\t%u\\t%u\\n", MVM_6model_get_stable_debug_name(tc, st),
            (unsigned)repr_data->num_attributes, (unsigned)st->size, kb3_size, repr_data->unbox_slots ? 1 : 0,
            kb3_pairs_named, kb3_pairs_padding, kb3_pairs_other, kb3_slots_outside);
    }
    /* KB3-CENSUS end */
"""),
("""    /* Resize if needed. */
    if (STABLE(obj)->size != STABLE(new_type)->size) {
        allocate_replaced_body(tc, obj, STABLE(new_type));
    }
""", """    /* KB3-CENSUS begin */
    {
        MVMP6opaqueNameMap *kb3_cur = cur_repr_data->name_to_index_mapping;
        MVMP6opaqueNameMap *kb3_new = new_repr_data->name_to_index_mapping;
        const char *kb3_verdict = "same";
        unsigned kb3_classes = 0, kb3_attributes = 0;
        while (kb3_cur->class_key != NULL && kb3_cur->num_attrs == 0)
            kb3_cur++;
        while (kb3_new->class_key != NULL && kb3_new->num_attrs == 0)
            kb3_new++;
        for (; kb3_cur->class_key != NULL; kb3_cur++, kb3_new++) {
            MVMuint32 kb3_index;
            kb3_classes++;
            if (kb3_cur->num_attrs != kb3_new->num_attrs) {
                kb3_verdict = "differs-count";
                break;
            }
            for (kb3_index = 0; kb3_index < kb3_cur->num_attrs; kb3_index++) {
                MVMuint16 kb3_slot = kb3_cur->slots[kb3_index];
                kb3_attributes++;
                if (kb3_slot != kb3_new->slots[kb3_index])
                    kb3_verdict = "differs-slot";
                else if (kb3_cur->names[kb3_index] != kb3_new->names[kb3_index]
                        && !MVM_string_equal(tc, kb3_cur->names[kb3_index], kb3_new->names[kb3_index]))
                    kb3_verdict = "differs-name";
                else if (kb3_slot >= cur_repr_data->num_attributes || kb3_slot >= new_repr_data->num_attributes)
                    kb3_verdict = "differs-slot";
                else if (cur_repr_data->attribute_offsets[kb3_slot] != new_repr_data->attribute_offsets[kb3_slot])
                    kb3_verdict = "differs-offset";
                else if (cur_repr_data->flattened_stables[kb3_slot] != new_repr_data->flattened_stables[kb3_slot])
                    kb3_verdict = "differs-flattened";
                else
                    continue;
                break;
            }
            if (kb3_index < kb3_cur->num_attrs)
                break;
        }
        kb3_log("CHANGE\\t%s\\t%s\\t%u\\t%u\\t%u\\t%u\\t%s\\n", MVM_6model_get_debug_name(tc, obj), MVM_6model_get_debug_name(tc, new_type),
            (unsigned)STABLE(obj)->size, (unsigned)STABLE(new_type)->size, kb3_classes, kb3_attributes, kb3_verdict);
    }
    /* KB3-CENSUS end */
    /* Resize if needed. */
    if (STABLE(obj)->size != STABLE(new_type)->size) {
        allocate_replaced_body(tc, obj, STABLE(new_type));
    }
"""),
("""    size_t slot = try_get_slot(tc, repr_data, class_handle, name);
    return repr_data->attribute_offsets[slot];
""", """    size_t slot = try_get_slot(tc, repr_data, class_handle, name);
    /* KB3-CENSUS begin */
    if (slot == (size_t)-1)
        kb3_log("OFFSET\\t%s\\n", MVM_6model_get_debug_name(tc, type));
    /* KB3-CENSUS end */
    return repr_data->attribute_offsets[slot];
"""),
]

action = sys.argv[1]
assert action in ('apply', 'remove')
text = open(p6opaque_path).read()
for plain, instrumented in pieces:
    old, new = (plain, instrumented) if action == 'apply' else (instrumented, plain)
    assert text.count(old) == 1, 'expected exactly one place for:\n' + old
    text = text.replace(old, new)
open(p6opaque_path, 'w').write(text)
