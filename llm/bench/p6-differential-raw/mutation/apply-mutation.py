#!/usr/bin/env python3
"""apply-mutation.py MUTATION FILE: one deliberate defect in P6str.c, for the
mutation check of the P6str collector cases (p6-differential.md, section 9).
Each mutation replaces one piece of text that must occur exactly once.

  set-str       MVMP6str_set_str stores without the write barrier
  copy-to       copy_to stores without the write barrier
  deserialize   deserialize stores without the write barrier
  gc-mark       gc_mark does nothing
  gc-mark-collected
                gc_mark does nothing for a type whose debug name is
                "collected" (the type of p6str-diff.nqp's collector cases),
                so that nqp itself keeps working and the cases are reached

mutate.sh applies one, builds and restores the file. Never committed.
"""
import sys

MUTATIONS = {
    "set-str": (
        "    MVM_ASSIGN_REF(tc, &(root->header), ((MVMP6strBody *)data)->value, value);\n",
        "    ((MVMP6strBody *)data)->value = value;\n",
    ),
    "copy-to": (
        "    MVM_ASSIGN_REF(tc, &(dest_root->header), dest_body->value, src_body->value);\n",
        "    dest_body->value = src_body->value;\n",
    ),
    "deserialize": (
        "    MVM_ASSIGN_REF(tc, &(root->header), ((MVMP6strBody *)data)->value,\n"
        "        MVM_serialization_read_str(tc, reader));\n",
        "    ((MVMP6strBody *)data)->value = MVM_serialization_read_str(tc, reader);\n",
    ),
    "gc-mark": (
        "    MVM_gc_worklist_add(tc, worklist, &((MVMP6strBody *)data)->value);\n",
        "    (void)worklist; (void)data;\n",
    ),
    "gc-mark-collected": (
        "    MVM_gc_worklist_add(tc, worklist, &((MVMP6strBody *)data)->value);\n",
        "    if (st->debug_name && strcmp(st->debug_name, \"collected\") == 0)\n"
        "        return;\n"
        "    MVM_gc_worklist_add(tc, worklist, &((MVMP6strBody *)data)->value);\n",
    ),
}


def main():
    if len(sys.argv) != 3 or sys.argv[1] not in MUTATIONS:
        sys.stderr.write("usage: apply-mutation.py %s FILE\n" % "|".join(MUTATIONS))
        return 64
    old_text, new_text = MUTATIONS[sys.argv[1]]
    with open(sys.argv[2], encoding="utf-8") as source:
        text = source.read()
    if text.count(old_text) != 1:
        sys.stderr.write("apply-mutation.py: the text of %s occurs %d times in %s, not once\n"
                         % (sys.argv[1], text.count(old_text), sys.argv[2]))
        return 1
    with open(sys.argv[2], "w", encoding="utf-8") as source:
        source.write(text.replace(old_text, new_text))
    return 0


if __name__ == "__main__":
    sys.exit(main())
