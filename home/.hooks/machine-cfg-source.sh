#!/bin/bash
# chezmoi hook, run after apply, update, diff and status: do the same for ~/Developer/machine-cfg when
# that checkout is a chezmoi source of its own (it has a chezmoi.toml). It installs its own files, with
# its own config and state. By hand, for one file or another command: chezmoi cfg <command>.
CONFIG="$HOME/Developer/machine-cfg/chezmoi.toml"
[ -f "$CONFIG" ] || exit 0

cmd=$CHEZMOI_COMMAND
read -ra words <<<"${CHEZMOI_ARGS:-}"
flags=()
skip_value=""
for word in "${words[@]:1}"; do
	if [ -n "$skip_value" ]; then skip_value=""; continue; fi
	case $word in
	"$cmd") ;;
	--force | --no-tty | --no-pager | --verbose | --dry-run) flags+=("$word") ;;
	# another source or destination, so not a normal run
	-S* | -D* | -c* | --source* | --destination* | --config* | --persistent-state*) exit 0 ;;
	-x | --exclude | -i | --include | --color | --refresh-externals | -o | --output) skip_value=1 ;;
	--*) ;;
	-*)
		[[ $word == *n* ]] && flags+=(--dry-run)
		[[ $word == *v* ]] && flags+=(--verbose)
		;;
	# a file was named: it belongs to dotfiles, or chezmoi would have stopped with an error
	*) exit 0 ;;
	esac
done

[ "$cmd" = update ] && cmd=apply # the pull has already happened
exec "${CHEZMOI_EXECUTABLE:-chezmoi}" --config "$CONFIG" "$cmd" ${flags[@]+"${flags[@]}"}
