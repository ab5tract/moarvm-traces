#!/usr/bin/env python3
# census-instrumentation.py apply|remove: uncommitted instrumentation of the
# native-call REPRs, of nativecall.c and of the C P6int and P6num, as they
# are at MoarVM 240095695, for a scratch build (kbt-census) of the C control
# (-Dzig-reprs=false: the selection in which P6int.c and P6num.c are the
# code). Run from the MoarVM checkout; "remove" restores every file's text
# exactly (git status --short shows no src/ line afterwards). The form is
# that of kb-p6opaque-raw/census-instrumentation.py.
#
# This is the second census of Task 4, written again after the review of the
# proposal (kb-reviews.md, finding I5): the first counted four events and
# named no program. It changes no behaviour. With MVM_KB4_CENSUS naming a
# file, every process appends to it (O_APPEND, one write(2) per line), each
# line starting with the process's tag <pid>.<start time>:
#
#   <tag> PROCESS <the process's command line>          once, before its first event
#   <tag> <EVENT> <fields>                              an event written as it happens
#   <tag> FIRST <key>                                   the first time a counted event is seen
#   <tag> COUNT <n> <key>                               at exit, per counted event
#
# A process that ends by a signal writes no COUNT lines; its FIRST lines say
# which counted events it had.
#
# Events written as they happen (tab-separated fields):
#   MEMBER  <owner REPR> <owner type> <member type> <member REPR>
#           <flattened|inlined|reference> bits= align= composed= used=
#           dimensions=<REPR of the object under the "dimensions" key, or
#           none>:<1 concrete, 0 type object> num_dimensions= dim_one=
#           element=<element type of an inlined CArray>:<its composed>
#       every attribute of every CStruct, CPPStruct and CUnion compose.
#       "flattened" and "inlined" are the members whose room is taken from
#       the member type's spec or REPR data (OB39's sites); composed= is the
#       member type's "composed" byte (P6int, P6num) or "has REPR data" (the
#       struct REPRs, CArray), -1 for other REPRs; used= its
#       type_has_been_used. The dimensions fields are row 8's and OB89's.
#   COMPOSE <REPR> <type> <first|second> <-|identical|differs> <fields>
#       every successful compose of CStruct, CPPStruct, CUnion and CArray;
#       a second compose of MultiDimArray and NativeRef (their first
#       composes are counted). "identical" compares what
#       serialization.c's repossessed_layout_differs compares, without the
#       structs' name maps.
#   P6COMPOSE <P6int|P6num> <type> laid-out-by=<REPR> laid_bits=
#           laid_unsigned= new_bits= new_unsigned= composed= used=
#           <would-refuse|same>
#       a compose with the integer / float key of a type that a native-call
#       REPR took a layout from earlier in this process. "would-refuse" is
#       the refusal P1 (the mark) brings: the width or signedness asked for
#       is not the one laid out.
#   READ    <REPR> <type> <fields>
#       every row read by the readers of CStruct, CPPStruct and CUnion, with
#       the row's counts and its largest offset, child slot and initialize
#       slot.
#   BUILD   <empty|unset-with-data|built> <-|identical|differs> lib= sym=
#           num_args= previous_sym= previous_num_args= entry_point_was_set=
#       every MVM_nativecall_build: the state of the body on entry (built:
#       its library handle is set; unset-with-data: no handle, but argument
#       arrays or names from a reader or from a build whose setup failed).
#   SETUP_FAILED <library|symbol> <name>
#   BINDTYPE member=<type> value=<type>
#       a bind of a value that is not of the member's own type.
#
# Counted events (the key is one field, its parts separated by spaces):
#   GET owner= kind= inlined= <cached|uncached>     get_attribute of an object member
#   BIND owner= kind= inlined= value=<concrete|typeobject> type=<exact|
#        same-repr-other-type|other-repr|-> size=<same|wider|narrower|-|
#        managed=N> memory=<own|this-room|another-room|none>
#       bind_attribute of an object member. memory= says where the value's
#       C memory is: "another-room" is a value that is a view of, or was
#       re-pointed into, an inlined member of some struct (bound elsewhere
#       before); "this-room" the member it is being bound to.
#   ELEMENT owner= site= element= repr= bits= unsigned= composed= used=
#       an element or referent type whose kind or width CArray's compose,
#       MultiDimArray's compose and reader or NativeRef's compose takes
#   COMPOSE <MultiDimArray|NativeRef> first <fields>
#   P6COMPOSE repr= not-laid-out composed= used= changes=
#   SIZEOF repr= bits= composed=                    MVM_nativecall_sizeof
#   CAST target_repr= bits= unsigned= composed= source_repr=   nativecall_cast
#   UNSIGNED_ARG to= repr= bits= box_unsigned= negative=
#       an object argument read by one of the five unsigned unmarshal
#       functions (OB34, m1 of the review)
#   VARIADIC <P6int bits= unsigned=|register int|register uint>
#   SETDIM <ok|cas-failed>, MDCLONE source_storage= destination_dimensions_block=
#   READ <CArray|MultiDimArray|NativeRef|NativeCall> <fields>
import sys

