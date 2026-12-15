#!/bin/bash
nmcli -g DHCP4.OPTION dev show 2>/dev/null | grep -oE 'dhcp_server_identifier = [0-9.]+' | awk -F' = ' '{print $2; exit}'
