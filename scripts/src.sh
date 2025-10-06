
#!/usr/bin/env bash
set -euo pipefail
NAME="clab-mcast-pim-bfd-src"
GROUP="${GROUP:-239.1.1.1}"
PORT="${PORT:-5000}"
RATE="${RATE:-10M}"
DURATION="${DURATION:-60}"
TTL="${TTL:-8}"
SRC_IP="10.0.1.100/24"
GW_IP="10.0.1.1"

docker exec -it "${NAME}" bash -lc "
  ip link set eth1 up
  ip addr add ${SRC_IP} dev eth1 || true
  ip route add default via ${GW_IP} || true
  echo 'Sending UDP multicast to ${GROUP}:${PORT} at ${RATE} for ${DURATION}s...'
  iperf -c ${GROUP} -u -T ${TTL} -t ${DURATION} -b ${RATE} -p ${PORT}
"