prototypes = r'''#include "moar.h"
/* KB4-CENSUS begin (uncommitted instrumentation) */
void kb4_census_log(const char *format, ...);
void kb4_census_count(const char *format, ...);
void kb4_census_member(MVMThreadContext *tc, const char *owner_repr, MVMSTable *owner_st,
    MVMObject *member_type, MVMint64 inlined, MVMint32 bits, MVMint32 align,
    MVMObject *dimensions, MVMint64 num_dimensions);
void kb4_census_element(MVMThreadContext *tc, const char *owner_repr, const char *site,
    MVMObject *element_type);
void kb4_census_p6_compose(MVMThreadContext *tc, const char *repr_name, MVMSTable *st,
    int new_bits, int new_is_unsigned, int composed);
void kb4_census_get(MVMThreadContext *tc, const char *owner_repr, MVMObject *member_type,
    int cached, int inlined, void *room);
void kb4_census_bind(MVMThreadContext *tc, const char *owner_repr, MVMObject *value,
    MVMObject *member_type, int inlined, void *room);
void kb4_census_unsigned_argument(MVMThreadContext *tc, const char *target, MVMObject *value);
/* The attribute kinds and the shift are the same numbers in the three struct
 * REPRs for what these two macros use: 0 is "in the struct", the slot of a
 * child object is above bit 4, 8 is "inlined". */
#define KB4_CENSUS_STRUCT_COMPOSE(repr_name, repr_data_type) do { \
    repr_data_type *kb4_previous = (repr_data_type *)st->REPR_data; \
    const char *kb4_verdict = "-"; \
    if (kb4_previous) { \
        MVMint32 kb4_index; \
        kb4_verdict = "identical"; \
        if (kb4_previous->struct_size != repr_data->struct_size \
                || kb4_previous->struct_align != repr_data->struct_align \
                || kb4_previous->num_attributes != repr_data->num_attributes \
                || kb4_previous->num_child_objs != repr_data->num_child_objs) \
            kb4_verdict = "differs"; \
        else for (kb4_index = 0; kb4_index < repr_data->num_attributes; kb4_index++) \
            if (kb4_previous->attribute_locations[kb4_index] != repr_data->attribute_locations[kb4_index] \
                    || kb4_previous->struct_offsets[kb4_index] != repr_data->struct_offsets[kb4_index] \
                    || kb4_previous->flattened_stables[kb4_index] != repr_data->flattened_stables[kb4_index] \
                    || kb4_previous->member_types[kb4_index] != repr_data->member_types[kb4_index]) { \
                kb4_verdict = "differs"; \
                break; \
            } \
    } \
    kb4_census_log("COMPOSE\t%s\t%s\t%s\t%s\tstruct_size=%d\tstruct_align=%d\tnum_attributes=%d\tnum_child_objs=%d\n", \
        repr_name, MVM_6model_get_stable_debug_name(tc, st), kb4_previous ? "second" : "first", kb4_verdict, \
        (int)repr_data->struct_size, (int)repr_data->struct_align, (int)repr_data->num_attributes, \
        (int)repr_data->num_child_objs); \
} while (0)
#define KB4_CENSUS_STRUCT_READ(repr_name) do { \
    MVMint32 kb4_index, kb4_largest_offset = -1, kb4_largest_child_slot = -1, kb4_largest_initialize_slot = -1; \
    MVMint32 kb4_inlined_members = 0, kb4_flattened_without_stable = 0; \
    for (kb4_index = 0; kb4_index < repr_data->num_attributes; kb4_index++) { \
        MVMint32 kb4_location = repr_data->attribute_locations[kb4_index]; \
        if (repr_data->struct_offsets[kb4_index] > kb4_largest_offset) \
            kb4_largest_offset = repr_data->struct_offsets[kb4_index]; \
        if ((kb4_location & 7) != 0 && (kb4_location >> 4) > kb4_largest_child_slot) \
            kb4_largest_child_slot = kb4_location >> 4; \
        if (kb4_location & 8) \
            kb4_inlined_members++; \
        if ((kb4_location & 7) == 0 && !repr_data->flattened_stables[kb4_index]) \
            kb4_flattened_without_stable++; \
    } \
    for (kb4_index = 0; kb4_index < num_slots; kb4_index++) \
        if (repr_data->initialize_slots[kb4_index] > kb4_largest_initialize_slot) \
            kb4_largest_initialize_slot = repr_data->initialize_slots[kb4_index]; \
    kb4_census_log("READ\t%s\t%s\tstruct_size=%d\tstruct_align=%d\tnum_attributes=%d\tnum_child_objs=%d\tnum_classes=%d\tnum_slots=%d\tlargest_offset=%d\tlargest_child_slot=%d\tlargest_initialize_slot=%d\tinlined_members=%d\tflattened_without_stable=%d\n", \
        repr_name, MVM_6model_get_stable_debug_name(tc, st), (int)repr_data->struct_size, \
        (int)repr_data->struct_align, (int)repr_data->num_attributes, (int)repr_data->num_child_objs, \
        (int)num_classes, (int)num_slots, (int)kb4_largest_offset, (int)kb4_largest_child_slot, \
        (int)kb4_largest_initialize_slot, (int)kb4_inlined_members, (int)kb4_flattened_without_stable); \
} while (0)
/* KB4-CENSUS end */
'''

