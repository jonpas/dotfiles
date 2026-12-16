#!/bin/bash

echo "system_powerdown" | socat - unix-connect:/run/user/1000/qemu-monitor.sock
timeout 20 bash -c 'while pgrep "qemu-system-x86" > /dev/null; do sleep 1; done'

shutdown now
