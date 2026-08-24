# fish-completions

A tiny fish CLI for managing completions that tools generate themselves. Many CLIs ship a command that prints their own fish completions (`fnm completions --shell fish`, `starship completions fish`, …) but leave it to you to wire the output into fish. `completions` keeps a registry of those generator commands and writes their output into `vendor_completions.d`.

## Installation

With [fisher](https://github.com/jorgebucaran/fisher):

```fish
fisher install wiggiin/fish-completions
```

Or manually: copy [functions/completions.fish](./functions/completions.fish) into `~/.config/fish/functions/` and [completions/completions.fish](./completions/completions.fish) into `~/.config/fish/completions/` (or wherever your functions and completions live).

## Usage

```
completions <command> [<args>]

Commands:
  add <name> <command...>  Register and generate a completion
  update [<name>...]       Regenerate completions (all if no names given)
  remove <name>...         Delete completions and their files
  list                     Show registered completions
```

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
