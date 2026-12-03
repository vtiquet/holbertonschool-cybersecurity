#!/bin/bash
awk -F: '$3 >= 1000 { print $1 }' /etc/passwd | while read -r user; do
	for group in disk docker shadow; do
		id -nG "$user" | tr ' ' '\n' | grep -qx "$group" && echo "$user:$group"
	done
done
