#!/bin/bash
ip -4 -o addr show tun0 | awk '{print $4}' | cut -d/ -f1
