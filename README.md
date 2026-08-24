# fish-completions

A tiny fish CLI for managing completions that tools generate themselves. Many CLIs ship a command that prints their own fish completions (`fnm completions --shell fish`, `starship completions fish`, …) but leave it to you to wire the output into fish. `completions` keeps a registry of those generator commands and writes their output into `vendor_completions.d`, so refreshing everything after an upgrade is one command.

## Installation

With [fisher](https://github.com/jorgebucaran/fisher):

```fish
fisher install wiggiin/fish-completions
```

Or manually: copy `functions/completions.fish` into `$__fish_config_dir/functions/` and `completions/completions.fish` into `$__fish_config_dir/completions/`.

## Usage

```
completions <command> [<args>]

Commands:
  add <name> <command...>  Register and generate a completion
  update [<name>...]       Regenerate completions (all if no names given)
  remove <name>...         Delete completions and their files
  list                     Show registered completions
```

Every command accepts `-h`/`--help`, and `update`/`remove` tab-complete the registered names.

Register a tool by giving it a name and the command that prints its fish completions:

```fish
completions add fnm fnm completions --shell fish
completions add bun SHELL=fish bun completions
```

`add` records the entry and generates the completion file immediately. Re-adding an existing name replaces its entry.

After upgrading tools, regenerate everything (or just specific ones):

```fish
completions update
completions update fnm bun
```

Generators run in parallel as background jobs, so a full `update` takes about as long as the slowest tool. If a generator command fails, its existing completion file is left untouched, its error output is shown, and `update` exits non-zero.

```fish
completions list
completions remove fnm
```

## How it works

The registry lives at `$__fish_config_dir/fish_completions`, one entry per line: a name followed by the command that generates its completions. It's a plain text file, so it's easy to keep in your dotfiles (symlinks are resolved before writing, so a stowed registry is updated in place rather than replaced).

Generated files are written to `$XDG_DATA_HOME/fish/vendor_completions.d` (defaulting to `~/.local/share/fish/vendor_completions.d`), which fish already searches for completions — nothing else to configure. Each entry `<name>` produces `<name>.fish` there, and `remove` deletes both the registry entry and the generated file. Generation is atomic: output goes to a temp file that only replaces the previous completion file if the generator succeeds.
