# fluent-bit-parsers

A project's own parser definitions, dropped in from `data/fluent-bit-parsers/`.

Every project in `mel` may carry this directory. `setup.feature-fluent-bit/project.inf`
syncs `**:data/fluent-bit-parsers` to `fluent-bit/conf.d/parsers` on the host.
The shipper's `fluent-bit.yaml` loads that folder with `includes: - conf.d/parsers/*.yaml`.
A project adds its parsers by adding this directory, and declares no sync line of its own.

Each file is a YAML fragment with `parsers:` and `multiline_parsers:` sections.
A name defined here is what an input's `parser:` or `multiline.parser:` key refers to.
`setup.feature-mlog/data/fluent-bit/vlogs-logs.yaml` names `victoria-multiline` and
`victoria-parser` that way, and `setup.feature-victoria-services` defines both here.

## Why it is separate from its siblings

- `data/fluent-bit-root/conf.d/parsers/` holds the three parsers this feature ships for
  everything: `fluent-bit-log`, `logfmt-parser` and `rfc3164`. That folder is the feature's own.
- `data/fluent-bit-collectors/` is the other drop-in point, and it carries scripts rather
  than parsers: they write Prometheus textfile for the metrics input.
- `data/fluent-bit/` carries inputs. Every project's own inputs land together in one folder,
  so a parser sitting beside an input would not reach `conf.d/parsers/`.

`setup.feature-victoria-services` is the one project outside this feature that uses it.
