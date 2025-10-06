
#!/usr/bin/env bash
set -euo pipefail
for NODE in spine leaf1 leaf2; do
  CN="clab-mcast-pim-bfd-$NODE"
  echo "===== ${NODE} ====="
  docker exec -it "$CN" vtysh -c "show ip igmp"
  echo "--- PIM interfaces ---"
  docker exec -it "$CN" vtysh -c "show ip pim interface"
  echo "--- PIM upstream ---"
  docker exec -it "$CN" vtysh -c "show ip pim upstream"
  echo "--- OSPF neigh ---"
  docker exec -it "$CN" vtysh -c "show ip ospf neighbor"
  echo "--- BFD peers ---"
  docker exec -it "$CN" vtysh -c "show bfd peers"
  echo
done
