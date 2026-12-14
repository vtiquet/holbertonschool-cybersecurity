#!/bin/bash
tracepath -n "$1" 2>/dev/null | awk '/^[ ]*[0-9]+:/ {c++} END {print c+0}'
