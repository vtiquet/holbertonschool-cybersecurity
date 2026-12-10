#!/bin/bash
cd "$(dirname "$0")" && mkdir -p /opt/sentinel && cp sentinel.sh sentinel.conf /opt/sentinel/ && chmod 755 /opt/sentinel/sentinel.sh && chmod 644 /opt/sentinel/sentinel.conf && cp sentinel.service /etc/systemd/system/ && cp sentinel.timer /etc/systemd/system/ && systemctl daemon-reload && systemctl enable sentinel.timer && systemctl start sentinel.timer
