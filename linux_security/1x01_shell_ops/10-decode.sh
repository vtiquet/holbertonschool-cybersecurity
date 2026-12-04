#!/bin/bash
grep -F "$2" "$1" | grep -m1 'cmd=' | sed -E 's/.*cmd=([^ &"]*).*/\1/; s/%3[Dd]/=/g; s/%2[Bb]/+/g; s/%2[Ff]/\//g' | base64 -d > "$3"
