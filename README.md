# Flutter Performance Monitor

Monorepo for real-time Flutter performance monitoring in the terminal.

## Packages

| Package | Description |
|---------|-------------|
| [flutter_performance_monitor](packages/flutter_performance_monitor) | Developer-facing Flutter package |
| [flutter_performance_monitor_platform](packages/flutter_performance_monitor_platform) | Native platform integrations |
| [flutter_performance_monitor_cli](packages/flutter_performance_monitor_cli) | `fperf` CLI tool |

## Quick start

```bash
dart pub global activate melos
melos bootstrap

cd examples/demo_app
dart pub global activate --source path packages/flutter_performance_monitor_cli
fperf run
```

## Development

```bash
melos bootstrap
melos run analyze
melos run test
```

## License

MIT