definitions = r'''/* KB4-CENSUS begin (uncommitted instrumentation: the helpers of every instrumented file) */
#include <stdio.h>
#include <stdarg.h>
#include <unistd.h>
#include <fcntl.h>
#include <time.h>
#include <pthread.h>
#define KB4_CENSUS_KEYS 2048
#define KB4_CENSUS_KEY_LENGTH 240
#define KB4_CENSUS_LAYOUTS 4096
#define KB4_CENSUS_ROOMS 65536
static int kb4_census_fd = -2;
static char kb4_census_tag[64];
static pthread_mutex_t kb4_census_mutex = PTHREAD_MUTEX_INITIALIZER;
static char kb4_census_keys[KB4_CENSUS_KEYS][KB4_CENSUS_KEY_LENGTH];
static unsigned long kb4_census_key_counts[KB4_CENSUS_KEYS];
static int kb4_census_key_count;
static struct { void *stable; int bits; int is_unsigned; const char *owner_repr; } kb4_census_layouts[KB4_CENSUS_LAYOUTS];
static int kb4_census_layout_count;
static void *kb4_census_rooms[KB4_CENSUS_ROOMS];
static int kb4_census_room_count;

static void kb4_census_write(const char *text, int length) {
    if (write(kb4_census_fd, text, length) < 0)
        return;
}
static void kb4_census_dump_counts(void) {
    char line[KB4_CENSUS_KEY_LENGTH + 160];
    int key_index;
    if (kb4_census_fd < 0)
        return;
    for (key_index = 0; key_index < kb4_census_key_count; key_index++) {
        int length = snprintf(line, sizeof(line), "%s\tCOUNT\t%lu\t%s\n", kb4_census_tag,
            kb4_census_key_counts[key_index], kb4_census_keys[key_index]);
        kb4_census_write(line, length);
    }
}
static int kb4_census_ready(void) {
    if (kb4_census_fd == -2) {
        pthread_mutex_lock(&kb4_census_mutex);
        if (kb4_census_fd == -2) {
            const char *census_path = getenv("MVM_KB4_CENSUS");
            int opened_fd = census_path ? open(census_path, O_WRONLY | O_CREAT | O_APPEND, 0644) : -1;
            if (opened_fd >= 0) {
                static char command_line[4000];
                static char header[4200];
                int command_fd = open("/proc/self/cmdline", O_RDONLY);
                ssize_t command_length = command_fd >= 0 ? read(command_fd, command_line, sizeof(command_line) - 1) : 0;
                ssize_t character_index;
                int header_length;
                if (command_fd >= 0)
                    close(command_fd);
                if (command_length < 0)
                    command_length = 0;
                for (character_index = 0; character_index < command_length; character_index++)
                    if (command_line[character_index] == '\0' || command_line[character_index] == '\t'
                            || command_line[character_index] == '\n')
                        command_line[character_index] = ' ';
                command_line[command_length] = '\0';
                snprintf(kb4_census_tag, sizeof(kb4_census_tag), "%ld.%ld", (long)getpid(), (long)time(NULL));
                header_length = snprintf(header, sizeof(header), "%s\tPROCESS\t%s\n", kb4_census_tag, command_line);
                if (write(opened_fd, header, header_length) < 0)
                    opened_fd = -1;
                else
                    atexit(kb4_census_dump_counts);
            }
            kb4_census_fd = opened_fd;
        }
        pthread_mutex_unlock(&kb4_census_mutex);
    }
    return kb4_census_fd >= 0;
}
void kb4_census_log(const char *format, ...) {
    char line[1600];
    va_list args;
    int prefix_length, length;
    if (!kb4_census_ready())
        return;
    prefix_length = snprintf(line, sizeof(line), "%s\t", kb4_census_tag);
    va_start(args, format);
    length = prefix_length + vsnprintf(line + prefix_length, sizeof(line) - prefix_length, format, args);
    va_end(args);
    if (length > (int)sizeof(line) - 1) {
        length = (int)sizeof(line) - 1;
        line[length - 1] = '\n';
    }
    kb4_census_write(line, length);
}
void kb4_census_count(const char *format, ...) {
    char key[KB4_CENSUS_KEY_LENGTH];
    va_list args;
    int key_index, is_new = 0, is_lost = 0;
    if (!kb4_census_ready())
        return;
    va_start(args, format);
    vsnprintf(key, sizeof(key), format, args);
    va_end(args);
    pthread_mutex_lock(&kb4_census_mutex);
    for (key_index = 0; key_index < kb4_census_key_count; key_index++)
        if (strcmp(kb4_census_keys[key_index], key) == 0)
            break;
    if (key_index == kb4_census_key_count) {
        if (kb4_census_key_count < KB4_CENSUS_KEYS) {
            strcpy(kb4_census_keys[key_index], key);
            kb4_census_key_count++;
            is_new = 1;
        }
        else {
            is_lost = 1;
        }
    }
    if (!is_lost)
        kb4_census_key_counts[key_index]++;
    pthread_mutex_unlock(&kb4_census_mutex);
    if (is_new)
        kb4_census_log("FIRST\t%s\n", key);
    if (is_lost)
        kb4_census_log("UNCOUNTED\t%s\n", key);
}
/* The types a native-call REPR took a layout from, with the width taken. */
static void kb4_census_note_layout(void *member_stable, int bits, int is_unsigned, const char *owner_repr) {
    int layout_index;
    pthread_mutex_lock(&kb4_census_mutex);
    for (layout_index = 0; layout_index < kb4_census_layout_count; layout_index++)
        if (kb4_census_layouts[layout_index].stable == member_stable)
            break;
    if (layout_index == kb4_census_layout_count && kb4_census_layout_count < KB4_CENSUS_LAYOUTS) {
        kb4_census_layouts[layout_index].stable      = member_stable;
        kb4_census_layouts[layout_index].bits        = bits;
        kb4_census_layouts[layout_index].is_unsigned = is_unsigned;
        kb4_census_layouts[layout_index].owner_repr  = owner_repr;
        kb4_census_layout_count++;
    }
    pthread_mutex_unlock(&kb4_census_mutex);
}
/* The addresses of the rooms of inlined members that were bound or got. */
static unsigned kb4_census_room_slot(void *room) {
    return (unsigned)(((uintptr_t)room >> 3) * 2654435761u) % KB4_CENSUS_ROOMS;
}
static int kb4_census_is_room(void *address) {
    unsigned room_slot = kb4_census_room_slot(address);
    int found = 0, probes;
    if (!address)
        return 0;
    pthread_mutex_lock(&kb4_census_mutex);
    for (probes = 0; probes < KB4_CENSUS_ROOMS && kb4_census_rooms[room_slot]; probes++) {
        if (kb4_census_rooms[room_slot] == address) {
            found = 1;
            break;
        }
        room_slot = (room_slot + 1) % KB4_CENSUS_ROOMS;
    }
    pthread_mutex_unlock(&kb4_census_mutex);
    return found;
}
static void kb4_census_note_room(void *room) {
    unsigned room_slot = kb4_census_room_slot(room);
    int probes;
    if (!room)
        return;
    pthread_mutex_lock(&kb4_census_mutex);
    if (kb4_census_room_count < KB4_CENSUS_ROOMS / 2) {
        for (probes = 0; probes < KB4_CENSUS_ROOMS && kb4_census_rooms[room_slot]; probes++) {
            if (kb4_census_rooms[room_slot] == room)
                break;
            room_slot = (room_slot + 1) % KB4_CENSUS_ROOMS;
        }
        if (!kb4_census_rooms[room_slot]) {
            kb4_census_rooms[room_slot] = room;
            kb4_census_room_count++;
        }
    }
    pthread_mutex_unlock(&kb4_census_mutex);
}
static int kb4_census_composed(MVMObject *type) {
    switch (REPR(type)->ID) {
        case MVM_REPR_ID_P6int:
            return STABLE(type)->REPR_data ? ((MVMP6intREPRData *)STABLE(type)->REPR_data)->composed : 0;
        case MVM_REPR_ID_P6num:
            return STABLE(type)->REPR_data ? ((MVMP6numREPRData *)STABLE(type)->REPR_data)->composed : 0;
        case MVM_REPR_ID_MVMCStruct:
        case MVM_REPR_ID_MVMCPPStruct:
        case MVM_REPR_ID_MVMCUnion:
        case MVM_REPR_ID_MVMCArray:
            return STABLE(type)->REPR_data ? 1 : 0;
        default:
            return -1;
    }
}
void kb4_census_member(MVMThreadContext *tc, const char *owner_repr, MVMSTable *owner_st,
        MVMObject *member_type, MVMint64 inlined, MVMint32 bits, MVMint32 align,
        MVMObject *dimensions, MVMint64 num_dimensions) {
    const MVMStorageSpec *spec;
    const char *member_kind = "reference";
    const char *dimensions_repr = "none";
    const char *element_name = "-";
    int dimensions_concrete = 0, element_composed = -1;
    MVMint32 member_repr_id;
    MVMint64 dim_one = -1;
    if (!kb4_census_ready())
        return;
    spec = REPR(member_type)->get_storage_spec(tc, STABLE(member_type));
    member_repr_id = REPR(member_type)->ID;
    if (spec->inlineable == MVM_STORAGE_SPEC_INLINED
            && (spec->boxed_primitive == MVM_STORAGE_SPEC_BP_INT
             || spec->boxed_primitive == MVM_STORAGE_SPEC_BP_UINT64
             || spec->boxed_primitive == MVM_STORAGE_SPEC_BP_NUM)) {
        member_kind = "flattened";
        kb4_census_note_layout(STABLE(member_type), spec->bits, spec->is_unsigned, owner_repr);
    }
    else if (!(spec->can_box & MVM_STORAGE_SPEC_CAN_BOX_STR) && inlined
            && (member_repr_id == MVM_REPR_ID_MVMCArray || member_repr_id == MVM_REPR_ID_MVMCStruct
             || member_repr_id == MVM_REPR_ID_MVMCPPStruct || member_repr_id == MVM_REPR_ID_MVMCUnion)) {
        member_kind = "inlined";
        if (member_repr_id == MVM_REPR_ID_MVMCArray && STABLE(member_type)->REPR_data) {
            MVMCArrayREPRData *carray_repr_data = (MVMCArrayREPRData *)STABLE(member_type)->REPR_data;
            MVMObject *element_type = carray_repr_data->elem_type;
            if (element_type) {
                element_name     = MVM_6model_get_debug_name(tc, element_type);
                element_composed = kb4_census_composed(element_type);
                if (carray_repr_data->elem_kind == MVM_CARRAY_ELEM_KIND_NUMERIC) {
                    const MVMStorageSpec *element_spec = REPR(element_type)->get_storage_spec(tc, STABLE(element_type));
                    kb4_census_note_layout(STABLE(element_type), element_spec->bits, element_spec->is_unsigned, owner_repr);
                }
            }
            /* The call compose itself made, for the same object. */
            if (num_dimensions > 0)
                dim_one = MVM_repr_at_pos_i(tc, dimensions, 0);
        }
    }
    if (dimensions && !MVM_is_null(tc, dimensions)) {
        dimensions_repr     = REPR(dimensions)->name;
        dimensions_concrete = IS_CONCRETE(dimensions) ? 1 : 0;
    }
    kb4_census_log("MEMBER\t%s\t%s\t%s\t%s\t%s\tbits=%d\talign=%d\tcomposed=%d\tused=%d\tdimensions=%s:%d\tnum_dimensions=%ld\tdim_one=%ld\telement=%s:%d\n",
        owner_repr, owner_st ? MVM_6model_get_stable_debug_name(tc, owner_st) : "?",
        MVM_6model_get_debug_name(tc, member_type), REPR(member_type)->name, member_kind,
        (int)bits, (int)align, kb4_census_composed(member_type), (int)STABLE(member_type)->type_has_been_used,
        dimensions_repr, dimensions_concrete, (long)num_dimensions, (long)dim_one, element_name, element_composed);
}
void kb4_census_element(MVMThreadContext *tc, const char *owner_repr, const char *site,
        MVMObject *element_type) {
    const MVMStorageSpec *spec;
    if (!kb4_census_ready() || !element_type)
        return;
    spec = REPR(element_type)->get_storage_spec(tc, STABLE(element_type));
    if (REPR(element_type)->ID == MVM_REPR_ID_P6int || REPR(element_type)->ID == MVM_REPR_ID_P6num)
        kb4_census_note_layout(STABLE(element_type), spec->bits, spec->is_unsigned, owner_repr);
    kb4_census_count("ELEMENT owner=%s site=%s element=%s repr=%s bits=%d unsigned=%d composed=%d used=%d",
        owner_repr, site, MVM_6model_get_debug_name(tc, element_type), REPR(element_type)->name,
        (int)spec->bits, (int)spec->is_unsigned, kb4_census_composed(element_type),
        (int)STABLE(element_type)->type_has_been_used);
}
void kb4_census_p6_compose(MVMThreadContext *tc, const char *repr_name, MVMSTable *st,
        int new_bits, int new_is_unsigned, int composed) {
    const char *owner_repr = NULL;
    int laid_bits = 0, laid_is_unsigned = 0, layout_index;
    if (!kb4_census_ready())
        return;
    pthread_mutex_lock(&kb4_census_mutex);
    for (layout_index = 0; layout_index < kb4_census_layout_count; layout_index++)
        if (kb4_census_layouts[layout_index].stable == (void *)st) {
            owner_repr       = kb4_census_layouts[layout_index].owner_repr;
            laid_bits        = kb4_census_layouts[layout_index].bits;
            laid_is_unsigned = kb4_census_layouts[layout_index].is_unsigned;
            break;
        }
    pthread_mutex_unlock(&kb4_census_mutex);
    if (owner_repr)
        kb4_census_log("P6COMPOSE\t%s\t%s\tlaid-out-by=%s\tlaid_bits=%d\tlaid_unsigned=%d\tnew_bits=%d\tnew_unsigned=%d\tcomposed=%d\tused=%d\t%s\n",
            repr_name, MVM_6model_get_stable_debug_name(tc, st), owner_repr, laid_bits, laid_is_unsigned,
            new_bits, new_is_unsigned, composed, (int)st->type_has_been_used,
            new_bits != laid_bits || new_is_unsigned != laid_is_unsigned ? "would-refuse" : "same");
    else {
        const MVMStorageSpec *spec = st->REPR->get_storage_spec(tc, st);
        kb4_census_count("P6COMPOSE repr=%s not-laid-out composed=%d used=%d changes=%d", repr_name, composed,
            (int)st->type_has_been_used, new_bits != spec->bits || new_is_unsigned != spec->is_unsigned ? 1 : 0);
    }
}
static void * kb4_census_c_memory(MVMObject *value) {
    switch (REPR(value)->ID) {
        case MVM_REPR_ID_MVMCStruct:   return ((MVMCStruct *)value)->body.cstruct;
        case MVM_REPR_ID_MVMCPPStruct: return ((MVMCPPStruct *)value)->body.cppstruct;
        case MVM_REPR_ID_MVMCUnion:    return ((MVMCUnion *)value)->body.cunion;
        case MVM_REPR_ID_MVMCArray:    return ((MVMCArray *)value)->body.storage;
        default:                       return NULL;
    }
}
static MVMint64 kb4_census_struct_size(MVMObject *type) {
    if (!STABLE(type)->REPR_data)
        return -1;
    switch (REPR(type)->ID) {
        case MVM_REPR_ID_MVMCStruct:   return ((MVMCStructREPRData *)STABLE(type)->REPR_data)->struct_size;
        case MVM_REPR_ID_MVMCPPStruct: return ((MVMCPPStructREPRData *)STABLE(type)->REPR_data)->struct_size;
        case MVM_REPR_ID_MVMCUnion:    return ((MVMCUnionREPRData *)STABLE(type)->REPR_data)->struct_size;
        default:                       return -1;
    }
}
void kb4_census_get(MVMThreadContext *tc, const char *owner_repr, MVMObject *member_type,
        int cached, int inlined, void *room) {
    if (!kb4_census_ready())
        return;
    kb4_census_count("GET owner=%s kind=%s inlined=%d %s", owner_repr,
        member_type ? REPR(member_type)->name : "?", inlined, cached ? "cached" : "uncached");
    if (inlined)
        kb4_census_note_room(room);
}
void kb4_census_bind(MVMThreadContext *tc, const char *owner_repr, MVMObject *value,
        MVMObject *member_type, int inlined, void *room) {
    const char *value_state = "typeobject", *type_verdict = "-", *memory_verdict = "none";
    char size_verdict[32] = "-";
    if (!kb4_census_ready())
        return;
    if (value && IS_CONCRETE(value)) {
        void *value_memory = kb4_census_c_memory(value);
        value_state = "concrete";
        if (member_type) {
            if (STABLE(value) == STABLE(member_type))
                type_verdict = "exact";
            else if (REPR(value)->ID == REPR(member_type)->ID)
                type_verdict = "same-repr-other-type";
            else
                type_verdict = "other-repr";
            if (STABLE(value) != STABLE(member_type))
                kb4_census_log("BINDTYPE\tmember=%s\tvalue=%s\n", MVM_6model_get_debug_name(tc, member_type),
                    MVM_6model_get_debug_name(tc, value));
            if (REPR(value)->ID == REPR(member_type)->ID) {
                if (REPR(value)->ID == MVM_REPR_ID_MVMCArray)
                    snprintf(size_verdict, sizeof(size_verdict), "managed=%d", (int)((MVMCArray *)value)->body.managed);
                else if (kb4_census_struct_size(member_type) >= 0) {
                    MVMint64 value_size  = kb4_census_struct_size(STABLE(value)->WHAT);
                    MVMint64 member_size = kb4_census_struct_size(member_type);
                    snprintf(size_verdict, sizeof(size_verdict), "%s",
                        value_size == member_size ? "same" : value_size > member_size ? "wider" : "narrower");
                }
            }
        }
        if (value_memory)
            memory_verdict = value_memory == room && inlined ? "this-room"
                           : kb4_census_is_room(value_memory) ? "another-room" : "own";
    }
    kb4_census_count("BIND owner=%s kind=%s inlined=%d value=%s type=%s size=%s memory=%s", owner_repr,
        member_type ? REPR(member_type)->name : "?", inlined, value_state, type_verdict, size_verdict,
        memory_verdict);
    if (inlined)
        kb4_census_note_room(room);
}
void kb4_census_unsigned_argument(MVMThreadContext *tc, const char *target, MVMObject *value) {
    const MVMStorageSpec *spec;
    int is_negative = 0;
    if (!kb4_census_ready() || !value)
        return;
    spec = REPR(value)->get_storage_spec(tc, STABLE(value));
    /* The read the caller makes next; it throws here as it would there. */
    if (IS_CONCRETE(value))
        is_negative = MVM_repr_get_int(tc, value) < 0;
    kb4_census_count("UNSIGNED_ARG to=%s repr=%s bits=%d box_unsigned=%d negative=%d", target,
        REPR(value)->name, (int)spec->bits, (int)spec->is_unsigned, is_negative);
}
/* KB4-CENSUS end */
'''

