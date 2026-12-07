#!/bin/bash
ps -eo pid,pcpu,comm --sort=-pcpu | grep -vw ps | awk 'NR==2 {print $1, $3}'
