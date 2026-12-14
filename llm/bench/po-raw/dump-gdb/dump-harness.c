/* P6opaque campaign (po), Task 6: the objects of the dump's unit tests
 * (src/zig/6model/test/p6opaque_test.zig, `dump_tests`), made through the
 * C API on a C libmoar built with `perl Configure.pl --debug`, so that gdb
 * can `call MVM_dump_p6opaque(tc, obj)` on them: the C's own dump_p6opaque
 * (P6opaque.c, under DEBUG_HELPERS).
 *
 *   dump-harness <scenario>
 *
 * Each scenario makes its objects and calls dump_here(tc, obj) once per
 * dump; gdb stops there (run.sh, dump.gdb). The addresses that the dump
 * prints with %p go to stdout.
 *
 *   main       the mixed-in object of the first test, twice, then the three
 *              type objects
 *   code-type  an attribute that holds the code type object (BOOTCode)
 *   frameless  an attribute that holds a code object without a static frame
 *   unsigned   unsigned native attributes with their highest bit set
 *   wide       a type of 32,768 attributes of one byte
 */
#include "moar.h"

typedef enum {
    KIND_OBJECT, KIND_INT8, KIND_INT64, KIND_NUM64, KIND_STR, KIND_BIGINT, KIND_NATIVE_CALL,
    KIND_UINT64, KIND_INT16, KIND_INT32, KIND_UINT8, KIND_UINT16, KIND_UINT32, KIND_NUM32,
    KIND_COUNT
} Kind;

typedef struct {
    const char *name;
    Kind        kind;
} Attribute;

typedef struct {
    MVMObject       *key;
    const Attribute *attributes;
    size_t           attribute_count;
} Class;

static MVMObject *types[KIND_COUNT];

static MVMString * vm_string(MVMThreadContext *tc, const char *text) {
    return MVM_string_ascii_decode_nt(tc, tc->instance->VMString, text);
}

static MVMObject * new_type(MVMThreadContext *tc, MVMuint32 repr_id) {
    return MVM_repr_get_by_id(tc, repr_id)->type_object_for(tc, NULL);
}

/* `Types.makeInteger`: { integer => { bits => ..., unsigned => 1 } }. */
static MVMObject * make_integer(MVMThreadContext *tc, MVMint64 bits, int is_unsigned) {
    MVMObject *boot_hash    = tc->instance->boot_types.BOOTHash;
    MVMObject *boot_int     = tc->instance->boot_types.BOOTInt;
    MVMObject *integer_type = new_type(tc, MVM_REPR_ID_P6int);
    MVMObject *integer_info = MVM_repr_alloc_init(tc, boot_hash);
    MVMObject *info         = MVM_repr_alloc_init(tc, boot_hash);
    MVM_repr_bind_key_o(tc, integer_info, tc->instance->str_consts.bits, MVM_repr_box_int(tc, boot_int, bits));
    if (is_unsigned)
        MVM_repr_bind_key_o(tc, integer_info, tc->instance->str_consts.unsigned_str, MVM_repr_box_int(tc, boot_int, 1));
    MVM_repr_bind_key_o(tc, info, tc->instance->str_consts.integer, integer_info);
    MVM_repr_compose(tc, integer_type, info);
    return integer_type;
}

/* `Types.makeFloat`: { float => { bits => ... } }. */
static MVMObject * make_float(MVMThreadContext *tc, MVMint64 bits) {
    MVMObject *boot_hash  = tc->instance->boot_types.BOOTHash;
    MVMObject *float_type = new_type(tc, MVM_REPR_ID_P6num);
    MVMObject *float_info = MVM_repr_alloc_init(tc, boot_hash);
    MVMObject *info       = MVM_repr_alloc_init(tc, boot_hash);
    MVM_repr_bind_key_o(tc, float_info, tc->instance->str_consts.bits,
        MVM_repr_box_int(tc, tc->instance->boot_types.BOOTInt, bits));
    MVM_repr_bind_key_o(tc, info, tc->instance->str_consts.float_str, float_info);
    MVM_repr_compose(tc, float_type, info);
    return float_type;
}

