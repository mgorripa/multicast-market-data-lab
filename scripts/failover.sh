
#!/usr/bin/env bash
set -euo pipefail
# Flap the spine<->leaf1 link for 3 seconds to observe recovery.
SPINE="clab-mcast-pim-bfd-spine"
IFACE="eth1"
DOWN_SECS="${DOWN_SECS:-3}"

echo "Flapping ${SPINE}:${IFACE} for ${DOWN_SECS}s..."
docker exec -it "$SPINE" bash -lc "ip link set ${IFACE} down; sleep ${DOWN_SECS}; ip link set ${IFACE} up"
echo "Done."
