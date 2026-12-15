#!/bin/bash
dig +short MX "$1" | sort -n