/* `Types.make`, then the three debug names `makeDumped` sets. */
static void make_types(MVMThreadContext *tc) {
    types[KIND_OBJECT]      = NULL;
    types[KIND_INT8]        = make_integer(tc, 8, 0);
    types[KIND_INT64]       = new_type(tc, MVM_REPR_ID_P6int);
    types[KIND_NUM64]       = new_type(tc, MVM_REPR_ID_P6num);
    types[KIND_STR]         = new_type(tc, MVM_REPR_ID_P6str);
    types[KIND_BIGINT]      = new_type(tc, MVM_REPR_ID_P6bigint);
    types[KIND_NATIVE_CALL] = new_type(tc, MVM_REPR_ID_MVMNativeCall);
    types[KIND_UINT64]      = make_integer(tc, 64, 1);
    types[KIND_INT16]       = make_integer(tc, 16, 0);
    types[KIND_INT32]       = make_integer(tc, 32, 0);
    types[KIND_UINT8]       = make_integer(tc, 8, 1);
    types[KIND_UINT16]      = make_integer(tc, 16, 1);
    types[KIND_UINT32]      = make_integer(tc, 32, 1);
    types[KIND_NUM32]       = make_float(tc, 32);
    MVM_6model_set_debug_name(tc, types[KIND_NUM64], vm_string(tc, "Num64"));
    MVM_6model_set_debug_name(tc, types[KIND_NUM32], vm_string(tc, "Num32"));
    MVM_6model_set_debug_name(tc, types[KIND_NATIVE_CALL], vm_string(tc, "Handle"));
}

/* `newOpaqueType`. */
static MVMObject * new_opaque_type(MVMThreadContext *tc, const char *debug_name) {
    MVMObject *opaque_type = new_type(tc, MVM_REPR_ID_P6opaque);
    MVM_6model_set_debug_name(tc, opaque_type, vm_string(tc, debug_name));
    return opaque_type;
}

/* `composeProtocol`: { attribute => [ [key, [attributes], [parents]], ... ] },
 * most derived first, no parents. */
static MVMObject * compose_protocol(MVMThreadContext *tc, const Class *classes, size_t class_count) {
    MVMObject *boot_array = tc->instance->boot_types.BOOTArray;
    MVMObject *boot_hash  = tc->instance->boot_types.BOOTHash;
    MVMObject *class_list = MVM_repr_alloc_init(tc, boot_array);
    MVMObject *info       = MVM_repr_alloc_init(tc, boot_hash);
    size_t class_index, attribute_index;
    for (class_index = 0; class_index < class_count; class_index++) {
        const Class *class         = &classes[class_index];
        MVMObject *attribute_list  = MVM_repr_alloc_init(tc, boot_array);
        MVMObject *parent_list     = MVM_repr_alloc_init(tc, boot_array);
        MVMObject *class_info      = MVM_repr_alloc_init(tc, boot_array);
        for (attribute_index = 0; attribute_index < class->attribute_count; attribute_index++) {
            const Attribute *attribute = &class->attributes[attribute_index];
            MVMObject *attribute_info  = MVM_repr_alloc_init(tc, boot_hash);
            MVM_repr_bind_key_o(tc, attribute_info, tc->instance->str_consts.name,
                (MVMObject *)vm_string(tc, attribute->name));
            if (types[attribute->kind])
                MVM_repr_bind_key_o(tc, attribute_info, tc->instance->str_consts.type, types[attribute->kind]);
            MVM_repr_push_o(tc, attribute_list, attribute_info);
        }
        MVM_repr_push_o(tc, class_info, class->key);
        MVM_repr_push_o(tc, class_info, attribute_list);
        MVM_repr_push_o(tc, class_info, parent_list);
        MVM_repr_push_o(tc, class_list, class_info);
    }
    MVM_repr_bind_key_o(tc, info, tc->instance->str_consts.attribute, class_list);
    return info;
}

static void bind_attribute(MVMThreadContext *tc, MVMObject *object, MVMObject *key, const char *name,
                           MVMRegister value, MVMuint16 register_kind) {
    MVMSTable *st = STABLE(object);
    st->REPR->attr_funcs.bind_attribute(tc, st, object, OBJECT_BODY(object), key, vm_string(tc, name),
        MVM_NO_HINT, value, register_kind);
}

