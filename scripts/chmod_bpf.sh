#!/bin/bash
# Grants the "access_bpf" group read/write on the BPF devices so tcpdump
# can run without sudo. macOS resets /dev/bpf* permissions on every boot,
# so this is reapplied at startup by the LaunchDaemon installed alongside it.
for dev in /dev/bpf*; do
    chgrp access_bpf "$dev"
    chmod g+rw "$dev"
done
