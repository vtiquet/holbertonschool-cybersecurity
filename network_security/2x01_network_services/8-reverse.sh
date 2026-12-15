#!/bin/bash
dig +short -x "$1" | head -n1