def struct_pieces(repr_name, body_field, has_owner_and_dimensions):
    member_arguments = ('tc, "%s", st, type, inlined, bits, align, dimensions, num_dimensions' % repr_name
                        if has_owner_and_dimensions
                        else 'tc, "%s", NULL, type, inlined, bits, align, NULL, 0' % repr_name)
    room = '(char *)body->%s + repr_data->struct_offsets[slot]' % body_field
    return [
    ('#include "moar.h"\n', prototypes),
    ('            if (bits % 8) {\n',
     '            /* KB4-CENSUS begin */\n'
     '            kb4_census_member(%s);\n'
     '            /* KB4-CENSUS end */\n'
     '            if (bits %% 8) {\n' % member_arguments),
    ('    MVM_gc_allocate_gen2_default_clear(tc);\n    st->REPR_data = repr_data;\n}\n',
     '    MVM_gc_allocate_gen2_default_clear(tc);\n'
     '    /* KB4-CENSUS begin */\n'
     '    KB4_CENSUS_STRUCT_COMPOSE("%s", MVM%sREPRData);\n'
     '    /* KB4-CENSUS end */\n'
     '    st->REPR_data = repr_data;\n}\n' % (repr_name, repr_name)),
    ('    repr_data->initialize_slots[i] = -1;\n\n    st->REPR_data = repr_data;\n}\n',
     '    repr_data->initialize_slots[i] = -1;\n\n'
     '    /* KB4-CENSUS begin */\n'
     '    KB4_CENSUS_STRUCT_READ("%s");\n'
     '    /* KB4-CENSUS end */\n'
     '    st->REPR_data = repr_data;\n}\n' % repr_name),
    ('                MVMObject *typeobj = repr_data->member_types[slot];\n'
     '                MVMObject *obj     = body->child_objs[real_slot];\n'
     '                if (!obj) {\n',
     '                MVMObject *typeobj = repr_data->member_types[slot];\n'
     '                MVMObject *obj     = body->child_objs[real_slot];\n'
     '                /* KB4-CENSUS begin */\n'
     '                kb4_census_get(tc, "%s", typeobj, obj != NULL,\n'
     '                    (repr_data->attribute_locations[slot] & 8) != 0, %s);\n'
     '                /* KB4-CENSUS end */\n'
     '                if (!obj) {\n' % (repr_name, room)),
    ('                if (IS_CONCRETE(value)) {\n                    void *cobj       = NULL;\n',
     '                /* KB4-CENSUS begin */\n'
     '                kb4_census_bind(tc, "%s", value, repr_data->member_types[slot],\n'
     '                    (repr_data->attribute_locations[slot] & 8) != 0, %s);\n'
     '                /* KB4-CENSUS end */\n'
     '                if (IS_CONCRETE(value)) {\n                    void *cobj       = NULL;\n' % (repr_name, room)),
    ]

