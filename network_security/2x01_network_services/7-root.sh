#!/bin/bash
dig +trace "$1" | awk '/^;; Received [0-9]+ bytes from / {match($0, /from ([0-9.]+)#/, m); if (m[1] != "") {print m[1]; exit}}'
