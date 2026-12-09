import sys, re
sys.path.insert(0,'.')
exec(open('cmp-rows.py').read().split('before=cases')[0])
def first_diff(b,a):
    bl=b.split('\n'); al=a.split('\n')
    for i in range(max(len(bl),len(al))):
        x=bl[i] if i<len(bl) else ''; y=al[i] if i<len(al) else ''
        if x!=y: return x[:110], y[:110]
    return '',''
before=cases(sys.argv[1]); after=cases(sys.argv[2])
for k in after:
    if k in before and before[k]!=after[k]:
        bx=re.search(r'exit: (\d+)', before[k]); ax=re.search(r'exit: (\d+)', after[k])
        x,y=first_diff(before[k],after[k])
        print(f"| {k[:70]} | {bx.group(1) if bx else '?'} -> {ax.group(1) if ax else '?'} | {x.replace('|','/')} | {y.replace('|','/')} |")