carray_pieces = [
('#include "moar.h"\n', prototypes),
('''        MVM_ASSIGN_REF(tc, &(st->header), repr_data->elem_type, type);
        st->REPR_data = repr_data;
''', '''        /* KB4-CENSUS begin */
        MVMCArrayREPRData *kb4_previous_repr_data = (MVMCArrayREPRData *)st->REPR_data;
        MVMint32   kb4_previous_elem_size = kb4_previous_repr_data ? kb4_previous_repr_data->elem_size : 0;
        MVMint32   kb4_previous_elem_kind = kb4_previous_repr_data ? kb4_previous_repr_data->elem_kind : 0;
        MVMObject *kb4_previous_elem_type = kb4_previous_repr_data ? kb4_previous_repr_data->elem_type : NULL;
        /* KB4-CENSUS end */
        MVM_ASSIGN_REF(tc, &(st->header), repr_data->elem_type, type);
        st->REPR_data = repr_data;
'''),
(r'''                "  and types with representation: CArray, CPointer, CStruct, CPPStruct and CUnion");
        }
    }
    else {
        MVM_exception_throw_adhoc(tc, "CArray representation requires a typed array");
''', r'''                "  and types with representation: CArray, CPointer, CStruct, CPPStruct and CUnion");
        }
        /* KB4-CENSUS begin */
        kb4_census_log("COMPOSE\tCArray\t%s\t%s\t%s\telem_size=%d\telem_kind=%d\n",
            MVM_6model_get_stable_debug_name(tc, st), kb4_previous_repr_data ? "second" : "first",
            !kb4_previous_repr_data ? "-"
                : kb4_previous_elem_size == repr_data->elem_size && kb4_previous_elem_kind == repr_data->elem_kind
                    && kb4_previous_elem_type == repr_data->elem_type ? "identical" : "differs",
            (int)repr_data->elem_size, (int)repr_data->elem_kind);
        kb4_census_element(tc, "CArray", "compose", type);
        /* KB4-CENSUS end */
    }
    else {
        MVM_exception_throw_adhoc(tc, "CArray representation requires a typed array");
'''),
('''    repr_data->elem_kind = MVM_serialization_read_int(tc, reader);

    st->REPR_data = repr_data;
''', '''    repr_data->elem_kind = MVM_serialization_read_int(tc, reader);

    /* KB4-CENSUS begin */
    kb4_census_count("READ CArray elem_size=%d elem_kind=%d", (int)repr_data->elem_size, (int)repr_data->elem_kind);
    /* KB4-CENSUS end */
    st->REPR_data = repr_data;
'''),
]

