#!/bin/bash
awk '/^nameserver[[:space:]]+/ {print $2; exit}' /etc/resolv.conf
