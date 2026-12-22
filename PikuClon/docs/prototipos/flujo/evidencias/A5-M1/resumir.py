"""Summarize frame_post_draw intervals and Windows memory counters."""
import csv
import pathlib
import statistics
import math
from collections import defaultdict

HERE = pathlib.Path(__file__).resolve().parent


def percentile(values, p):
    ordered = sorted(values)
    index = (len(ordered) - 1) * p
    lo = math.floor(index)
    hi = math.ceil(index)
    return ordered[lo] + (ordered[hi] - ordered[lo]) * (index - lo)


def metrics(values):
    n = len(values)
    secs = sum(values) / 1000
    return [n, secs, n / secs, statistics.median(values), percentile(values, .95),
            percentile(values, .99), 100 * sum(v > 16.67 for v in values) / n,
            sum(v > 33.33 for v in values), 100 * sum(v > 33.33 for v in values) / n,
            max(values)]


with open(HERE / 'resumen.csv', 'w', newline='') as summary:
    writer = csv.writer(summary)
    writer.writerow(['run', 'segment', 'n', 'duration_s', 'fps', 'median_ms', 'p95_ms', 'p99_ms',
                     'pct_over_16_67', 'count_over_33_33', 'pct_over_33_33', 'max_ms'])
    for label in ('1080-1', '1080', '1440', '1080-unlimited', '1440-unlimited'):
        path = HERE / (label + '-frames.csv')
        if not path.exists():
            continue
        groups = defaultdict(list)
        with path.open() as file:
            for row in csv.DictReader(file):
                groups[row['segment']].append(int(row['interval_us']) / 1000)
        print(label)
        for name, values in list(groups.items()) + [('TOTAL', sum(groups.values(), []))]:
            result = [round(x, 3) for x in metrics(values)]
            print(name, result)
            writer.writerow([label, name] + result)
        mempath = HERE / (label + '-memory.csv')
        if mempath.exists():
            with mempath.open() as file:
                rows = list(csv.DictReader(file))
            if rows:
                print('Memory MiB: first WS/private, peak WS/private commit',
                      [round(int(rows[0][field]) / 1048576, 1) for field in ('working_set_bytes', 'private_bytes')],
                      [round(max(int(row[field]) for row in rows) / 1048576, 1) for field in ('peak_working_set_bytes', 'peak_commit_bytes')],
                      'first sec', rows[0]['seconds_from_launch'], 'last sec', rows[-1]['seconds_from_launch'])
