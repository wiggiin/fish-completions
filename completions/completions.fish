set -l subcommands add update remove list

complete -c completions -f
complete -c completions -s h -l help -d "Show help"
complete -c completions -n "not __fish_seen_subcommand_from $subcommands" -a add -d "Register and generate a completion"
complete -c completions -n "not __fish_seen_subcommand_from $subcommands" -a update -d "Regenerate completion files"
complete -c completions -n "not __fish_seen_subcommand_from $subcommands" -a remove -d "Delete a completion and its file"
complete -c completions -n "not __fish_seen_subcommand_from $subcommands" -a list -d "Show registered completions"
complete -c completions -n "__fish_seen_subcommand_from update remove" -a "(test -r \$__fish_config_dir/fish_completions; and string replace -r '\s+' \t <\$__fish_config_dir/fish_completions)"