static void bind_object(MVMThreadContext *tc, MVMObject *object, MVMObject *key, const char *name, MVMObject *value) {
    MVMRegister reg;
    reg.o = value;
    bind_attribute(tc, object, key, name, reg, MVM_reg_obj);
}

static void bind_string(MVMThreadContext *tc, MVMObject *object, MVMObject *key, const char *name, const char *text) {
    MVMRegister reg;
    reg.s = vm_string(tc, text);
    bind_attribute(tc, object, key, name, reg, MVM_reg_str);
}

static void bind_int(MVMThreadContext *tc, MVMObject *object, MVMObject *key, const char *name, MVMint64 value) {
    MVMRegister reg;
    reg.i64 = value;
    bind_attribute(tc, object, key, name, reg, MVM_reg_int64);
}

static void bind_uint(MVMThreadContext *tc, MVMObject *object, MVMObject *key, const char *name, MVMuint64 value) {
    MVMRegister reg;
    reg.u64 = value;
    bind_attribute(tc, object, key, name, reg, MVM_reg_uint64);
}

static void bind_num(MVMThreadContext *tc, MVMObject *object, MVMObject *key, const char *name, MVMnum64 value) {
    MVMRegister reg;
    reg.n64 = value;
    bind_attribute(tc, object, key, name, reg, MVM_reg_num64);
}

/* `newCodeObject`. */
static MVMObject * new_code_object(MVMThreadContext *tc, const char *code_name, const char *frame_name,
                                   const char *frame_cuuid) {
    MVMStaticFrame *static_frame = (MVMStaticFrame *)MVM_repr_alloc_init(tc, tc->instance->boot_types.BOOTStaticFrame);
    MVMCode *code;
    if (frame_name)
        static_frame->body.name = vm_string(tc, frame_name);
    if (frame_cuuid)
        static_frame->body.cuuid = vm_string(tc, frame_cuuid);
    code = (MVMCode *)MVM_repr_alloc_init(tc, tc->instance->boot_types.BOOTCode);
    code->body.sf = static_frame;
    if (code_name)
        code->body.name = vm_string(tc, code_name);
    return (MVMObject *)code;
}

/* Where gdb stops and calls the dump. */
__attribute__((noinline)) void dump_here(MVMThreadContext *tc, MVMObject *obj) {
    __asm__ volatile("" : : "r"(tc), "r"(obj));
}

static const Attribute shared_attributes[] = {
    { "$!unset", KIND_OBJECT },
    { "$!nested", KIND_OBJECT },
    { "$!type", KIND_OBJECT },
    { "$!again", KIND_OBJECT },
    { "$!uncomposed", KIND_OBJECT },
    { "$!list", KIND_OBJECT },
    { "$!code", KIND_OBJECT },
    { "$!anonymous", KIND_OBJECT },
    { "$!text", KIND_STR },
    { "$!empty", KIND_STR },
    { "$!long", KIND_STR },
    { "$!count", KIND_INT64 },
    { "$!narrow", KIND_INT8 },
    { "$!short", KIND_INT16 },
    { "$!word", KIND_INT32 },
    { "$!unsigned", KIND_UINT64 },
    { "$!byte", KIND_UINT8 },
    { "$!ushort", KIND_UINT16 },
    { "$!uword", KIND_UINT32 },
    { "$!big", KIND_BIGINT },
    { "$!negative", KIND_BIGINT },
    { "$!small", KIND_BIGINT },
    { "$!ratio", KIND_NUM64 },
    { "$!single", KIND_NUM32 },
    { "$!handle", KIND_NATIVE_CALL },
};
#define SHARED_COUNT (sizeof(shared_attributes) / sizeof(shared_attributes[0]))

