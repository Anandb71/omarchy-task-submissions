#!/bin/bash
set -eu
cat > /app/bin/omarchy-crash-watch <<'EOF'
#!/bin/bash

# omarchy:summary=Replay journal crash events and print executables that would toast
# omarchy:hidden=true

# Offline batch stand-in for the live omarchy-crash-watch daemon. Reads
# journalctl -o json lines from the file given as $1 (or stdin) and prints
# COREDUMP_EXE for each crash that would raise a critical notification.

set -uo pipefail

readonly COREDUMP_MESSAGE_ID=fc2e22bc6ee647b6b90729ab34a250b1

input=${1:-/dev/stdin}

while IFS= read -r entry || [[ -n $entry ]]; do
  [[ -n $entry ]] || continue

  IFS=$'\t' read -r msg_id uid comm pid exe signal < <(
    jq -r 'def field:
             if type == "string" and . != "" then
               gsub("[\t\r\n]"; "") | if . == "" then "-" else . end
             else "-"
             end;
           [(.MESSAGE_ID | field),
            (._UID | field),
            (.COREDUMP_COMM | field),
            (.COREDUMP_PID | field),
            (.COREDUMP_EXE | field),
            (.COREDUMP_SIGNAL_NAME | field)] | join("\t")' <<<"$entry" 2>/dev/null
  )

  [[ $msg_id == $COREDUMP_MESSAGE_ID ]] || continue

  [[ $uid =~ ^[0-9]+$ ]] || continue
  ((uid == UID)) || continue

  [[ $pid =~ ^[0-9]+$ ]] || continue

  # CMake handles failed try_run probes itself and continues configuring.
  [[ $exe =~ ^/(.*/)?CMakeFiles/(CMakeScratch/TryCompile-[^/]+|CMakeTmp)/([^/]+/)?cmTC_[[:xdigit:]]{5}$ ]] && continue

  [[ -n $(omarchy-default-agent) ]] || continue

  name=$comm
  [[ $exe == /* ]] && name=${exe##*/}
  name=${name##*/}
  [[ -n $name && $name != "-" && $name != "." && $name != ".." ]] || name=unknown

  [[ $name == omarchy-crash-* || $name == omarchy-agent-* ]] && continue

  printf '%s\n' "$exe"
done < "$input"
EOF
chmod +x /app/bin/omarchy-crash-watch
