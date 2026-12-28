#!/bin/bash

gitalias() {
	# interact with next child commit
	local next='next=$(git rev-list --ancestry-path --topo-order --all ^@); next="${next##*$'\''\n'\''}"'
	local diffnext="${next}"'; if [[ -n "${next}" ]]; then git diff @ "${next}"; fi'
	local mergenext="${next}"'; if [[ -n "${next}" ]]; then git merge "${next}"; fi'
	local lognext="${next}"'; if [[ -n "${next}" ]]; then git log -1 "${next}"; fi'

	git config "${@:---local}" alias.ndiff '!'"bash -c '${diffnext//\'/\'\\\'\'}'"
	git config "${@:---local}" alias.nmerge '!'"bash -c '${mergenext//\'/\'\\\'\'}'"
	git config "${@:---local}" alias.nlog '!'"bash -c '${lognext//\'/\'\\\'\'}'"

	# visual log of all commits
	git config "${@:---local}" alias.vlog 'log --all --oneline --decorate --graph'
	git config "${@:---local}" alias.slog 'log --all --oneline --decorate --graph --show-signature'

	local fdiff='newest="$(git rev-list --all -1)"; '
	fdiff+='readarray -t fnames < <(git diff --name-only @ "${newest}"); '
	fdiff+='for fpath in "${fnames[@]}"; do GIT_PAGER=less LESS=" -RS" git diff @ "${newest}" -- "${fpath}"; done '
	git config "${@:---local}" alias.fdiff '!'"bash -c '${fdiff//\'/\'\\\'\'}'"
}