multidim_pieces = [
('#include "moar.h"\n', prototypes),
(r'''        st->REPR_data = repr_data;
    }
    else {
        MVM_exception_throw_adhoc(tc,
            "MultiDimArray REPR must be composed with array information");
''', r'''        /* KB4-CENSUS begin */
        {
            MVMMultiDimArrayREPRData *kb4_previous = (MVMMultiDimArrayREPRData *)st->REPR_data;
            if (kb4_previous)
                kb4_census_log("COMPOSE\tMultiDimArray\t%s\tsecond\t%s\tnum_dimensions=%ld\tslot_type=%d\n",
                    MVM_6model_get_stable_debug_name(tc, st),
                    kb4_previous->num_dimensions == repr_data->num_dimensions
                        && kb4_previous->slot_type == repr_data->slot_type
                        && kb4_previous->elem_size == repr_data->elem_size ? "identical" : "differs",
                    (long)repr_data->num_dimensions, (int)repr_data->slot_type);
            else
                kb4_census_count("COMPOSE MultiDimArray first num_dimensions=%ld slot_type=%d",
                    (long)repr_data->num_dimensions, (int)repr_data->slot_type);
            if (!MVM_is_null(tc, type))
                kb4_census_element(tc, "MultiDimArray", "compose", type);
        }
        /* KB4-CENSUS end */
        st->REPR_data = repr_data;
    }
    else {
        MVM_exception_throw_adhoc(tc,
            "MultiDimArray REPR must be composed with array information");
'''),
('''    num_dims = MVM_serialization_read_int(tc, reader);
''', '''    num_dims = MVM_serialization_read_int(tc, reader);
    /* KB4-CENSUS begin */
    kb4_census_count("READ MultiDimArray num_dimensions=%ld", (long)num_dims);
    /* KB4-CENSUS end */
'''),
('''            spec_to_repr_data(tc, repr_data, REPR(type)->get_storage_spec(tc, STABLE(type)));
''', '''            spec_to_repr_data(tc, repr_data, REPR(type)->get_storage_spec(tc, STABLE(type)));
            /* KB4-CENSUS begin */
            kb4_census_element(tc, "MultiDimArray", "reader", type);
            /* KB4-CENSUS end */
'''),
('''            memcpy(body->dimensions, dimensions, num_dimensions * sizeof(MVMint64));
        }
        else {
            MVM_exception_throw_adhoc(tc, "MultiDimArray: can only set dimensions once");
''', '''            memcpy(body->dimensions, dimensions, num_dimensions * sizeof(MVMint64));
            /* KB4-CENSUS begin */
            kb4_census_count("SETDIM ok");
            /* KB4-CENSUS end */
        }
        else {
            /* KB4-CENSUS begin */
            kb4_census_count("SETDIM cas-failed");
            /* KB4-CENSUS end */
            MVM_exception_throw_adhoc(tc, "MultiDimArray: can only set dimensions once");
'''),
('''    if (src_body->slots.any) {
        size_t dim_size  = repr_data->num_dimensions * sizeof(MVMint64);
''', '''    /* KB4-CENSUS begin */
    kb4_census_count("MDCLONE source_storage=%d destination_dimensions_block=%d",
        src_body->slots.any ? 1 : 0, dest_body->dimensions ? 1 : 0);
    /* KB4-CENSUS end */
    if (src_body->slots.any) {
        size_t dim_size  = repr_data->num_dimensions * sizeof(MVMint64);
'''),
]

