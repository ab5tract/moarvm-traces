#!/usr/bin/env python3
"""plant.py NAME FILE: takes one write barrier, or the mark, out of the Zig
P6str (FILE is src/zig/6model/reprs/p6/str.zig), in place. For the planted
runs of the unit tests and for the mutation check through the differential;
never committed. The caller keeps a copy of FILE and puts it back.

  set_str      setStr stores the string without the barrier
  copy_to      copyTo stores the string without the barrier
  deserialize  deserialize stores the string without the barrier
  gc_mark      gcMark does not give the slot to the collector

Each plant must match its text exactly once, or nothing is written."""
import sys

PLANTS = {
    "set_str": (
        """    _ = st;
    moar.assignRef(tc, &root.*.header, &shared.valueAt(Value, data).*, value);
}

/// `MVMP6str_get_str`""",
        """    _ = st;
    _ = tc;
    _ = root;
    shared.valueAt(Value, data).* = value;
}

/// `MVMP6str_get_str`""",
    ),
    "copy_to": (
        """    _ = st;
    moar.assignRef(tc, &destination_root.*.header, &shared.valueAt(Value, destination).*, shared.valueAt(Value, source).*);
""",
        """    _ = st;
    _ = tc;
    _ = destination_root;
    shared.valueAt(Value, destination).* = shared.valueAt(Value, source).*;
""",
    ),
    "deserialize": (
        """    const value = c.MVM_serialization_read_str(tc, reader);
    moar.assignRef(tc, &root.*.header, &shared.valueAt(Value, data).*, value);
""",
        """    const value = c.MVM_serialization_read_str(tc, reader);
    _ = root;
    shared.valueAt(Value, data).* = value;
""",
    ),
    "gc_mark": (
        """    const body: [*c]Body = @ptrCast(@alignCast(data));
    moar.worklistAdd(tc, worklist, &body.*.value);
""",
        """    _ = tc;
    _ = data;
    _ = worklist;
""",
    ),
}

def main():
    if len(sys.argv) != 3 or sys.argv[1] not in PLANTS:
        sys.exit("usage: plant.py set_str|copy_to|deserialize|gc_mark FILE")
    plant_name, file_path = sys.argv[1], sys.argv[2]
    original_text, planted_text = PLANTS[plant_name]
    with open(file_path) as source_file:
        source_text = source_file.read()
    if source_text.count(original_text) != 1:
        sys.exit(f"plant.py: the text of {plant_name} is found {source_text.count(original_text)} times in {file_path}")
    with open(file_path, "w") as source_file:
        source_file.write(source_text.replace(original_text, planted_text))

main()
