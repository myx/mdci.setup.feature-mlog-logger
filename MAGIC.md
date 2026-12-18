# MAGIC.md — fluent-bit.feature

Team-owned notes for the magic-* team on `mel`'s log and metric shipper. The store
this ships to is `setup.feature-mlog`, and that project's own `MAGIC.md` carries
the gate, the authentication and the retention. The namespace programme is in the
`util.repository-mel` namespace-root `MAGIC.md`, which is read before anything
else in this tree is trusted.

## Imported from `ndm`, 2026-09-22, session `import-fluent-bit-into-mel`

- Source: `ndm/cloud.all/fluent-bit.feature` on the read-only ws-2017 volume,
  twenty files. Nineteen came across byte-identical. The twentieth, `README.md`,
  was one line reading `# common-agent-fluentbit` — a name this project does not
  carry — and was replaced with a real one rather than transplanted.
- Nothing was added, removed, reordered or restyled in the nineteen. There is no
  parameter substitution to enumerate for this import, because there was nothing
  to substitute: see the credential section below.
- The `ndm-` prefix on `data/os-commands/ndm-convert-to-prometheus`,
  `data/os-commands/ndm-fluent-bit-collector`, `data/cron.d/ndm-fluent-bit-collector`
  and `data/os-services-rc.d/ndm-fluent-bit` was kept, and so were `MDCI_FILES_PATH`,
  `MDCI_USER` and `/usr/local/mdci-files`. That is not an oversight and not
  inertia: `setup.machine-freebsd` shipped `ndm-bootcode`,
  `ndm-ensure-ports-quarterly`, `ndm-service-wrapper` and `ndm-update-ca-certificates`
  under those names at the time (they are `mdci-*` since `mdci-packages-myx` was cleared
  of the `ndm` name, which leaves `ndm-fluent-bit` the outlier), and both OS floors define `MDCI_FILES_PATH`. Renaming here
  would have made this project the only one in the repo spelling the floor's own
  conventions differently.

## The credential rule was met by changing nothing

This is the part a later reader is most likely to misread as unfinished.

- The two outputs authenticate as `${VLOGS_USERNAME}`/`${VLOGS_PASSWORD}` and
  `${VMETRICS_USERNAME}`/`${VMETRICS_PASSWORD}`. The install fragment writes those
  four names, plus `VLOGS_HOST` and `VMETRICS_HOST`, into a mode-440 env file on
  the host.
- **`ndm` declares none of the six, anywhere in its tree.** They are supplied per
  host. The standing convention for an `ndm` import here is to parameterise a
  credential rather than carry a value across — and the credential arrived already
  parameterised, so meeting the convention required no edit at all.
- No secret was needed to land this, none was committed, and none was invented.
  A later reader finding no value for these names has found the design.

## What is deliberately absent

- **Six of `ndm`'s nine `data/fluent-bit` input sets were not taken**: ClickHouse
  server, ClickHouse keeper, `nacs`, `tics`, `vmetrics`, and the Ubuntu docker
  host. `mel` runs none of those services, so those inputs have no destination
  here. This is the import floor read correctly — "same as `ndm` where `ndm`
  applies" — and not a deviation needing its own justification.
- **The three that were taken** went to `setup.machine-freebsd`,
  `setup.machine-ubuntu` and `setup.feature-mlog` (from `ndm`'s
  `setup.common-vlogs`), verbatim, filenames included. No project declares a sync
  line for them: the feature's own `**:data/fluent-bit` pattern collects them.

## `VLOGS_*` was not renamed to `MLOG_*` here

- `setup.common-vlogs` → `setup.feature-mlog` carried eighteen `VLOGS_*` parameters
  with it. This feature's `VLOGS_HOST`/`VLOGS_USERNAME`/`VLOGS_PASSWORD` and its
  `conf.d/outputs/vlogs.yaml` filename did not follow, and neither did the
  `vlogs-logs.yaml`/`vlogs-metrics.yaml` input filenames or the `logs.vlogs` tag
  inside them.
- The ruling that reached "everything" was a ruling about that project. This is a
  separate project keeping its own name, and its floor is `ndm`'s body unchanged.
  `mel` already holds the same shape on purpose — `VLOGS_DOMAIN` survives
  un-renamed inside `setup.feature-mlog`'s own install fragment, recorded there as
  deliberate.
