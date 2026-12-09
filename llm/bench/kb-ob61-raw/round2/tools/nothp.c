/* nothp: prctl(PR_SET_THP_DISABLE, 1) (inherited across fork and exec),
 * then exec argv[1..]: the program runs with transparent huge pages off. */
#include <stdio.h>
#include <sys/prctl.h>
#include <unistd.h>
int main(int argc, char **argv) {
    if (argc < 2) { fprintf(stderr, "usage: nothp PROGRAM [ARG...]\n"); return 64; }
    if (prctl(PR_SET_THP_DISABLE, 1, 0, 0, 0) != 0) { perror("prctl"); return 70; }
    execvp(argv[1], argv + 1);
    perror("execvp");
    return 71;
}
