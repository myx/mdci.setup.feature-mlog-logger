# fluent-bit-collectors

A project's own metrics collector scripts, dropped in from `data/fluent-bit-collectors/`.

Every project in `mel` may carry this directory. `setup.feature-fluent-bit/project.inf`
syncs `**:data/fluent-bit-collectors` to `fluent-bit/collectors` on the host.
The install fragment creates `/usr/local/etc/fluent-bit/collectors`, owns it by `root`,
and gives its contents mode 540. A project adds a collector by adding this directory, and
declares no sync line of its own.

Each file is a script named `*.sh` that writes Prometheus textfile into
`/var/tmp/fluentbit_metrics/`, one `.prom` file per job. The shipped input
`conf.d/inputs/prometheus_textfile.yaml` scrapes that directory every 15 seconds under
the tag `metrics.local_files`. The metrics output then ships it to `${VMETRICS_HOST}`.

The runner is `data/os-commands/ndm-fluent-bit-collector`. It calls every `*.sh` file in
the directory that is both non-empty and executable, and kills one that runs past 15
seconds. That limit is not configurable, so a collector needing longer does its own
scheduling inside the script.

Give the script its execute bit in the tree. Nothing in this feature sets one, and a file
without it is skipped with no message.

`data/cron.d/ndm-fluent-bit-collector` invokes the runner once a minute, by the bare name
`ndm-fluent-bit-collector`, through `/usr/local/sbin/ndm-lockfile`. The floor stages both
`data/os-commands` and `data/cron.d` into `/usr/local/sbin` and `/usr/local/etc/cron.d`.
No line of this project's own does that, and `MAGIC.md` records the staging.

The lockfile is the one recorded blocker. `MAGIC.md` records that `mel` carries no
command of that name, and the cron entry cannot run until one arrives. The prerequisite
is on `ndm`'s `setup.ndm-utils`.

## Why it is separate from its siblings

- `data/fluent-bit-parsers/` carries YAML parser definitions rather than scripts, and
  lands in `conf.d/parsers/`.
- `data/fluent-bit/` carries inputs, and every project's inputs land together in one
  folder.
- `data/fluent-bit-root/` is the feature's own root config and `conf.d/` tree, and holds
  the textfile input that reads what a collector here writes.

`setup.feature-victoria-services` is the one project outside this feature that ships a
parser directory of its own.
