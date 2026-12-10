#!/bin/sh
# collect.sh NAME...: copies <MoarVM>/.superpowers/pb/kbt/NAME (a file or a
# directory) into traces/llm/bench/kb-evidence-raw/NAME, with the MoarVM
# checkout written <MoarVM> and the home directory <home> in every text file.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
source_root=$moarvm_dir/.superpowers/pb/kbt
target_root=$moarvm_dir/traces/llm/bench/kb-evidence-raw
for name in "$@"; do
  rm -rf "${target_root:?}/$name"
  mkdir -p "$(dirname "$target_root/$name")"
  command cp -rf "$source_root/$name" "$target_root/$name" || exit 1
  find "$target_root/$name" -type f | while read -r file; do
    if grep -Iq . "$file" 2>/dev/null; then
      sed -i -e "s|$moarvm_dir|<MoarVM>|g" -e "s|$HOME|<home>|g" "$file"
    fi
  done
done
