Configuring a CMake project floods the desktop with critical crash toasts.
CMake's try_run probes are named like `cmTC_ec671`, and the next configure
picks a new name, so muting one toast does not stop the rest. Project
directories with spaces still toast, and so do Debug probe binaries.

A crash of a real program still needs a toast, including a binary someone
installed as `/usr/local/bin/cmTC_ec671`. A crash of a file that merely
sits under a `CMakeFiles` directory is not a probe and should still notify.

The crash watcher used on this machine is copied to
`/app/bin/omarchy-crash-watch`. It reads journal JSON lines from the path
given as its first argument and prints one executable path per line for
each crash that would raise a toast. Replay
`/app/events/cmake-configure.jsonl` to see the extra lines.

Fix `/app/bin/omarchy-crash-watch` so CMake probe crashes stay quiet and
ordinary crashes still print. Keep reporting only this user's core dumps,
and keep ignoring watcher or agent processes.
