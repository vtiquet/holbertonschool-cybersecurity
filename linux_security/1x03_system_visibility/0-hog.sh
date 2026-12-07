#!/bin/bash
ps -eo pid,comm --sort=-%cpu | awk 'NR>1 && $2!="ps" {print $1, $2; exit}'
