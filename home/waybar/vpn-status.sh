#!/usr/bin/env bash
# openvpn-isys stays "active" while its TLS handshake fails in a retry loop, and its
# systemd StatusText is never refreshed on a soft restart — neither one tells connected
# from merely running. The live tun device plus this run's log does.
set -u

UNIT=openvpn-isys.service

ICON_CONNECTED=$'\uf05d'   # circle-check
ICON_CONNECTING=$'\uf1ce'  # circle-o-notch
ICON_ERROR=$'\uf06a'       # exclamation-circle
ICON_OFF=$'\uf05c'         # times-circle

FAULT_PATTERN='TLS Error|TLS key negotiation failed|TLS handshake failed|AUTH_FAILED|Cannot resolve host|Network is unreachable|Connection refused|No route to host|Inactivity timeout|Connection reset|process restarting'
NOISE_PATTERN='process restarting|TLS handshake failed'

escape() {
  printf '%s' "$1" \
    | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g' \
    | awk '{ printf "%s%s", sep, $0; sep = "\\n" }'
}

emit() {
  printf '{"text":"%s","class":"%s","tooltip":"%s"}\n' "$1" "$2" "$(escape "$3")"
}

active=$(systemctl show -p ActiveState --value "$UNIT" 2>/dev/null)

if [ "$active" != "active" ] && [ "$active" != "activating" ] && [ "$active" != "failed" ]; then
  emit "$ICON_OFF" off "VPN off
click to connect"
  exit 0
fi

invocation=$(systemctl show -p InvocationID --value "$UNIT" 2>/dev/null)
log=$(journalctl _SYSTEMD_INVOCATION_ID="$invocation" -n 300 --no-pager -o cat 2>/dev/null)

tun=$(ip -br -4 addr show type tun 2>/dev/null | awk 'NR == 1 { print $1 " " $3 }')
remote=$(printf '%s\n' "$log" | grep -oE 'link remote: \[AF_INET6?\][^ ]+' | tail -1 | sed 's/.*\]//')
retries=$(printf '%s\n' "$log" | grep -c 'process restarting')
pause=$(printf '%s\n' "$log" | grep -oE 'Restart pause, [0-9]+ second' | tail -1 | grep -oE '[0-9]+')

# A fault only counts when nothing has connected since — persist-tun would otherwise
# keep a dead tunnel's device around and paint a dropped connection green.
read -r faulted fault <<EOF
$(printf '%s\n' "$log" | awk -v fault_re="$FAULT_PATTERN" -v noise_re="$NOISE_PATTERN" '
  /Initialization Sequence Completed/ { ok = NR; err = 0; line = "" }
  $0 ~ fault_re { err = NR; if ($0 !~ noise_re) line = $0 }
  END { if (err > ok) printf "yes %s\n", line; else print "no" }
')
EOF

if [ "$active" = "failed" ]; then
  emit "$ICON_ERROR" error "VPN failed to start
${fault:-see journalctl -u $UNIT}
click to retry"
  exit 0
fi

if [ "$faulted" = yes ]; then
  emit "$ICON_ERROR" error "VPN not connected — the service runs but the tunnel is down
${fault:-see journalctl -u $UNIT}${remote:+
server $remote}
${retries} reconnect attempt$([ "$retries" = 1 ] || printf s)${pause:+, next in ${pause}s}
click to stop, right-click to retry"
  exit 0
fi

if [ -n "$tun" ]; then
  emit "$ICON_CONNECTED" connected "VPN connected
$tun${remote:+
server $remote}
click to disconnect"
  exit 0
fi

emit "$ICON_CONNECTING" connecting "VPN connecting${remote:+
server $remote}
click to stop"
