#!/bin/bash
grep -RlF "password =" "$1" 2>/dev/null
