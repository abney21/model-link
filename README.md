# model-link

Model directories move. Cache paths in notebooks and eval scripts do not.
`model-link` keeps one stable cache root (`~/.cache/model-link` by default) and
points each configured model name at its real directory with a symlink, after
checking that the source exists and that nothing important gets clobbered.

## Quick start

    git clone https://github.com/abney21/model-link
    cd model-link
    ./bin/model-link --config config/models.toml link
    ./bin/model-link status

`status` prints one line per configured model:

    alpha                linked -> /home/me/models/alpha
    beta                 linked -> /srv/models/beta
    tokenizer            missing (expected /home/me/models/tokenizer)

## Configuration

The config file is TOML with a top-level `cache_root` and one `[[models]]`
block per entry:

    cache_root = "~/.cache/model-link"

    [[models]]
    name = "alpha"
    source = "~/models/alpha"

    [[models]]
    name = "beta"
    source = "/srv/models/beta"

`source` may be absolute or start with `~/`. `name` becomes the directory name
inside the cache root, so keep it short and filesystem safe.

## Actions

| action   | effect                                                      |
|----------|-------------------------------------------------------------|
| `link`   | create or refresh symlinks, refusing to replace real files  |
| `unlink` | remove symlinks this tool created                           |
| `status` | report linked, missing, and conflicting entries             |

## Options

| flag              | meaning                                          |
|-------------------|--------------------------------------------------|
| `-c`, `--config`  | config path, default `config/models.toml`        |
| `-r`, `--root`    | cache root override                              |
| `-n`, `--dry-run` | print planned changes, touch nothing             |
| `-v`, `--verbose` | log resolved paths per entry                     |
| `--version`       | print version and exit                           |

Exit codes: `0` success, `1` check failed (missing source, unwritable cache
root, existing non-symlink at the target), `2` argument error.

## Checks before writing

- source directory must exist and be a directory
- cache root must be writable, or creatable from its nearest existing parent
- an existing non-symlink at the target path is never replaced
- a link that already points at the same real path is left alone

## Tests

    ./tests/run_tests.sh

The harness builds throwaway model trees under `mktemp -d`, runs `link`,
`status`, `unlink`, and `--dry-run` against them, and checks that a second
`link` run is a no-op.

## Notes

Symlinks are resolved with `cd`/`pwd -P`, so no GNU `realpath` is required.
A link is only refreshed when the resolved target changes; everything else is
left untouched. Nothing is downloaded; the tool reads the config and the
filesystem only.
