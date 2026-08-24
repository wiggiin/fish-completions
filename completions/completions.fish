set -l subcommands add update remove list

complete -c completions -f
complete -c completions -s h -l help -d "Show help"
complete -c completions -n "not __fish_seen_subcommand_from $subcommands" -a add -d "Register and generate a completion"
complete -c completions -n "not __fish_seen_subcommand_from $subcommands" -a update -d "Regenerate completion files"
complete -c completions -n "not __fish_seen_subcommand_from $subcommands" -a remove -d "Delete a completion and its file"
complete -c completions -n "not __fish_seen_subcommand_from $subcommands" -a list -d "Show registered completions"
function __completions_registered --description "Registered names not already on the commandline, with their commands as descriptions"
    set -l registry $__fish_config_dir/fish_completions
    test -r $registry; or return
    set -l given (commandline -opc)
    while read -l name cmd
        test -n "$name"; or continue
        contains -- $name $given; and continue
        printf '%s\t%s\n' $name $cmd
    end <$registry
end

complete -c completions -n "__fish_seen_subcommand_from update remove" -a "(__completions_registered)"