- Whether the shipper side should be renamed too is an open question for the
  human-owner. It was not decided here, in either direction.

## Two prerequisites this feature does not bring with it

Both were found during the import, both were left, and both are reported rather
than fixed. Each bullet below is the record as written then; its `Since:` line
carries the current position and supersedes it.

- **`ndm-lockfile`.** `data/cron.d/ndm-fluent-bit-collector` runs the collector
  under `/usr/local/sbin/ndm-lockfile`. That command is `ndm`'s
  `setup.ndm-utils/data/os-commands/ndm-lockfile`, and `mel` has no
  `setup.ndm-utils` and no lockfile command of any name — the whole namespace has
  no occurrence of the string. The collector cron entry is the only thing that
  needs it; the shipper itself does not.
  **Since:** still open, and no longer unnoticed — a recorded backlog `GAP:`
  item, with the route it takes the human-owner's to decide.
- **`victoria-parsers.yaml`.** `setup.feature-mlog/data/fluent-bit/vlogs-logs.yaml`
  names `victoria-multiline` and `victoria-parser`, which are defined in
  `ndm/cloud.all/setup.feature-victoria-services/data/fluent-bit-parsers/victoria-parsers.yaml`.
  `mel` has `setup.feature-victoria-services` but that project arrived without its
  `data/fluent-bit-parsers` directory. Taking it is a one-file import into a
  project outside this task's scope, so it was not done here.
  **Since:** closed — the file is in, byte-identical, at
  `setup.feature-victoria-services/data/fluent-bit-parsers/victoria-parsers.yaml`.

Related and separate: `ndm`'s `setup.common-vlogs` also carries
`data/newsyslog.conf.d/vlogs.conf`, rotating the very log file `vlogs-logs.yaml`
tails. What was written here then — that `mel`'s `setup.feature-mlog` had no
`data/` directory besides the one this import created — was wrong already at that
point: `setup.feature-mlog/data/fluent-bit/` existed.
**Since:** closed — `setup.feature-mlog/data/newsyslog.conf.d/mlog.conf` is in,
byte-for-byte `ndm`'s `vlogs.conf`, carried by the floor's existing
`image-prepare:sync-source-files:**:data/newsyslog.conf.d:newsyslog.conf.d`
declaration with no sync line of its own.

## Consult trace

Imported in session `import-fluent-bit-into-mel` by `keeper-mel`. The developer
consult was satisfied by reading `magic-developer/reference/code-craft.md` and
`magic-developer/reference/shell.md` directly, rather than through a live
`magic-developer` session, on the documented nested-spawn limitation. No tester
participated. No control run, diff gate or verification pass was performed: the
dispatch ruled that working things are not re-verified here.

## What the `Requires:` row adds to a host

Measured 2026-11-24, before any `mel` host requires this feature. The row goes on `setup.instance-mlog.meloscope.nz`.

- **Three of this project's directories reach a host through the floor.** No line of this project's declares them.
- `setup.machine-freebsd/project.inf` carries the collecting rows: `:66` for `data/cron.d`, `:36` for `data/os-commands`, `:48` for `data/os-services-rc.d`.
- Each one's `**` mask reaches every project in a host's index sequence.
- So the row stages `data/cron.d` to `/usr/local/etc/cron.d`, `data/os-commands` to `/usr/local/sbin`, and `data/os-services-rc.d` to `/usr/local/etc/rc.d`.
- Nothing needs adding here. The control is `setup.feature-mlog`'s `data/newsyslog.conf.d/mlog.conf`, carried the same way with no declaration of its own.
- **The cron entry that arrives is the one the `ndm-lockfile` bullet above describes.** The row makes that open gap reachable on a real host. It does not change it.
- **Whether base cron reads `/usr/local/etc/cron.d` is unchecked by me.** The floor stages the file there. Its own `README.md` names that as the landing place, and no file in `mel` or `myx` states a cron include for it.

## The collectors drop-in fails closed when empty, and the runner skips an unmarked script

**Corrected 2026-11-25: the install no longer fails closed on an empty directory.** The guard ruled by `magic-coordinator` landed at lines 30 to 39, and the fault, the ruling and the four measured cases are in "The collectors chmod is guarded on a non-empty directory, and the runner still skips an unmarked script" below.

The runner's silent skip of an unmarked script still holds. That section states it with its own line references.

No operation renames a heading, so this stub stands in place of the earlier title and the body it carried.

