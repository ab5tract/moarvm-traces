/* wptest.c: does a self-set hardware write watchpoint (perf_event_open,
 * PERF_TYPE_BREAKPOINT, sigtrap) work here, on another thread too, with the
 * address moved by PERF_EVENT_IOC_MODIFY_ATTRIBUTES, and for kernel writes? */
#define _GNU_SOURCE
#include <linux/perf_event.h>
#include <linux/hw_breakpoint.h>
#include <sys/syscall.h>
#include <sys/ioctl.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <stdint.h>
#include <stdlib.h>
#include <unistd.h>
#include <pthread.h>
#include <ucontext.h>
#include <fcntl.h>

static volatile uint64_t target[8], dummy;
static volatile int hits;
static void handler(int sig, siginfo_t *si, void *ucv) {
    ucontext_t *uc = ucv;
    char buf[256];
    int n = snprintf(buf, sizeof buf, "trap: tid %ld code %d addr %p data %ld ip %llx\n", (long)syscall(SYS_gettid),
        si->si_code, si->si_addr, *(long *)((char *)&si->si_addr + 8), (unsigned long long)uc->uc_mcontext.gregs[REG_RIP]);
    write(2, buf, n);
    hits++;
}
static int open_bp(pid_t tid, uintptr_t addr, int kernel, struct perf_event_attr *attr) {
    memset(attr, 0, sizeof *attr);
    attr->type = PERF_TYPE_BREAKPOINT; attr->size = sizeof *attr;
    attr->bp_type = HW_BREAKPOINT_W; attr->bp_addr = addr; attr->bp_len = HW_BREAKPOINT_LEN_8;
    attr->sample_period = 1; attr->sample_type = PERF_SAMPLE_IP | PERF_SAMPLE_TID | PERF_SAMPLE_ADDR;
    attr->exclude_kernel = !kernel; attr->exclude_hv = 1;
    attr->sigtrap = 1; attr->remove_on_exec = 1; attr->sig_data = 42;
    return syscall(SYS_perf_event_open, attr, tid, -1, -1, PERF_FLAG_FD_CLOEXEC);
}
static volatile pid_t other_tid; static volatile int go, done;
static void *thr(void *a) { other_tid = syscall(SYS_gettid); while (!go) ; target[2] = 7; done = 1; return 0; }
int main(void) {
    struct sigaction sa; memset(&sa, 0, sizeof sa); sa.sa_sigaction = handler; sa.sa_flags = SA_SIGINFO | SA_RESTART;
    sigaction(SIGTRAP, &sa, 0);
    struct perf_event_attr attr;
    int fd = open_bp(0, (uintptr_t)&target[0], 1, &attr);
    printf("open kernel=1: fd %d\n", fd); if (fd < 0) { perror("perf_event_open"); fd = open_bp(0, (uintptr_t)&target[0], 0, &attr); printf("open kernel=0: fd %d\n", fd); }
    target[0] = 1; printf("after user store: hits %d\n", hits);
    int p[2]; pipe(p); write(p[1], "abcdefgh", 8); read(p[0], (void *)&target[0], 8); printf("after kernel read() into it: hits %d\n", hits);
    attr.bp_addr = (uintptr_t)&target[1];
    printf("modify: %d\n", ioctl(fd, PERF_EVENT_IOC_MODIFY_ATTRIBUTES, &attr));
    target[0] = 2; printf("old addr store: hits %d\n", hits);
    *(volatile uint32_t *)&target[1] = 3; printf("new addr 4-byte store: hits %d\n", hits);
    pthread_t t; pthread_create(&t, 0, thr, 0); while (!other_tid) ;
    struct perf_event_attr a2; int fd2 = open_bp(other_tid, (uintptr_t)&target[2], 1, &a2);
    printf("other thread fd %d\n", fd2); if (fd2 < 0) perror("other");
    go = 1; pthread_join(t, 0); printf("after other thread store: hits %d\n", hits);
    return 0;
}