/* `makeDumped`, then the five dumps of the first test. */
static void scenario_main(MVMThreadContext *tc) {
    static const Attribute added_attributes[] = { { "$!added", KIND_OBJECT } };
    static const Attribute inner_attributes[] = {
        { "$!outer", KIND_OBJECT }, { "$!depth", KIND_INT64 }, { "$!self", KIND_OBJECT },
    };
    MVMObject *shared_key = new_opaque_type(tc, "Shared");
    MVMObject *empty_key  = new_opaque_type(tc, "Empty");
    MVMObject *added_key  = new_opaque_type(tc, "Added");
    MVMObject *inner_key  = new_opaque_type(tc, "InnerKey");
    MVMObject *stub_type  = new_opaque_type(tc, "Stub");
    MVMObject *base_type  = new_opaque_type(tc, "Base");
    MVMObject *mixin_type, *inner_type, *object, *inner, *list, *code, *anonymous_code;
    char long_text[301];
    Class base_classes[1]  = { { shared_key, shared_attributes, SHARED_COUNT } };
    Class mixin_classes[3] = {
        { added_key, added_attributes, 1 }, { empty_key, NULL, 0 }, { shared_key, shared_attributes, SHARED_COUNT },
    };
    Class inner_classes[1] = { { inner_key, inner_attributes, 3 } };

    MVM_repr_compose(tc, base_type, compose_protocol(tc, base_classes, 1));
    mixin_type = new_opaque_type(tc, "Mixin");
    STABLE(mixin_type)->is_mixin_type = 1;
    MVM_repr_compose(tc, mixin_type, compose_protocol(tc, mixin_classes, 3));
    inner_type = new_opaque_type(tc, "Inner");
    MVM_repr_compose(tc, inner_type, compose_protocol(tc, inner_classes, 1));

    object = MVM_repr_alloc_init(tc, base_type);
    inner  = MVM_repr_alloc_init(tc, inner_type);
    bind_object(tc, inner, inner_key, "$!outer", object);
    bind_int(tc, inner, inner_key, "$!depth", 2);
    bind_object(tc, inner, inner_key, "$!self", inner);

    list           = MVM_repr_alloc_init(tc, tc->instance->boot_types.BOOTArray);
    code           = new_code_object(tc, "routine", "frame", "12");
    anonymous_code = new_code_object(tc, NULL, NULL, NULL);
    memset(long_text, 'x', 300);
    long_text[300] = 0;

    bind_object(tc, object, shared_key, "$!nested", inner);
    bind_object(tc, object, shared_key, "$!type", base_type);
    bind_object(tc, object, shared_key, "$!again", base_type);
    bind_object(tc, object, shared_key, "$!uncomposed", stub_type);
    bind_object(tc, object, shared_key, "$!list", list);
    bind_object(tc, object, shared_key, "$!code", code);
    bind_object(tc, object, shared_key, "$!anonymous", anonymous_code);
    bind_string(tc, object, shared_key, "$!text", "text");
    bind_string(tc, object, shared_key, "$!long", long_text);
    bind_int(tc, object, shared_key, "$!count", -((MVMint64)1 << 40) - 3);
    bind_int(tc, object, shared_key, "$!narrow", -8);
    bind_int(tc, object, shared_key, "$!short", -30000);
    bind_int(tc, object, shared_key, "$!word", -((MVMint64)1 << 30));
    bind_uint(tc, object, shared_key, "$!unsigned", ((MVMuint64)1 << 40) + 7);
    bind_uint(tc, object, shared_key, "$!byte", 100);
    bind_uint(tc, object, shared_key, "$!ushort", 30000);
    bind_uint(tc, object, shared_key, "$!uword", (MVMuint64)1 << 30);
    bind_int(tc, object, shared_key, "$!big", (MVMint64)1 << 40);
    bind_int(tc, object, shared_key, "$!negative", -((MVMint64)1 << 40));
    bind_int(tc, object, shared_key, "$!small", -42);
    bind_num(tc, object, shared_key, "$!ratio", 1.5);
    bind_num(tc, object, shared_key, "$!single", 2.25);

    STABLE(base_type)->REPR->change_type(tc, object, mixin_type);
    bind_object(tc, object, added_key, "$!added", object);

    printf("replaced=%s\nlist=%p\ncode=%p\nanonymous=%p\n",
        ((MVMP6opaque *)object)->body.replaced ? "yes" : "no", (void *)list, (void *)code, (void *)anonymous_code);
    fflush(stdout);
    dump_here(tc, object);
    dump_here(tc, object);
    dump_here(tc, mixin_type);
    dump_here(tc, stub_type);
    dump_here(tc, base_type);
}

/* The second test's object, one attribute at a time: the C may not return
 * from either. */
