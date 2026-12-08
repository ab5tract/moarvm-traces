#!/bin/sh
# memory-guard.sh WORK_DIR LIMIT_BYTES LOG_FILE [STOP_FILE]: until WORK_DIR/log/stages.log gains
# a line "done" (run-suites.sh writes one when it ends; lines of earlier runs do not count) or
# STOP_FILE exists, every 5 s: each transient scope of this user
# (run-*.scope) whose first process has its working directory under WORK_DIR gets MemoryMax
# lowered to LIMIT_BYTES if it is higher, and is killed (by its unit name) when the machine's
# MemAvailable falls under 1.5 GB. The machine has no swap, and on 2026-12-08 the owner's
# desktop held about 20 GB, so the 24G of the plan was not there to be had. Every action and one
# line a minute (MemAvailable, each such scope's MemoryCurrent) go to LOG_FILE.
work_dir=$1; limit_bytes=$2; log_file=$3; stop_file=${4:-/nonexistent}
tick=0
done_lines() { grep -c ' done$' "$work_dir/log/stages.log" 2>/dev/null || true; }
done_lines_at_start=$(done_lines)
while [ "$(done_lines)" = "$done_lines_at_start" ] && [ ! -e "$stop_file" ]; do
    available_kb=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
    line="$(date '+%F %T') MemAvailable ${available_kb} kB"
    for scope_name in $(systemctl --user list-units --type=scope --no-legend --plain 2>/dev/null | awk '/^run-/ {print $1}'); do
        first_pid=$(systemctl --user show "$scope_name" -p ControlGroup --value | { read -r group_path; head -1 "/sys/fs/cgroup$group_path/cgroup.procs" 2>/dev/null; })
        [ -n "$first_pid" ] || continue
        case $(readlink "/proc/$first_pid/cwd" 2>/dev/null) in "$work_dir"*) ;; *) continue ;; esac
        current_limit=$(systemctl --user show "$scope_name" -p MemoryMax --value)
        current_use=$(systemctl --user show "$scope_name" -p MemoryCurrent --value)
        line="$line; $scope_name uses $current_use of $current_limit"
        if [ "$current_limit" = infinity ] || [ "$current_limit" -gt "$limit_bytes" ]; then
            systemctl --user set-property --runtime "$scope_name" MemoryMax="$limit_bytes" \
                && echo "$(date '+%F %T') $scope_name MemoryMax $current_limit -> $limit_bytes" >> "$log_file"
        fi
        if [ "$available_kb" -lt 1500000 ]; then
            systemctl --user kill "$scope_name"
            echo "$(date '+%F %T') MemAvailable ${available_kb} kB: killed $scope_name" >> "$log_file"
        fi
    done
    [ $((tick % 12)) = 0 ] && echo "$line" >> "$log_file"
    tick=$((tick + 1))
    timeout 5 tail -f /dev/null
done
