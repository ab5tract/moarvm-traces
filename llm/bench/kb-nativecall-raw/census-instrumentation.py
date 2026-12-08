#!/usr/bin/env python3
# census-instrumentation.py apply|remove: uncommitted instrumentation of
# src/core/nativecall.c and src/6model/reprs/CStruct.c as they are at the tip
# of zig-known-bugs (240095695), for scratch builds (kbt-*) of the C control
# (-Dzig-reprs=false). Run from the MoarVM checkout; "remove" restores both
# files' text exactly. The form is that of
# kb-p6opaque-raw/census-instrumentation.py. It changes no behaviour: it asks
# the code the questions kb-nativecall-proposal.md leaves to the evidence job
# ("Runs for the evidence job"), writing one tab-separated line per event to
# the file named by MVM_KB4_CENSUS (one write(2) each, O_APPEND).
#
# Events:
#   SIZEOF  <P6int|P6num> <bits>        every MVM_nativecall_sizeof of a P6int
#                                       or P6num type (bits 1/2/4 answer 0
#                                       today: D12, OB83)
#   BUILD   <first|rebuild>             every MVM_nativecall_build; "rebuild"
#                                       when the body already held arg_types
#                                       (the leak of OB57)
#   COMPOSE <name> <attrs> <size> <first|recompose>   every CStruct compose
#                                       ("recompose" when REPR_data was set:
#                                       OB58; the attrs/size show OB39's
#                                       laid-out members)
#   READ    <name> <attrs> <child> <struct_size>      every CStruct
#                                       deserialize_repr_data (the counts
#                                       OB48/OB55/OB59 trust)
#
# This instrumentation was written but is NOT build-verified (see the
# proposal, section 8); the apply/remove round-trip restores both files
# byte-for-byte (assert below), but whether it compiles is for the evidence
# job to confirm. The other native-call REPRs (CPPStruct, CUnion, CArray,
# MultiDimArray, NativeRef) and the OB34 unmarshal path are left to reading;
# extend this file on the same pattern if the evidence job wants their counts.
import sys

census_helper = """#include "moar.h"
/* KB4-CENSUS begin (uncommitted instrumentation) */
#include <stdio.h>
#include <stdarg.h>
#include <unistd.h>
#include <fcntl.h>
static void kb4_log(const char *format, ...) {
    static int census_fd = -2;
    char line[1024];
    va_list args;
    int length;
    if (census_fd == -2) {
        const char *census_path = getenv("MVM_KB4_CENSUS");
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
/* KB4-CENSUS end */
"""

nativecall_pieces = [
('#include "moar.h"\n#ifndef _WIN32', census_helper + '#ifndef _WIN32'),
("""    else if (REPR(obj)->ID == MVM_REPR_ID_P6int)
        return ((MVMP6intREPRData *)STABLE(obj)->REPR_data)->bits / 8;
    else if (REPR(obj)->ID == MVM_REPR_ID_P6num)
        return ((MVMP6numREPRData *)STABLE(obj)->REPR_data)->bits / 8;
""", """    else if (REPR(obj)->ID == MVM_REPR_ID_P6int) {
        kb4_log("SIZEOF\\tP6int\\t%d\\n", (int)((MVMP6intREPRData *)STABLE(obj)->REPR_data)->bits);
        return ((MVMP6intREPRData *)STABLE(obj)->REPR_data)->bits / 8;
    }
    else if (REPR(obj)->ID == MVM_REPR_ID_P6num) {
        kb4_log("SIZEOF\\tP6num\\t%d\\n", (int)((MVMP6numREPRData *)STABLE(obj)->REPR_data)->bits);
        return ((MVMP6numREPRData *)STABLE(obj)->REPR_data)->bits / 8;
    }
"""),
("""    /* Transform each of the args info structures into a flag. */
    MVMint16 num_args  = MVM_repr_elems(tc, in_arg_info);
""", """    /* KB4-CENSUS begin */
    kb4_log("BUILD\\t%s\\n", body->arg_types ? "rebuild" : "first");
    /* KB4-CENSUS end */
    /* Transform each of the args info structures into a flag. */
    MVMint16 num_args  = MVM_repr_elems(tc, in_arg_info);
"""),
]

cstruct_pieces = [
('#include "moar.h"\n\n/* This representation\'s function pointer table. */',
 census_helper + '\n/* This representation\'s function pointer table. */'),
("""    compute_allocation_strategy(tc, attr_info, repr_data, st);
    MVM_gc_allocate_gen2_default_clear(tc);
    st->REPR_data = repr_data;
}
""", """    compute_allocation_strategy(tc, attr_info, repr_data, st);
    MVM_gc_allocate_gen2_default_clear(tc);
    /* KB4-CENSUS begin */
    kb4_log("COMPOSE\\t%s\\t%u\\t%u\\t%s\\n", MVM_6model_get_stable_debug_name(tc, st),
        (unsigned)repr_data->num_attributes, (unsigned)repr_data->struct_size,
        st->REPR_data ? "recompose" : "first");
    /* KB4-CENSUS end */
    st->REPR_data = repr_data;
}
"""),
("""    repr_data->initialize_slots[i] = -1;

    st->REPR_data = repr_data;
}
""", """    repr_data->initialize_slots[i] = -1;

    /* KB4-CENSUS begin */
    kb4_log("READ\\t%s\\t%d\\t%d\\t%d\\n", MVM_6model_get_stable_debug_name(tc, st),
        (int)repr_data->num_attributes, (int)repr_data->num_child_objs, (int)repr_data->struct_size);
    /* KB4-CENSUS end */
    st->REPR_data = repr_data;
}
"""),
]

files = [
    ('src/core/nativecall.c', nativecall_pieces),
    ('src/6model/reprs/CStruct.c', cstruct_pieces),
]

action = sys.argv[1]
assert action in ('apply', 'remove')
for path, pieces in files:
    text = open(path).read()
    for plain, instrumented in pieces:
        old, new = (plain, instrumented) if action == 'apply' else (instrumented, plain)
        assert text.count(old) == 1, '%s: expected exactly one place for:\n%s' % (path, old)
        text = text.replace(old, new)
    open(path, 'w').write(text)
