# failure-blocks.awk: over `objdump -d --no-show-raw-insn libmoar.so`, the call sites of
# MVM_panic_allocation_failed / MVM_malloc_after_null / MVM_calloc_after_null (via the PLT), and
# how many branches go into each site's block (the argument load or the call): a block that
# two or more branches enter is shared by several allocation sites (tail merging).
# pass over disassembly: record, for each failure-call site, the address of the
# instruction before it (the argument load) and of the call itself; count branches
# (j* not jmp-to-plt) whose target is either address.
{
  if (match($0, /^ *[0-9a-f]+:/)) { addr=substr($0, RSTART, RLENGTH); gsub(/[ :]/, "", addr) } else next
  if ($0 ~ /call.*<(MVM_panic_allocation_failed|MVM_malloc_after_null|MVM_calloc_after_null)@plt>/) {
     n=split($0, f, "<"); t=f[n]; site[prevaddr]=t; site[addr]=t; sites[t]++
  }
  if ($0 ~ /\tj[a-z]+ +[0-9a-f]+ </) { split($0, g, /\tj[a-z]+ +/); split(g[2], h, " "); br[h[1]]++ }
  prevaddr=addr
}
END {
  for (a in site) if (a in br) { tgt[site[a]] += br[a]; if (br[a] > 1) { multi[site[a]]++; extra[site[a]] += br[a]-1 } if (br[a] > maxb[site[a]]) maxb[site[a]] = br[a] }
  for (t in sites) printf "%s sites=%d branches_into=%d blocks_with_2plus=%d max=%d merged_away=%d\n", t, sites[t], tgt[t], multi[t], maxb[t], extra[t]
}
