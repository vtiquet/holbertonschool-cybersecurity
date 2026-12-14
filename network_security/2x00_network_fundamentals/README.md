# Network Fundamentals: Architecture & Routing

CLI scripts and notes for IPv4 binary conversion, subnetting, VLSM, and Linux routing inspection.

## Scripts
* `1-dec2bin.sh` — Converts a decimal integer (`0-255`) to an 8-bit binary string.
* `2-bin2dec.sh` — Converts an 8-bit binary string to a decimal integer using `bc` (`ibase=2`).
* `3-ip2bin.sh` — Converts an IPv4 address (`x.x.x.x`) to 32-bit dotted binary.
* `4-cidr2mask.sh` — Converts a CIDR prefix length to a dotted decimal subnet mask.
* `5-network_id.sh` — Computes the Network ID from an IPv4 address and dotted decimal subnet mask via bitwise AND.
* `6-broadcast.sh` — Computes the broadcast address from an IPv4 address and dotted decimal subnet mask via `Network_ID OR (NOT Subnet_Mask)`.
* `7-host_range.sh` — Outputs the first and last usable host IP addresses for a given IPv4 address and CIDR prefix.
* `10-tunnel_ip.sh` — Extracts the IPv4 address of the tunnel interface from `ip addr`.
* `11-decision.sh` — Queries the Linux routing decision for a destination IP address using `ip route get`.
* `12-gateway.sh` — Outputs the IP address of the default gateway.
* `13-hop_count.sh` — Counts the number of hops to a target host or IP using `tracepath`.
