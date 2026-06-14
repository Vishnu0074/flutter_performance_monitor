# flutter_performance_monitor_cli

Terminal CLI for Flutter performance monitoring.

## Installation

```bash
dart pub global activate flutter_performance_monitor_cli
```

## Commands

### Run with live dashboard

```bash
fperf run
fperf run -d chrome
fperf run --port 9876
```

### Generate reports

```bash
fperf report
fperf report --output reports/
```

## Report outputs

- `summary.md` / `summary.json`
- `frame_analysis.json`
- `rebuild_analysis.json`
- `network_analysis.json`
- `memory_analysis.json`
- `recommendations.md`

## License

MIT
