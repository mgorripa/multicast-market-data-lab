
#!/usr/bin/env bash
set -euo pipefail
NAME="clab-mcast-pim-bfd-rx1"
GROUP="${GROUP:-239.1.1.1}"
PORT="${PORT:-5000}"
RX_IP="10.0.2.101/24"
GW_IP="10.0.2.1"
LOG="/logs/rx1.log"

docker exec -it "${NAME}" bash -lc "
  mkdir -p /logs
  ip link set eth1 up
  ip addr add ${RX_IP} dev eth1 || true
  ip route add default via ${GW_IP} || true
  echo 'Joining ${GROUP}:${PORT}; logging to ${LOG}'
  iperf -s -u -B ${GROUP} -p ${PORT} -i 1 | tee ${LOG}
"
