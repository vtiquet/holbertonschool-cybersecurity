#!/bin/bash
ss -lnt4 | awk 'NR>1' | grep LISTEN | awk '{sub(/.*:/,"",$4); print $4}' | sort -n
