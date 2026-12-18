# fluent-bit.feature

The log and metric shipper for `mel`. Transplanted from
`ndm/cloud.all/fluent-bit.feature` on 2026-09-22, twenty files, as `mel`'s own.

Before this, `mel` had a log store — `setup.feature-mlog` — with its ingest gate,
its authentication and its retention all in place, and nothing anywhere in the
namespace that wrote to it. This is the producer side.

## What the feature is

One install fragment and four synced directories. The fragment writes
`/usr/local/etc/fluent-bit.env`, lays out `/usr/local/etc/fluent-bit/`, installs
the packages and starts the service — `pkg` plus an own `rc.d` script on FreeBSD,
the upstream apt repository plus a systemd drop-in on Ubuntu.

The four `image-prepare:sync-source-files` lines in `project.inf` are the wiring,
and the fourth is the one that matters to every other project in the tree:

- `.:data/fluent-bit-root` — this project's own `fluent-bit.yaml`, `parsers.conf`,
  `plugins.conf` and `conf.d/` tree.
- `**:data/fluent-bit-collectors` → `collectors/` — any project's scripts that
  write Prometheus textfile into `/var/tmp/fluentbit_metrics`, run once a minute.
- `**:data/fluent-bit-parsers` → `conf.d/parsers/` — any project's own parsers.
- `**:data/fluent-bit:` → `conf.d/inputs/` — **any project's own inputs.** A
  project that wants its logs shipped adds a `data/fluent-bit/` directory and
  nothing else; it declares no sync line of its own.

## The inputs that came with it

Nine `ndm` projects carry a `data/fluent-bit` directory. Three of them have a
counterpart here and their inputs came across with the feature:

- `setup.machine-freebsd` — `auth`, `daemon`, `maillog`, `syslog`,
  `fluent-bit-log`, `node_exporter`.
- `setup.machine-ubuntu` — `systemd`, `node_exporter`.
- `setup.feature-mlog` — `vlogs-logs`, `vlogs-metrics`, from `ndm`'s own
  `setup.common-vlogs`.

The other six — ClickHouse server, ClickHouse keeper, `nacs`, `tics`, `vmetrics`,
the Ubuntu docker host — were deliberately not taken. `mel` runs none of those
services, so an input for one has nothing to read. That is the import floor
reading correctly: same as `ndm` **where `ndm` applies**.

## The credential is a variable, and there is no value anywhere

`conf.d/outputs/vlogs.yaml` authenticates as `http_user: ${VLOGS_USERNAME}` with
`http_passwd: ${VLOGS_PASSWORD}`; `conf.d/outputs/vmetrics.yaml` does the same
with the `VMETRICS_` pair. The install fragment writes all six of those names,
plus `VLOGS_HOST` and `VMETRICS_HOST`, into `/usr/local/etc/fluent-bit.env` at
mode 440.

**None of the six is declared anywhere, here or in `ndm`.** They are supplied per
host and never committed. That is the convention working as designed, not a gap
to close — nothing in this tree needed a value to be carried across, so nothing
was, and nothing was invented.

The shipper's username is `fluent-bit`, which is what `setup.feature-mlog`'s
`MLOG_AUTH_INSERT` gate now matches. The username is a name; the secret that goes
with it is not in this repository and does not belong in it.

## `VLOGS_*` here names `ndm`'s variable, not `mel`'s project

`setup.common-vlogs` was renamed to `setup.feature-mlog` in this tree, and its
eighteen `VLOGS_*` parameters became `MLOG_*`. This feature's `VLOGS_HOST`,
`VLOGS_USERNAME` and `VLOGS_PASSWORD` did **not** follow, and neither did the
`conf.d/outputs/vlogs.yaml` filename.

The rename ruling was about that project. This is a different project, it keeps
its own name, and the import floor for it is `ndm`'s body unchanged. `mel` already
carries the same shape deliberately: `VLOGS_DOMAIN` survives un-renamed inside
`setup.feature-mlog`'s own install fragment. Whether these three should also become
`MLOG_*` is a rename question for the human-owner, not something this import
decided on its own.

## What it needs that `mel` does not yet have

Two things, both found during the import and both left as they stand:

- `data/cron.d/ndm-fluent-bit-collector` invokes `/usr/local/sbin/ndm-lockfile`,
  which lives in `ndm`'s `setup.ndm-utils` — a project `mel` does not have. The
  collector cron entry cannot run until that command exists here. Nothing else in
  the feature depends on it.
- `setup.feature-mlog/data/fluent-bit/vlogs-logs.yaml` names the parsers
  `victoria-multiline` and `victoria-parser`. They are defined in
  `ndm/cloud.all/setup.feature-victoria-services/data/fluent-bit-parsers/victoria-parsers.yaml`,
  and `mel` has that project but not that directory. Until it is taken, that one
  input is the only part of the shipped set that will not load.

The `ndm` original's own `README.md` was one line reading
`# common-agent-fluentbit`, a name the project does not carry. It was replaced by
this file rather than transplanted.
