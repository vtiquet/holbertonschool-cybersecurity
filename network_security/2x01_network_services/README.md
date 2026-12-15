# Network Services: The Directory

Diagnostic toolkit for auditing DNS resolution, DHCP lease configuration, local host overrides, DNS record types, recursive resolution traces, reverse DNS, and zone transfer security.

## Requirements
- Tested on Kali Linux / Ubuntu 22.04+
- All Bash scripts start with `#!/bin/bash`, are executable (`chmod +x`), end with a newline, and are strictly 2 lines long (`wc -l` outputs `2`).

## Tasks

| Task | File | Description | Usage |
| :--- | :--- | :--- | :--- |
| 0. The Resolver | `0-resolver.sh` | Extracts the primary DNS nameserver IP from `/etc/resolv.conf`. | `./0-resolver.sh` |
| 1. The DHCP Server | `1-dhcp.sh` | Extracts the DHCP server identifier IP from NetworkManager DHCPv4 options. | `./1-dhcp.sh` |
| 2. The Hosts Override | `2-hosts.sh` | Parses `/etc/hosts` and returns the IPv4 address mapped to `localhost`. | `./2-hosts.sh` |
| 3. The A Record | `3-address.sh` | Resolves a domain name (`$1`) to its IPv4 `A` record. | `./3-address.sh google.com` |
| 4. The CNAME | `4-cname.sh` | Returns the target domain of the `CNAME` record for `$1` if present. | `./4-cname.sh www.github.com` |
| 5. The MX Record | `5-mx.sh` | Returns mail servers and priority numbers (`MX` records) for `$1`. | `./5-mx.sh google.com` |
| 5. The MX Record | `5-mx.sh` | Returns mail servers and priority numbers (`MX` records) for `$1`. | `./5-mx.sh google.com` |
| 6. The TXT Record | `6-txt.sh` | Returns raw `TXT` record strings (SPF, verification tokens, etc.) for `$1`. | `./6-txt.sh google.com` |
| 7. Recursive Trace | `7-root.sh` | Runs `dig +trace` on `$1` and extracts the first responding root nameserver IP. | `./7-root.sh google.com` |
| 8. Reverse DNS | `8-reverse.sh` | Performs a reverse DNS (`PTR`) lookup for IP `$1`. | `./8-reverse.sh 8.8.8.8` |
| 9. The SOA | `9-soa.sh` | Returns the primary nameserver from the `SOA` record for `$1`. | `./9-soa.sh google.com` |
| 10. Direct Query | `10-direct.sh` | Queries DNS server `$1` directly for the IPv4 `A` record of `$2`. | `./10-direct.sh 8.8.8.8 google.com` |
| 11. Zone Transfer Check | `11-axfr.sh` | Attempts an `AXFR` zone transfer for domain `$1` against DNS server `$2`. | `./11-axfr.sh acme.corp 10.10.10.5` |
