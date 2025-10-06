
# Multicast Trading Lab (Spine/Leaf + PIM-SM + BFD)

A tiny, interview-ready lab that demonstrates **UDP multicast** across a
**spine/leaf routed fabric** with **PIM-SM** and **fast-failover via BFD**.
Traffic is generated with `iperf2`; receivers log per-interval **jitter** and
**loss**; a small parser summarizes the logs into CSV.

> Keep it simple and reproducible on a laptop VM. Extend to EVPN later if needed.

**What this demonstrates**
> - UDP multicast distribution with IGMP/PIM-SM across routed spine/leaf
> - Fast failover using BFD on underlay links
> - Quantified impact (loss, jitter, rate) via iperf2 log parsing


## Topology & Addresses

- Spine loopback (RP): `10.255.255.1/32`
- Links:
  - spine:eth1 ↔ leaf1:eth1 : `10.0.0.0/30` (spine=10.0.0.1, leaf1=10.0.0.2)
  - spine:eth2 ↔ leaf2:eth1 : `10.0.0.4/30` (spine=10.0.0.5, leaf2=10.0.0.6)
- Access:
  - leaf1:eth2 ↔ src:eth1  : `10.0.1.0/24` (leaf1=10.0.1.1, src=10.0.1.100)
  - leaf2:eth2 ↔ rx[1,2]   : `10.0.2.0/24` (leaf2=10.0.2.1, rx1=10.0.2.101, rx2=10.0.2.102)

PIM-SM runs on routed links and access SVIs; **RP = spine loopback**. OSPF area 0 for unicast reachability.

## Requirements

- Linux VM (Ubuntu 22.04+), 4 vCPU/8 GB RAM recommended
- Docker Engine + `containerlab` (sudo)
- Auto-pulled images: `frrouting/frr:9.1`, `networkstatic/iperf2:latest`

Install containerlab:
```bash
bash -c "$(curl -sL https://get.containerlab.dev)"
```

## Repository Structure

```
multicast-trading-lab/
├─ README.md
├─ topologies/
│  └─ pim_bfd.clab.yml
├─ frr/
│  ├─ spine/{frr.conf, daemons}
│  ├─ leaf1/{frr.conf, daemons}
│  └─ leaf2/{frr.conf, daemons}
├─ scripts/
│  ├─ src.sh           # send multicast with iperf2
│  ├─ rx1.sh           # receive + log jitter/loss (-> logs/rx1.log)
│  ├─ rx2.sh           # receive + log jitter/loss (-> logs/rx2.log)
│  ├─ failover.sh      # flap spine:eth1 for 3s to demo recovery
│  ├─ show.sh          # IGMP/PIM/OSPF/BFD state on all routers
│  └─ analyze_iperf.py # parse rx logs -> CSV summary
└─ logs/               # receiver logs + summary.csv
```

## Quickstart

```bash
# 1) Deploy
containerlab deploy -t topologies/pim_bfd.clab.yml
sleep 5

# 2) Start receivers (two terminals)
bash scripts/rx1.sh        # logs -> logs/rx1.log
bash scripts/rx2.sh        # logs -> logs/rx2.log

# 3) Start source (third terminal)
bash scripts/src.sh        # 60s by default; change DURATION or RATE envs

# 4) Inspect protocol state
bash scripts/show.sh

# 5) Optional: induce a link failure on spine<->leaf1 for 3 seconds
bash scripts/failover.sh

# 6) Summarize jitter/loss from logs into CSV
python3 scripts/analyze_iperf.py --inputs logs/rx1.log logs/rx2.log --out logs/summary.csv

# 7) Destroy
containerlab destroy -t topologies/pim_bfd.clab.yml -c
```

## Tunables
Set env vars before running scripts:
```
GROUP=239.1.1.1 PORT=5000 RATE=10M DURATION=60
```

### Results (example)
| File       | Intervals | Loss % | Avg Jitter (ms) | Avg Rate (Mb/s) |
|------------|-----------|--------|-----------------|-----------------|
| rx1.log    | 60        | 0.00   | 0.12            | 9.98            |
| rx2.log    | 60        | 0.00   | 0.11            | 9.97            |

> Link flap test (spine:eth1 down 3s): brief loss spike, recovery within ~300 ms (BFD timers 200/200). See `logs/summary.csv`(Coming soon...).