static void scenario_code(MVMThreadContext *tc, int frameless) {
    static const Attribute code_type_attributes[] = { { "$!code_type", KIND_OBJECT } };
    static const Attribute frameless_attributes[] = { { "$!frameless", KIND_OBJECT } };
    MVMObject *holder_key  = new_opaque_type(tc, "HolderKey");
    MVMObject *holder_type = new_opaque_type(tc, "Holder");
    Class classes[1]       = { { holder_key, frameless ? frameless_attributes : code_type_attributes, 1 } };
    MVMObject *holder, *value;
    MVM_repr_compose(tc, holder_type, compose_protocol(tc, classes, 1));
    holder = MVM_repr_alloc_init(tc, holder_type);
    value  = frameless
        ? MVM_repr_alloc_init(tc, tc->instance->boot_types.BOOTCode)
        : tc->instance->boot_types.BOOTCode;
    bind_object(tc, holder, holder_key, frameless ? "$!frameless" : "$!code_type", value);
    printf("value=%p\nconcrete=%d\nsize=%u\n", (void *)value, IS_CONCRETE(value) ? 1 : 0, (unsigned)value->header.size);
    fflush(stdout);
    dump_here(tc, holder);
}

/* The third test's object. */
static void scenario_unsigned(MVMThreadContext *tc) {
    static const Attribute counters_attributes[] = {
        { "$!byte", KIND_UINT8 }, { "$!ushort", KIND_UINT16 }, { "$!uword", KIND_UINT32 },
        { "$!unsigned", KIND_UINT64 }, { "$!signed", KIND_INT8 },
    };
    MVMObject *counters_key  = new_opaque_type(tc, "CountersKey");
    MVMObject *counters_type = new_opaque_type(tc, "Counters");
    Class classes[1]         = { { counters_key, counters_attributes, 5 } };
    MVMObject *counters;
    MVM_repr_compose(tc, counters_type, compose_protocol(tc, classes, 1));
    counters = MVM_repr_alloc_init(tc, counters_type);
    bind_uint(tc, counters, counters_key, "$!byte", 200);
    bind_uint(tc, counters, counters_key, "$!ushort", 60000);
    bind_uint(tc, counters, counters_key, "$!uword", (MVMuint64)1 << 31);
    bind_uint(tc, counters, counters_key, "$!unsigned", ((MVMuint64)1 << 63) + 5);
    bind_int(tc, counters, counters_key, "$!signed", -56);
    dump_here(tc, counters);
}

/* The fourth test's object. */
static void scenario_wide(MVMThreadContext *tc) {
    enum { WIDEST = 32768 };
    static Attribute widest_attributes[WIDEST];
    MVMObject *wide_key  = new_opaque_type(tc, "WideKey");
    MVMObject *wide_type = new_opaque_type(tc, "Wide");
    Class classes[1]     = { { wide_key, widest_attributes, WIDEST } };
    MVMObject *wide;
    size_t attribute_index;
    for (attribute_index = 0; attribute_index < WIDEST; attribute_index++) {
        widest_attributes[attribute_index].name = "$!a";
        widest_attributes[attribute_index].kind = KIND_INT8;
    }
    MVM_repr_compose(tc, wide_type, compose_protocol(tc, classes, 1));
    wide = MVM_repr_alloc_init(tc, wide_type);
    printf("num_attributes=%u\n", (unsigned)((MVMP6opaqueREPRData *)STABLE(wide_type)->REPR_data)->num_attributes);
    fflush(stdout);
    dump_here(tc, wide);
}

int main(int argc, char **argv) {
    MVMInstance *instance = MVM_vm_create_instance();
    MVMThreadContext *tc  = instance->main_thread;
    const char *scenario  = argc > 1 ? argv[1] : "";
    MVM_gc_allocate_gen2_default_set(tc);
    make_types(tc);
    if (strcmp(scenario, "main") == 0)
        scenario_main(tc);
    else if (strcmp(scenario, "code-type") == 0)
        scenario_code(tc, 0);
    else if (strcmp(scenario, "frameless") == 0)
        scenario_code(tc, 1);
    else if (strcmp(scenario, "unsigned") == 0)
        scenario_unsigned(tc);
    else if (strcmp(scenario, "wide") == 0)
        scenario_wide(tc);
    else {
        fprintf(stderr, "usage: dump-harness main|code-type|frameless|unsigned|wide\n");
        return 2;
    }
    printf("done\n");
    return 0;
}
