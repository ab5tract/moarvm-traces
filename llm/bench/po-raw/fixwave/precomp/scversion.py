# Prints the serialization format version of each .moarvm file given (the
# int32 at the start of the bytecode file's serialized-data segment), or
# "no SC data". Read only.
import struct,sys,collections
counts=collections.Counter()
quiet='--summary' in sys.argv
for path in sys.argv[1:]:
    if path.startswith('--'): continue
    data=open(path,'rb').read()
    start=data.find(b'MOARVM\r\n')
    if start<0: counts['not bytecode']+=1; continue
    offset,size=struct.unpack_from('<II', data, start+52)
    if size==0: version='no SC data'
    else: version=struct.unpack_from('<i', data, start+offset)[0]
    counts[version]+=1
    if not quiet: print(version, path)
print(dict(counts))
