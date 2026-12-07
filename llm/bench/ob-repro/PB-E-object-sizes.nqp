# PB-E-object-sizes (ported-bugs interlude, area E, Review Focus 5): the
# size of the objects of P6opaque classes with integer attributes of 1, 2
# and 4 bits, as P6opaque computes it at compose and as it computes it again
# when the class is read from a serialized context (deserialize_stable_size).
# No op gives an object's size, so this program writes a heap snapshot of a
# process that holds ten objects of each class:
#     nqp-m PB-E-object-sizes.nqp SNAPSHOT_FILE
# and PB-E-heap-snapshot-sizes.py SNAPSHOT_FILE reads the sizes of the
# objects of the types named pb_e_* from it and holds them to what the fix
# defines (one byte for each such attribute).
#
# The program only creates objects; it binds nothing, so it writes outside no
# object on a build without the fix and can run on any build.
#
# The classes (the object header is 24 bytes, the body starts with one
# pointer, the size is rounded up to 8):
#   pb_e_i64_i<N>        a 64-bit attribute, then one of N bits (N = 1, 2, 4):
#                        40 bytes without the fix, 48 with it;
#   pb_e_i<N>_alone      one attribute of N bits: 32, then 40;
#   pb_e_i4_i8           4 bits, then 8: 40 before and after (the byte comes
#                        out of the padding);
#   pb_e_subbyte         the class of the differential program's
#                        opaque.subbyte.*: 64 before and after;
#   pb_e_nine_i4         nine attributes of 4 bits: 32, then 48;
#   pb_e_i64_i8, pb_e_i8_i16_i32_i64, pb_e_obj_i8_obj
#                        the controls, without a narrow attribute: 48, 48 and
#                        56 before and after.
# Each class is also read back from a serialized context (its attribute types
# in a context of their own, so that the reader has them whole when it lays
# the class out), and ten objects of the class read are held as type
# <name>_read.
sub int_type(int $bits) {
    my $type := nqp::newtype(nqp::null(), 'P6int');
    nqp::composetype($type, nqp::hash('integer', nqp::hash('bits', $bits)));
    $type
}
my @kept := nqp::list();
my int $class_number := 0;
# @widths: the attributes in order, 0 for an object attribute, else the bits
# of a P6int attribute.
sub add_class(str $name, @widths) {
    my @attributes := nqp::list();
    my @types := nqp::list();
    my int $attribute_number := 0;
    for @widths -> $bits {
        if $bits {
            my $type := int_type($bits);
            nqp::push(@types, $type);
            nqp::push(@attributes, nqp::hash('name', '$!a' ~ $attribute_number, 'type', $type));
        }
        else {
            nqp::push(@attributes, nqp::hash('name', '$!a' ~ $attribute_number));
        }
        $attribute_number++;
    }
    my $class := nqp::newtype(nqp::null(), 'P6opaque');
    nqp::setdebugtypename($class, $name);
    nqp::composetype($class, nqp::hash('attribute', nqp::list(nqp::list($class, @attributes, nqp::list()))));
    # The class through a serialized context.
    my $types_context := nqp::createsc("PB_E_SIZES_TYPES_$class_number");
    my int $type_index := 0;
    for @types -> $type {
        nqp::scsetobj($types_context, $type_index, $type);
        nqp::setobjsc($type, $types_context);
        $type_index++;
    }
    my $class_context := nqp::createsc("PB_E_SIZES_CLASS_$class_number");
    nqp::scsetobj($class_context, 0, $class);
    nqp::setobjsc($class, $class_context);
    my @string_heap := nqp::list_s();
    my str $serialized := nqp::serialize($class_context, @string_heap);
    my $read_context := nqp::createsc("PB_E_SIZES_READ_$class_number");
    nqp::deserialize($serialized, $read_context, @string_heap, nqp::list(), nqp::null());
    my $read_class := nqp::scgetobj($read_context, 0);
    nqp::setdebugtypename($read_class, $name ~ '_read');
    nqp::push(@kept, $types_context);
    nqp::push(@kept, $class_context);
    nqp::push(@kept, $read_context);
    my int $object_number := 0;
    while $object_number < 10 {
        nqp::push(@kept, nqp::create($class));
        nqp::push(@kept, nqp::create($read_class));
        $object_number++;
    }
    $class_number++;
}
sub MAIN(*@ARGS) {
    my str $snapshot_path := @ARGS[1];
    for (1, 2, 4) -> $bits {
        add_class("pb_e_i64_i$bits", nqp::list(64, $bits));
        add_class('pb_e_i' ~ $bits ~ '_alone', nqp::list($bits));
    }
    add_class('pb_e_i4_i8', nqp::list(4, 8));
    add_class('pb_e_subbyte', nqp::list(0, 8, 4, 8, 2, 16, 1, 32, 8, 0));
    add_class('pb_e_nine_i4', nqp::list(4, 4, 4, 4, 4, 4, 4, 4, 4));
    add_class('pb_e_i64_i8', nqp::list(64, 8));
    add_class('pb_e_i8_i16_i32_i64', nqp::list(8, 16, 32, 64));
    add_class('pb_e_obj_i8_obj', nqp::list(0, 8, 0));
    nqp::mvmstartprofile(nqp::hash('kind', 'heap', 'path', $snapshot_path));
    nqp::force_gc();
    nqp::mvmendprofile();
    say("wrote a heap snapshot with ten objects of each of $class_number classes and of each class read back");
}