nativeref_pieces = [
('#include "moar.h"\n', prototypes),
(r'''                repr_data->is_unsigned    = spec->is_unsigned;
                st->REPR_data             = repr_data;
''', r'''                repr_data->is_unsigned    = spec->is_unsigned;
                /* KB4-CENSUS begin */
                {
                    MVMNativeRefREPRData *kb4_previous = (MVMNativeRefREPRData *)st->REPR_data;
                    if (kb4_previous)
                        kb4_census_log("COMPOSE\tNativeRef\t%s\tsecond\t%s\tprimitive_type=%d\tref_kind=%d\tis_unsigned=%d\n",
                            MVM_6model_get_stable_debug_name(tc, st),
                            kb4_previous->primitive_type == repr_data->primitive_type
                                && kb4_previous->ref_kind == repr_data->ref_kind
                                && kb4_previous->is_unsigned == repr_data->is_unsigned ? "identical" : "differs",
                            (int)repr_data->primitive_type, (int)repr_data->ref_kind, (int)repr_data->is_unsigned);
                    else
                        kb4_census_count("COMPOSE NativeRef first primitive_type=%d ref_kind=%d is_unsigned=%d",
                            (int)repr_data->primitive_type, (int)repr_data->ref_kind, (int)repr_data->is_unsigned);
                    kb4_census_element(tc, "NativeRef", "compose", type);
                }
                /* KB4-CENSUS end */
                st->REPR_data             = repr_data;
'''),
('''    repr_data->is_unsigned    = MVM_serialization_read_int(tc, reader);
    st->REPR_data = repr_data;
''', '''    repr_data->is_unsigned    = MVM_serialization_read_int(tc, reader);
    /* KB4-CENSUS begin */
    kb4_census_count("READ NativeRef primitive_type=%d ref_kind=%d is_unsigned=%d",
        (int)repr_data->primitive_type, (int)repr_data->ref_kind, (int)repr_data->is_unsigned);
    /* KB4-CENSUS end */
    st->REPR_data = repr_data;
'''),
]

nativecall_repr_pieces = [
('#include "moar.h"\n', prototypes),
('''    body->variadic = MVM_serialization_read_int(tc, reader);
''', '''    body->variadic = MVM_serialization_read_int(tc, reader);
    /* KB4-CENSUS begin */
    kb4_census_count("READ NativeCall num_args=%d variadic=%d", (int)body->num_args, (int)body->variadic);
    /* KB4-CENSUS end */
'''),
]

p6int_pieces = [
('#include "moar.h"\n', prototypes),
('''        if ((repr_data->composed || st->type_has_been_used)
                && (new_bits != repr_data->bits || new_is_unsigned != repr_data->is_unsigned)) {
''', '''        /* KB4-CENSUS begin */
        kb4_census_p6_compose(tc, "P6int", st, (int)new_bits, (int)new_is_unsigned, (int)repr_data->composed);
        /* KB4-CENSUS end */
        if ((repr_data->composed || st->type_has_been_used)
                && (new_bits != repr_data->bits || new_is_unsigned != repr_data->is_unsigned)) {
'''),
]

p6num_pieces = [
('#include "moar.h"\n', prototypes),
('''        if ((repr_data->composed || st->type_has_been_used) && new_bits != repr_data->bits) {
''', '''        /* KB4-CENSUS begin */
        kb4_census_p6_compose(tc, "P6num", st, (int)new_bits, 0, (int)repr_data->composed);
        /* KB4-CENSUS end */
        if ((repr_data->composed || st->type_has_been_used) && new_bits != repr_data->bits) {
'''),
]

def unsigned_unmarshal_piece(c_type, target):
    plain = '    return (%s)MVM_repr_get_int(tc, value);\n' % c_type
    return (plain,
            '    /* KB4-CENSUS begin */\n'
            '    kb4_census_unsigned_argument(tc, "%s", value);\n'
            '    /* KB4-CENSUS end */\n' % target + plain)

