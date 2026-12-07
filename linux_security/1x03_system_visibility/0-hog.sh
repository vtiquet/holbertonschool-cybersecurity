#!/bin/bash
ps -eo pid,pcpu,comm --sort=-pcpu | awk 'NR>1 && $3!="ps" {print $1, $3; exit}'
