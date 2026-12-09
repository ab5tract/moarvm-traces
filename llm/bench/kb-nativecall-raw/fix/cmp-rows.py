import sys, re
def cases(path):
    out={}; name=None; buf=[]
    for line in open(path, errors='replace'):
        line=line.rstrip('\n')
        if line.startswith('--- '):
            if name is not None: out[name]='\n'.join(buf)
            name=line[4:]; buf=[]
        else:
            # drop addresses, pids and timings that differ run to run
            line=re.sub(r'0x[0-9a-fA-F]+','0x?',line)
            line=re.sub(r'==\d+==','==?==',line)
            line=re.sub(r'/tmp/[^ :]*','/tmp/?',line)
            buf.append(line)
    if name is not None: out[name]='\n'.join(buf)
    return out
before=cases(sys.argv[1]); after=cases(sys.argv[2])
changed=[k for k in after if k in before and before[k]!=after[k]]
new=[k for k in after if k not in before]
gone=[k for k in before if k not in after]
print(f"cases: before {len(before)}, after {len(after)}, changed {len(changed)}, only after {len(new)}, only before {len(gone)}")
for k in changed: print("CHANGED", k)
for k in new: print("NEW", k)
for k in gone: print("GONE", k)
