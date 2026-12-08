# mutate.py NAME EXPORT_DIR: one change of the wave taken out of the export's
# P6opaque.c, by text. "none" changes nothing (the control).
import sys
name, export_dir = sys.argv[1], sys.argv[2]
path = export_dir + '/src/6model/reprs/P6opaque.c'
text = open(path).read()
def replace(old, new):
    global text
    assert text.count(old) == 1, (name, text.count(old))
    text = text.replace(old, new)
if name == 'none':
    pass
elif name == 'name-check':
    # m1: the first pass takes a name that holds no string
    replace('            if (!name || !IS_CONCRETE(name))\n', '            if (0)\n')
elif name == 'second-initialize':
    # every initialize slot of the new type is initialized, copied or not
    replace('if ((slot >= cur_repr_data->num_attributes || offset >= held_body_size) && offset < new_body_size) {',
            'if (offset < new_body_size) {')
elif name == 'short-object':
    # no initialize for a shared slot past what the object holds
    replace('if ((slot >= cur_repr_data->num_attributes || offset >= held_body_size) && offset < new_body_size) {',
            'if (slot >= cur_repr_data->num_attributes && offset < new_body_size) {')
elif name == 'alignment':
    # deserialize_stable_size divides by an alignment of 0
    replace('''                if (ss->align == 0)
                    MVM_exception_throw_adhoc(tc, "Serialization error: Storage Spec of P6opaque must not have align set to 0.");
''', '')
elif name == 'size-check':
    # P9: the reader compares nothing
    replace('    if (st->size && cur_offset != st->size)\n', '    if (0)\n')
elif name == 'first-layout':
    # P9: an STable without a size keeps none
    replace('    if (!st->size)\n        st->size = row_object_size;\n', '')
else:
    sys.exit('unknown mutation ' + name)
open(path, 'w').write(text)
print('mutation: ' + name)
