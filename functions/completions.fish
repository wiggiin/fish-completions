function completions --description "Manage generated completions in vendor_completions.d"
    argparse --stop-nonopt h/help -- $argv; or return 2
    if set -ql _flag_help; or not set -q argv[1]
        _completions_help
        return 0
    end
    switch $argv[1]
        case add update remove list
            _completions_$argv[1] $argv[2..]
        case '*'
            echo "completions: unknown command '$argv[1]'" >&2
            _completions_help >&2
            return 2
    end
end

function _completions_help
    echo "\
Usage: completions <command> [<args>]

Commands:
  add <name> <command...>  Register and generate a completion
  update [<name>...]       Regenerate completions (all if no names given)
  remove <name>...         Delete completions and their files
  list                     Show registered completions

Run 'completions <command> --help' for details on a command."
end

function _completions_registry
    # resolve symlinks (the registry is stowed) so mv updates the target, not the link
    path resolve $__fish_config_dir/fish_completions
end

function _completions_target
    if test -n "$XDG_DATA_HOME"
        echo $XDG_DATA_HOME/fish/vendor_completions.d
    else
        echo $HOME/.local/share/fish/vendor_completions.d
    end
end

function _completions_list
    argparse h/help -- $argv; or return 2
    if set -ql _flag_help
        echo "\
Usage: completions list

Show each registered completion and the command that generates it."
        return 0
    end
    set -l registry (_completions_registry)
    test -f $registry; or return 0
    set -l names
    set -l cmds
    while read -l name cmd
        test -n "$name"; or continue
        set -a names $name
        set -a cmds $cmd
    end <$registry
    set -q names[1]; or return 0
    set -l padded (string pad -r $names)
    for i in (seq (count $names))
        echo "$padded[$i]  $cmds[$i]"
    end
end

function _completions_add
    argparse --stop-nonopt h/help -- $argv; or return 2
    if set -ql _flag_help
        echo "\
Usage: completions add <name> <command...>

Register <name> in the registry with the command that generates its
completions, then generate <name>.fish. Replaces any existing entry."
        return 0
    end
    if test (count $argv) -lt 2
        echo "Usage: completions add <name> <command...>" >&2
        return 2
    end
    set -l registry (_completions_registry)
    set -l name $argv[1]
    if test -f $registry
        string match -rv '^'(string escape --style=regex $name)'\s' <$registry >$registry.new
        mv $registry.new $registry
    end
    echo $name $argv[2..] >>$registry
    _completions_update $name
end

function _completions_update
    argparse h/help -- $argv; or return 2
    if set -ql _flag_help
        echo "\
Usage: completions update [<name>...]

Regenerate completion files for the given names, or for every registered
completion if no names are given."
        return 0
    end
    set -l registry (_completions_registry)
    set -l target (_completions_target)
    if not test -f $registry
        echo "completions: no registry at $registry" >&2
        return 1
    end
    for name in $argv
        if not string match -rq '^'(string escape --style=regex $name)'\s' <$registry
            echo "completions: unknown completion '$name'" >&2
            return 1
        end
    end
    mkdir -p $target
    set -l tmpdir (mktemp -d)
    set -l names
    set -l cmds
    set -l pids
    while read -l name cmd
        test -n "$name"; or continue
        if test (count $argv) -gt 0; and not contains $name $argv
            continue
        end
        set -a names $name
        set -a cmds $cmd
        # a block backgrounded with & still runs synchronously; only a command forks
        fish -c '
            set -l name $argv[1]
            set -l target $argv[2]
            set -l tmpdir $argv[3]
            if eval $argv[4] </dev/null >$target/$name.fish.new 2>$tmpdir/$name.err
                mv $target/$name.fish.new $target/$name.fish
            else
                rm -f $target/$name.fish.new
                touch $tmpdir/$name.failed
            end
        ' $name $target $tmpdir $cmd &
        set -a pids $last_pid
    end <$registry
    set -q pids[1]; and wait $pids 2>/dev/null
    set -l failed
    for i in (seq (count $names))
        if test -e $tmpdir/$names[$i].failed
            set -a failed $names[$i]
            echo "completions: '$cmds[$i]' failed" >&2
            cat $tmpdir/$names[$i].err >&2
        else
            echo "completions: updated $names[$i]"
        end
    end
    rm -rf $tmpdir
    test (count $failed) -eq 0
end

function _completions_remove
    argparse h/help -- $argv; or return 2
    if set -ql _flag_help
        echo "\
Usage: completions remove <name>...

Remove each name from the registry and delete its generated completion file."
        return 0
    end
    if test (count $argv) -lt 1
        echo "Usage: completions remove <name>..." >&2
        return 2
    end
    set -l registry (_completions_registry)
    set -l target (_completions_target)
    set -l names
    for name in $argv
        contains -- $name $names; or set -a names $name
    end
    for name in $names
        if not test -f $registry; or not string match -rq '^'(string escape --style=regex $name)'\s' <$registry
            echo "completions: unknown completion '$name'" >&2
            return 1
        end
    end
    for name in $names
        string match -rv '^'(string escape --style=regex $name)'\s' <$registry >$registry.new
        mv $registry.new $registry
        rm -f $target/$name.fish
        echo "completions: removed $name"
    end
end
