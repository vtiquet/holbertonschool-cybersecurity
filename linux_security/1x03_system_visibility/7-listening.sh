#!/bin/bash
ss -lnt4 | grep LISTEN | awk '{sub(/.*:/,"",$4); print $4}' | sort -n
