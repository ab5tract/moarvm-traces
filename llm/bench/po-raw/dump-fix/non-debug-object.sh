#!/bin/sh
# P6opaque campaign (po), Task 6's fix wave: the four fixes of the C's dump
# are inside `#ifdef DEBUG_HELPERS`; this shows that a compile without the
# macro is the same before and after each.
#   non-debug-object.sh <copy of the source that Configure.pl has configured> <directory with v0.c .. v4.c>
# v0.c is src/6model/reprs/P6opaque.c before the fixes, v1.c to v4.c after
# OB228's, OB229's, OB230's and OB231's. Each is put in the copy and
# compiled with the copy's Makefile flags, without -DDEBUG_HELPERS and
# -g3: the preprocessed text (-E -P) and the object. Then with
# -DDEBUG_HELPERS, for the warnings.
source_copy=${1:?usage: non-debug-object.sh <source copy> <versions directory>}
versions=${2:?usage: non-debug-object.sh <source copy> <versions directory>}
cd "$source_copy" || exit 1
cflags=$(grep -m1 '^CFLAGS' Makefile | sed 's/^CFLAGS *= *//; s/-DDEBUG_HELPERS//; s/-g3//; s/\$(TRACING)/0/; s/\$(CGOTO)/1/')
includes=$(sed -n '/^CINCLUDES/,/[^\\]$/p' Makefile | sed 's/^CINCLUDES *= *//; s/\\$//' | tr '\n' ' ')
echo "gcc: $(gcc --version | head -1)"
echo "flags: $cflags"
echo
echo "without DEBUG_HELPERS:"
for version in v0 v1 v2 v3 v4; do
    command cp -f "$versions/$version.c" src/6model/reprs/P6opaque.c
    # shellcheck disable=SC2086
    gcc $cflags $includes -E -P -o "$versions/$version.i" src/6model/reprs/P6opaque.c
    # shellcheck disable=SC2086
    gcc $cflags $includes -c -o "$versions/$version.o" src/6model/reprs/P6opaque.c 2> "$versions/$version.warn"
    echo "$version: exit $?; preprocessed $(sha256sum < "$versions/$version.i" | cut -c1-16), $(wc -l < "$versions/$version.i") lines; object $(sha256sum < "$versions/$version.o" | cut -c1-16), $(wc -c < "$versions/$version.o") bytes; warnings $(grep -c 'warning' "$versions/$version.warn")"
done
echo
echo "with -DDEBUG_HELPERS:"
for version in v0 v1 v2 v3 v4; do
    command cp -f "$versions/$version.c" src/6model/reprs/P6opaque.c
    # shellcheck disable=SC2086
    gcc $cflags -DDEBUG_HELPERS $includes -c -o "$versions/$version.debug.o" src/6model/reprs/P6opaque.c 2> "$versions/$version.debug.warn"
    echo "$version: exit $?; object $(sha256sum < "$versions/$version.debug.o" | cut -c1-16); warnings $(grep -c 'warning' "$versions/$version.debug.warn")"
done
