# Completion of emperor for fish
function __emperor_available
	test -r /var/lib/emperor/index; and sed 1d /var/lib/emperor/index | cut -f 1
end
function __emperor_installed
	ls /var/lib/emperor/installed 2>/dev/null
end
set -l commands update upgrade install remove autoremove list search info files owns check history channel clean
complete -c emperor -f
complete -c emperor -s y -l yes -d 'Do not ask'
complete -c emperor -l root -x -a '(__fish_complete_directories)' -d 'Work on the system in a directory'
complete -c emperor -l overwrite -d 'Replace files that belong to no package'
complete -c emperor -l unsigned -d 'Allow installing local package files'
complete -c emperor -l help -d 'Show all commands'
complete -c emperor -l version -d 'Show the version'
complete -c emperor -n "not __fish_seen_subcommand_from $commands" -a update -d 'Fetch the current package index'
complete -c emperor -n "not __fish_seen_subcommand_from $commands" -a upgrade -d 'Bring all packages to the state of the channel'
complete -c emperor -n "not __fish_seen_subcommand_from $commands" -a install -d 'Install packages'
complete -c emperor -n "not __fish_seen_subcommand_from $commands" -a remove -d 'Remove packages'
complete -c emperor -n "not __fish_seen_subcommand_from $commands" -a autoremove -d 'Remove unneeded dependencies'
complete -c emperor -n "not __fish_seen_subcommand_from $commands" -a list -d 'List installed packages'
complete -c emperor -n "not __fish_seen_subcommand_from $commands" -a search -d 'Search names and descriptions'
complete -c emperor -n "not __fish_seen_subcommand_from $commands" -a info -d 'Show details of a package'
complete -c emperor -n "not __fish_seen_subcommand_from $commands" -a files -d 'List the files of a package'
complete -c emperor -n "not __fish_seen_subcommand_from $commands" -a owns -d 'Show which package a file belongs to'
complete -c emperor -n "not __fish_seen_subcommand_from $commands" -a check -d 'Compare installed files with their checksums'
complete -c emperor -n "not __fish_seen_subcommand_from $commands" -a history -d 'Show what was changed, and when'
complete -c emperor -n "not __fish_seen_subcommand_from $commands" -a channel -d 'Show or change the channel'
complete -c emperor -n "not __fish_seen_subcommand_from $commands" -a clean -d 'Delete downloaded packages'
complete -c emperor -n '__fish_seen_subcommand_from install info' -a '(__emperor_available)'
complete -c emperor -n '__fish_seen_subcommand_from remove info files check history' -a '(__emperor_installed)'
complete -c emperor -n '__fish_seen_subcommand_from owns' -F