## The collectors chmod is guarded on a non-empty directory, and the runner still skips an unmarked script

The install no longer stops on an empty collectors directory. The runner's silent skip is unchanged.

**The fault, before the guard.** The fragment opens with `set -e` at line 3. Line 30 ran `chmod -R 540 /usr/local/etc/fluent-bit/collectors/*`, with the glob unquoted. With nothing in that directory the glob stayed literal, so `chmod` failed on the path. The script then stopped before the OS dispatch. Measured 2026-11-25: exit 1.

**The ruling.** `magic-coordinator`'s `inquiry-20261125T1321Z-guard-the-chmod-on-an-empty-directory` ruled at 13:21 on 2026-11-25. It took the guard, and not the quoted glob. An empty collectors directory is a legitimate configuration. Quoting the glob would turn a real permission failure into a silent pass.

**The guard, at lines 30 to 39.** The assignment is at line 30, and the block ends at its `fi` at line 39. An earlier reading of this file gave 30 to 38, and that left out the `fi`. The block loops `"$collectors_dir"/*` and tests each hit with `-e`. It runs `chmod -R 540` only when one exists. Otherwise it writes `No collectors to make unreadable under <dir>` to stderr.

- The message names the directory and does not call it empty. A directory holding only dotfiles is not empty, and its glob still matches nothing.
- The file grew from 121 to 130 lines. The OS dispatch that was at line 100 now starts at line 109.

**Measured 2026-11-25 in a session sandbox, four cases.** Each case runs the fragment's own lines, taken out by their markers and not retyped. Only the directory path is substituted, and `chown` is left out because it needs root. Every block runs under `set -e`.

- Empty directory: exit 0, with the message. It was exit 1 before the guard.
- Dotfile only: exit 0, with the message. It was exit 1 before the guard. The coordinator's ruling did not name this case.
- One collector file: exit 0, and the file's mode went to 540. This is the known-positive control.
- One collector file made immutable with `chflags uchg`: exit 1, with `chmod: ... Operation not permitted`. Its mode stayed at 644. This is the genuine-failure control, so the guard does not swallow a real permission error.

`bash -n` parses the whole fragment after the change.

**Accepted 2026-11-25 13:55.** `magic-coordinator` accepted the guard as built. It named the dotfile case as the one its own ruling had not covered. It called that reading of its own words the correct one.

- It called the uninstalled-host check the verify round that never ran. That check belongs to the item carrying the install, not to the guard.
- The staging question it did not settle became `task-20261125T1155Z-harvest-may-stage-a-readme-into-collectors`, owned here.

**Whether the harvest reaches the host with a file in it, measured the same day at 13:46.** The earlier bullet left this unchecked, and this supersedes it.

- `InstallPrepareFiles.fn.sh:77-81` emits one `rsync -rtO --chmod=ug+rwX` line for a row whose filter field is empty.
- It adds `--include`/`--exclude` only where that field is set. The row at `project.inf:8` carries no filter field, so the whole directory is copied.
- The harvest holds one file: `data/fluent-bit-collectors/README.md`, 2308 bytes, counted 2026-11-25.
- The same rsync form, run by hand on a copy of that harvest, put `README.md` into the merge directory. So `collectors/` reaches the guard at line 36 with a file in it.
- The same form against an emptied copy of the harvest put 0 entries into the merge directory, exit 0.
- So the empty case is not reached from the tree as it stands, and the fault was latent rather than live.
- The guard still earns its place: nothing in the tree requires the harvest to keep a file.
- This is not a run of the prepare stage. The rsync form was read from the pipeline and reproduced by hand, and no full build was made.

**No real host was installed, and the port-22 probes behind that statement measured a shut port, not a dark fleet.** Only one fleet target answers on 22, `magic.meloscope.nz`. Every other host dials its own port: 27 on the five bhyve and L6ROUTE hosts, 29 on `acm1h1`, 13022 on `acm2h1`, and 14022 on `ae31h1`. Measured 2026-11-25 16:06 +0200.

