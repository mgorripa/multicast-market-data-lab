.PHONY: up down rx src show failover analyze clean

TOPO=topologies/pim_bfd.clab.yml

up:
	@containerlab deploy -t $(TOPO)
	@sleep 5
	@echo "Deployed."

down:
	@containerlab destroy -t $(TOPO) -c || true
	@echo "Destroyed."

rx:
	@bash scripts/rx1.sh &
	@bash scripts/rx2.sh &
	@echo "Receivers started (logs in ./logs)."

src:
	@bash scripts/src.sh

show:
	@bash scripts/show.sh

failover:
	@bash scripts/failover.sh

analyze:
	@python3 scripts/analyze_iperf.py --inputs logs/rx1.log logs/rx2.log --out logs/summary.csv
	@echo "Wrote logs/summary.csv"

clean: down
