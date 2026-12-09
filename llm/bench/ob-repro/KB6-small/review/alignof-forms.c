/* alignof-forms.c: the three forms of OB35's ALIGNOF side by side, for the
 * review of kb-small-proposal.md P3 (2026-12-09). Compile to assembly and
 * read the initialisers:
 *
 *   for cc in "gcc" "gcc -m32" "clang" "clang --target=i386-linux-gnu" \
 *             "zig cc" "zig cc -target x86-linux-gnu"; do
 *       $cc -std=gnu99 -Wall -Wextra -S -o - alignof-forms.c
 *   done
 *
 * Result here (GCC 16.2.1, Clang 23.1.5, zig cc 0.16.0):
 *   x86-64, every compiler: all nine values 8.
 *   i386, every compiler:   pad_i64 4, c11_i64 4, gnu_i64 8;
 *                           pad_d   4, c11_d   4, gnu_d   8;
 *                           pad_p   4, c11_p   4, gnu_p   4.
 *   Clang and zig cc (x86-64 and i386) print -Wnull-pointer-subtraction
 *   ("performing pointer subtraction with a null pointer has undefined
 *   behavior") once per PAD use under -Wextra; GCC prints nothing.
 * So _Alignof equals today's padding form on these compilers, __alignof__
 * does not on i386, and moar.h's flags (-std=gnu99 -Wextra) make Clang warn
 * at every ALIGNOF use today. */
typedef long long int64_t;
#define PAD(t) ((char *)(&((struct { char c; t _h; } *)0)->_h) - (char *)0)
int pad_i64 = PAD(int64_t), c11_i64 = _Alignof(int64_t), gnu_i64 = __alignof__(int64_t);
int pad_d = PAD(double), c11_d = _Alignof(double), gnu_d = __alignof__(double);
int pad_p = PAD(void *), c11_p = _Alignof(void *), gnu_p = __alignof__(void *);
