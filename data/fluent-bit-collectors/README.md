# fluent-bit-collectors

A project's own metrics collector scripts, dropped in from `data/fluent-bit-collectors/`.

Every project in the build sequence may carry this directory.
`setup.feature-mlog-logger/project.inf` syncs `**:data/fluent-bit-collectors` to
`fluent-bit/collectors` on the host.
The install fragment creates `/usr/local/etc/fluent-bit/collectors`, owns it by `root`,
and gives its contents mode 540. A project adds a collector by adding this directory, and
declares no sync line of its own.

Each file is a script named `*.sh` that writes Prometheus textfile into
`/var/tmp/fluentbit_metrics/`, one `.prom` file per job. The shipped input
`conf.d/inputs/prometheus_textfile.yaml` scrapes that directory every 15 seconds under
the tag `metrics.local_files`. The metrics output then ships it to `${VMETRICS_HOST}`.

The runner is `data/os-commands/mdci-fluent-bit-collector`. It calls every `*.sh` file in
the directory that is both non-empty and executable, and kills one that runs past 15
seconds. That limit is not configurable, so a collector needing longer does its own
scheduling inside the script.

Give the script its execute bit in the tree. Nothing in this feature sets one, and a file
without it is skipped with no message.

`data/cron.d/mdci-fluent-bit-collector` invokes the runner once a minute, by the bare name
`mdci-fluent-bit-collector`, through `/usr/local/sbin/mdci-lockfile`. The floor stages both
`data/os-commands` and `data/cron.d` into `/usr/local/sbin` and `/usr/local/etc/cron.d`.
No line of this project's own does that, and `MAGIC.md` records the staging.

The feature carries `data/os-commands/mdci-lockfile`, so the cron entry can run
without an external lockfile provider.

## Why it is separate from its siblings

- `data/fluent-bit-parsers/` carries YAML parser definitions rather than scripts, and
  lands in `conf.d/parsers/`.
- `data/fluent-bit/` carries inputs, and every project's inputs land together in one
  folder.
- `data/fluent-bit-root/` is the feature's own root config and `conf.d/` tree, and holds
  the textfile input that reads what a collector here writes.

The feature carries the Victoria parser definitions; any project in the build
sequence may ship a parser directory of its own.
