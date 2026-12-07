#!/bin/bash
ss -4 -t -l -n | grep LISTEN | awk '{sub(/.*:/,"",$4); print $4}' | sort -n