nativecall_pieces = [
('#include "moar.h"\n', prototypes + definitions),
('''            case MVM_REPR_ID_P6int:
                if (MVMP6int_is_unsigned(STABLE(value))) {
''', '''            case MVM_REPR_ID_P6int:
                /* KB4-CENSUS begin */
                kb4_census_count("VARIADIC P6int bits=%d unsigned=%d",
                    (int)((MVMP6intREPRData *)STABLE(value)->REPR_data)->bits, (int)MVMP6int_is_unsigned(STABLE(value)));
                /* KB4-CENSUS end */
                if (MVMP6int_is_unsigned(STABLE(value))) {
'''),
('''    else if (args.callsite->arg_flags[pos + 1] & MVM_CALLSITE_ARG_INT) {
        return MVM_NATIVECALL_ARG_LONG;
    }
    else if (args.callsite->arg_flags[pos + 1] & MVM_CALLSITE_ARG_UINT) {
        return MVM_NATIVECALL_ARG_ULONG;
''', '''    else if (args.callsite->arg_flags[pos + 1] & MVM_CALLSITE_ARG_INT) {
        /* KB4-CENSUS begin */
        kb4_census_count("VARIADIC register int");
        /* KB4-CENSUS end */
        return MVM_NATIVECALL_ARG_LONG;
    }
    else if (args.callsite->arg_flags[pos + 1] & MVM_CALLSITE_ARG_UINT) {
        /* KB4-CENSUS begin */
        kb4_census_count("VARIADIC register uint");
        /* KB4-CENSUS end */
        return MVM_NATIVECALL_ARG_ULONG;
'''),
unsigned_unmarshal_piece('unsigned char', 'uchar'),
unsigned_unmarshal_piece('unsigned short', 'ushort'),
unsigned_unmarshal_piece('unsigned int', 'uint'),
unsigned_unmarshal_piece('unsigned long', 'ulong'),
unsigned_unmarshal_piece('unsigned long long', 'ulonglong'),
(r'''        MVM_exception_throw_adhoc_free(tc, waste, "Cannot locate native library '%s': %s", waste[0], dlerror());
''', r'''        /* KB4-CENSUS begin */
        kb4_census_log("SETUP_FAILED\tlibrary\t%s\n", waste[0] ? waste[0] : "(null)");
        /* KB4-CENSUS end */
        MVM_exception_throw_adhoc_free(tc, waste, "Cannot locate native library '%s': %s", waste[0], dlerror());
'''),
(r'''            MVM_exception_throw_adhoc_free(tc, waste, "Cannot locate symbol '%s' in native library '%s'",
                waste[0], waste[1]);
''', r'''            /* KB4-CENSUS begin */
            kb4_census_log("SETUP_FAILED\tsymbol\t%s\n", waste[0] ? waste[0] : "(null)");
            /* KB4-CENSUS end */
            MVM_exception_throw_adhoc_free(tc, waste, "Cannot locate symbol '%s' in native library '%s'",
                waste[0], waste[1]);
'''),
(r'''    MVMNativeCallBody *body = MVM_nativecall_get_nc_body(tc, site);

    body->lib_name = lib_name;
''', r'''    MVMNativeCallBody *body = MVM_nativecall_get_nc_body(tc, site);

    /* KB4-CENSUS begin */
    const char *kb4_build_state = body->lib_handle ? "built"
        : body->arg_types || body->arg_info || body->lib_name || body->sym_name ? "unset-with-data" : "empty";
    MVMint16  kb4_previous_num_args  = body->num_args;
    MVMint16  kb4_previous_ret_type  = body->ret_type;
    MVMint16 *kb4_previous_arg_types = body->arg_types;
    int       kb4_entry_point_was_set = body->entry_point ? 1 : 0;
    char      kb4_previous_sym[160], kb4_previous_lib[160], kb4_new_sym[160];
    snprintf(kb4_previous_sym, sizeof(kb4_previous_sym), "%s", body->sym_name ? body->sym_name : "");
    snprintf(kb4_previous_lib, sizeof(kb4_previous_lib), "%s", body->lib_name ? body->lib_name : "");
    snprintf(kb4_new_sym, sizeof(kb4_new_sym), "%s", sym_name);
    /* KB4-CENSUS end */
    body->lib_name = lib_name;
'''),
(r'''    MVM_nativecall_setup(tc, body, interval_id);

    MVM_telemetry_interval_stop(tc, interval_id, "nativecall built");
''', r'''    /* KB4-CENSUS begin */
    {
        const char *kb4_build_verdict = "-";
        if (strcmp(kb4_build_state, "empty") != 0) {
            MVMint16 kb4_arg_index;
            kb4_build_verdict = "identical";
            if (kb4_previous_num_args != body->num_args || kb4_previous_ret_type != body->ret_type
                    || !kb4_previous_arg_types || strcmp(kb4_previous_sym, kb4_new_sym) != 0
                    || strcmp(kb4_previous_lib, body->lib_name ? body->lib_name : "") != 0)
                kb4_build_verdict = "differs";
            else for (kb4_arg_index = 0; kb4_arg_index < body->num_args; kb4_arg_index++)
                if (kb4_previous_arg_types[kb4_arg_index] != body->arg_types[kb4_arg_index]) {
                    kb4_build_verdict = "differs";
                    break;
                }
        }
        kb4_census_log("BUILD\t%s\t%s\tlib=%s\tsym=%s\tnum_args=%d\tprevious_sym=%s\tprevious_num_args=%d\tentry_point_was_set=%d\n",
            kb4_build_state, kb4_build_verdict, body->lib_name ? body->lib_name : "", kb4_new_sym,
            (int)body->num_args, kb4_previous_sym, (int)kb4_previous_num_args, kb4_entry_point_was_set);
    }
    /* KB4-CENSUS end */
    MVM_nativecall_setup(tc, body, interval_id);

    MVM_telemetry_interval_stop(tc, interval_id, "nativecall built");
'''),
(r'''static MVMObject * nativecall_cast(MVMThreadContext *tc, MVMObject *target_spec, MVMObject *target_type, void *cpointer_body) {
    MVMObject *result = NULL;
''', r'''static MVMObject * nativecall_cast(MVMThreadContext *tc, MVMObject *target_spec, MVMObject *target_type, void *cpointer_body) {
    MVMObject *result = NULL;
    /* KB4-CENSUS begin */
    {
        MVMuint32 kb4_target_id = REPR(target_type)->ID;
        if (kb4_target_id == MVM_REPR_ID_P6opaque || kb4_target_id == MVM_REPR_ID_P6int
                || kb4_target_id == MVM_REPR_ID_P6num) {
            /* The call the arm below makes. */
            const MVMStorageSpec *kb4_spec = REPR(target_spec)->get_storage_spec(tc, STABLE(target_spec));
            kb4_census_count("CAST target_repr=%s bits=%d unsigned=%d can_box=%d composed=-", REPR(target_type)->name,
                (int)kb4_spec->bits, (int)kb4_spec->is_unsigned, (int)kb4_spec->can_box);
        }
        else
            kb4_census_count("CAST target_repr=%s bits=- unsigned=- can_box=- composed=%d", REPR(target_type)->name,
                STABLE(target_type)->REPR_data ? 1 : 0);
    }
    /* KB4-CENSUS end */
'''),
(r'''MVMint64 MVM_nativecall_sizeof(MVMThreadContext *tc, MVMObject *obj) {
''', r'''MVMint64 MVM_nativecall_sizeof(MVMThreadContext *tc, MVMObject *obj) {
    /* KB4-CENSUS begin */
    {
        const MVMStorageSpec *kb4_spec = REPR(obj)->get_storage_spec(tc, STABLE(obj));
        kb4_census_count("SIZEOF repr=%s bits=%d composed=%d", REPR(obj)->name, (int)kb4_spec->bits,
            STABLE(obj)->REPR_data ? 1 : 0);
    }
    /* KB4-CENSUS end */
'''),
]

files = [
    ('src/core/nativecall.c', nativecall_pieces),
    ('src/6model/reprs/CStruct.c', struct_pieces('CStruct', 'cstruct', True)),
    ('src/6model/reprs/CPPStruct.c', struct_pieces('CPPStruct', 'cppstruct', True)),
    ('src/6model/reprs/CUnion.c', struct_pieces('CUnion', 'cunion', False)),
    ('src/6model/reprs/CArray.c', carray_pieces),
    ('src/6model/reprs/MultiDimArray.c', multidim_pieces),
    ('src/6model/reprs/NativeRef.c', nativeref_pieces),
    ('src/6model/reprs/NativeCall.c', nativecall_repr_pieces),
    ('src/6model/reprs/P6int.c', p6int_pieces),
    ('src/6model/reprs/P6num.c', p6num_pieces),
]

action = sys.argv[1]
assert action in ('apply', 'remove')
new_texts = []
for path, pieces in files:
    text = open(path).read()
    for plain, instrumented in pieces:
        old, new = (plain, instrumented) if action == 'apply' else (instrumented, plain)
        assert text.count(old) == 1, '%s: expected exactly one place, found %d, for:\n%s' % (path, text.count(old), old)
        text = text.replace(old, new)
    new_texts.append((path, text))
# Nothing is written unless every piece of every file found its place.
for path, text in new_texts:
    open(path, 'w').write(text)
