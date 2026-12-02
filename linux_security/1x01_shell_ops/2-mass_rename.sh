#!/bin/bash
cd "${1:-.}" && find . -maxdepth 1 -type f -name '*.log' -print0 | xargs -0 -I {} mv {} {}.old
