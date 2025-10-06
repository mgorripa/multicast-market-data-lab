
#!/usr/bin/env python3
import argparse, csv, sys, re

def parse_line(line):
    # Expect lines containing "sec" and "Mbits/sec" and "ms" and "("
    if "sec" not in line or "Mbits/sec" not in line or "ms" not in line or "(" not in line:
        return None
    # Tokenize and try to extract jitter (ms) and lost/total within parentheses
    try:
        tokens = line.strip().split()
        # Find jitter: the number immediately before 'ms'
        jitter = None
        for i, t in enumerate(tokens):
            if t == "ms" and i > 0:
                jitter = float(tokens[i-1])
                break
            if t.endswith("ms"):
                jitter = float(t[:-2])
                break
        # Find lost/total and loss% inside parentheses
        m = re.search(r'\((\d+)%\)', line)
        loss_pct = float(m.group(1)) if m else None
        m2 = re.search(r'(\d+)\/\s*(\d+)', line)
        lost, total = (int(m2.group(1)), int(m2.group(2))) if m2 else (None, None)
        # Bitrate
        m3 = re.search(r'(\d+\.?\d*)\s+Mbits/sec', line)
        mbps = float(m3.group(1)) if m3 else None
        if None in (jitter, loss_pct, lost, total, mbps):
            return None
        return {'jitter': jitter, 'loss_pct': loss_pct, 'lost': lost, 'total': total, 'mbps': mbps}
    except Exception:
        return None

def parse_file(path):
    rows = []
    with open(path, 'r', errors='ignore') as f:
        for line in f:
            rec = parse_line(line)
            if rec: rows.append(rec)
    return rows

def summarize(rows):
    if not rows: return {}
    tot = sum(r['total'] for r in rows if r['total'] is not None)
    lost = sum(r['lost'] for r in rows if r['lost'] is not None)
    avg_jitter = sum(r['jitter'] for r in rows)/len(rows)
    avg_mbps = sum(r['mbps'] for r in rows)/len(rows)
    return {
        'intervals': len(rows),
        'total_datagrams': tot,
        'lost_datagrams': lost,
        'loss_percent_overall': (lost/tot*100.0) if tot else 0.0,
        'avg_jitter_ms': avg_jitter,
        'avg_rate_mbps': avg_mbps,
    }

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--inputs', nargs='+', required=True, help='iperf server log files')
    ap.add_argument('--out', required=True, help='CSV output path')
    args = ap.parse_args()
    with open(args.out, 'w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['file','intervals','total_datagrams','lost_datagrams','loss_percent_overall','avg_jitter_ms','avg_rate_mbps'])
        for p in args.inputs:
            rows = parse_file(p)
            if not rows:
                print(f"WARNING: no iperf lines parsed from {p}", file=sys.stderr)
                continue
            s = summarize(rows)
            w.writerow([p, s['intervals'], s['total_datagrams'], s['lost_datagrams'],
                        f"{s['loss_percent_overall']:.3f}", f"{s['avg_jitter_ms']:.3f}", f"{s['avg_rate_mbps']:.3f}"])
    print(f"Wrote {args.out}")

if __name__ == '__main__':
    main()
