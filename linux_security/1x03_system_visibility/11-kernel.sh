#!/bin/bash
for f in ${1:-/var/log/kern.log /var/log/messages}; do [ -f "$f" ] && grep segfault "$f"; done; exit 0