- Port 22 was closed at all eight names that round probed, and `github.com:22` answered as the control. So the probe worked, and the port was shut. None of the eight was `magic.meloscope.nz`, which answers on 22 and is the target whose own project declares that port.
- The same pass reached the fleet on its own ports: the five port-27 hosts, `acm1h1.myx.co.nz:29` and `acm2h1.myx.co.nz:13022` each returned `SSH-2.0-OpenSSH_10.0 FreeBSD-20250801`.
- A login on each of those seven returned a kernel and an uptime, so each host is running and not merely listening. `ae31h1` answered and logged in as `melkimsufi` at `5.9.7.8:14022`, and `magic.meloscope.nz:22` answered as root.
- The three forwarded guest ports stayed closed against that control: `21022`, `22022` and `23022`. A guest stopped at its loader is the cause, recorded in `mdci-instances-mel/MAGIC.md`.
- `mlog`'s port `24022`, probed in the 14:09 round, was closed for that same reason rather than for a missing host.
- No host carries `/usr/local/etc/fluent-bit`, `/usr/local/etc/fluent-bit.env` or `ndm-fluent-bit-collector`, measured at 16:24 +0200 over all eight. So this feature is installed nowhere, which is the claim the heading makes.

**The runner's skip is unchanged.** `data/os-commands/ndm-fluent-bit-collector:12-15` calls a collector only when it is both non-empty and executable. Its loop at `:9` matches `*.sh` alone. A zero-length file is passed over with no message.

- Both files this feature ships under `data/os-commands/` are mode 644 in the tree, measured 2026-11-25.
- Whether the floor's staging to `/usr/local/sbin` sets the execute bit is unchecked here.

**The chmod replaces every collector's mode with 540, measured 2026-11-25 14:29.** A collector's mode in the tree therefore does not decide whether the runner calls it.

- Run one took the guard's own lines 31 to 39 by line number. `collectors_dir` was the only substitution.
- Its directory held a 644 `.sh` and a 644 text file. Both came out at exactly 540.
- Run two applied the same `chmod -R 540` form by hand. Its directory held a 644 `.sh`, a 755 `.sh`, a zero-length `.sh` and a 600 text file.
- It held a subdirectory too, and that subdirectory carried a file of its own.
- Every entry the glob reached came out at exactly 540: owner `r-x`, group `r--`, other none. That includes the subdirectory and the file inside it.
- A previous mode is replaced, never added to. Mode 600 and mode 755 both land on 540.
- A dotfile stays exactly as it was. `.hidden.sh` at 644 was still 644 afterwards, because the glob does not match a name beginning with a dot. The runner's own glob at `:9` skips such a name too.
- At 540 the runner's `-x` test passed for a collector that was 644 in the tree. So the execute bit arrives from the chmod itself.
- The zero-length collector still failed `-s`. The `*.sh` suffix at `:9` still decides what the loop looks at. Those two are the only conditions left standing.
- `data/fluent-bit-collectors/README.md` is not a `*.sh` name, so nothing executes today.
- The pre-guard line 30 carried the same flat mode on the same glob. The guard changed reachability and nothing else.

**The cron entry that starts the runner names root as its user.** `data/cron.d/ndm-fluent-bit-collector` carries one entry for root, every minute, wrapped in `ndm-lockfile`.

- So a non-empty `.sh` file in that directory would run as root, whatever mode its author gave it in the tree.
- What the chmod changes is that a 644 file becomes executable. Before it, the runner's `-x` test skipped such a file.
- The cron entry's own reach is the caveat the `Requires:` section above already records: whether base cron reads `/usr/local/etc/cron.d` is unchecked here.
- Not measured: whether any process other than that cron entry writes to the directory, and whether a collector can land after the chmod has run.

**The sibling `README.md` still carries the disproved reason, measured 2026-11-25 15:09 +0200.** `data/fluent-bit-collectors/README.md:21-22` reads "Give the script its execute bit in the tree. Nothing in this feature sets one, and a file without it is skipped with no message." Both halves are false against `host/install/common-fluent-bit.install.txt:36`, which sets 540 on every entry.

- Re-measured at 15:11 +0200 in a session sandbox: a 644, a 755, a zero-length and a 600 file all came out at 540, and the 644 `.sh` then passed the runner's `-x` test at `data/os-commands/ndm-fluent-bit-collector:12`.
- The rest of that README holds. Its mode sentence at `:7-8`, its `*.sh` and zero-length conditions at `:16-19`, and its cron paragraph at `:24-27` all match the source.
- The file is read-only for this member by default, so the line is a task, filed to `magic-coordinator` as `inquiry-20261125T1326Z-collectors-readme-keeps-a-disproved-reason`.
