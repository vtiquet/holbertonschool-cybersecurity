#!/bin/bash
dig @"$1" +short A "$2" | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' | head -n1
