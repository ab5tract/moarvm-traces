# zero-size-census.py: for gdb -batch -x, on the Debug prefix kb5-d4 (at -O0
# mimalloc's mi_malloc, mi_calloc and mi_realloc are functions of their own,
# so every request reaches them; in a release build their fast paths are
# inlined into the callers and a breakpoint does not see them).
# Every request for zero bytes is printed with the frames that asked, and
# the program goes on (mimalloc answers it with a block). The breakpoints
# never stop the program: their stop() returns False, which keeps them
# sound when several threads allocate.
import gdb

census_frames = 5

def print_request(kind):
    print("ZERO " + kind)
    frame = gdb.newest_frame()
    depth = 0
    while frame is not None and depth < census_frames:
        symtab_line = frame.find_sal()
        where = ""
        if symtab_line.symtab is not None:
            where = " %s:%d" % (symtab_line.symtab.filename, symtab_line.line)
        print("  #%d %s%s" % (depth, frame.name(), where))
        frame = frame.older()
        depth += 1

class ZeroRequest(gdb.Breakpoint):
    def __init__(self, function_name, kind_of_request):
        super().__init__(function_name, internal=True)
        self.kind_of_request = kind_of_request
    def stop(self):
        try:
            kind = self.kind_of_request()
            if kind is not None:
                print_request(kind)
        except Exception as error:
            # A thread that is going away while the process ends.
            print("CENSUS-SKIPPED a request: %s" % error)
        return False

def register(name):
    return int(gdb.parse_and_eval("$" + name))

gdb.execute("set pagination off")
gdb.execute("set breakpoint pending on")
ZeroRequest("mi_malloc", lambda: "malloc(0)" if register("rdi") == 0 else None)
ZeroRequest("mi_calloc", lambda: ("calloc(%d, %d)" % (register("rdi"), register("rsi")))
            if register("rdi") == 0 or register("rsi") == 0 else None)
ZeroRequest("mi_realloc", lambda: ("realloc(%s, 0)" % ("NULL" if register("rdi") == 0 else "a block"))
            if register("rsi") == 0 else None)
gdb.execute("run")
