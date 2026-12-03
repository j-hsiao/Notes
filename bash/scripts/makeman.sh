#!/bin/bash


makeman() # source mandir
{
	local files=() out=. dryrun=
	while (("${#}"))
	do
		case "${1}" in
			-h|--help)
				msg='usage: makeman [-d] [-o out] manfiles...

				Arrange files in a man-compatible directory structure.
				-d|--dryrun: only print what would happen, do not move/copy
				-o|--out: specify the output directory.  This would be the argument to man -M
				          to specify the man path.
				manfiles: The files to arrange into a man repo
				'
				echo "${msg//$'\t'}"
				return
				;;
			-o|--out) shift; out="${1}";;
			-d|--dryrun) dryrun=echo;;
			*)
				if [[ -d "${1}" ]]
				then
					files+=("${1}"/*)
				else
					files+=("${1}")
				fi
				;;
		esac
		shift
	done
	for item in "${files[@]}"
	do
		local ext="${item##*.}"
		local section="${ext::1}"
		if [[ "${section}" = [0-9nol]  ]]
		then
			local dname="${out}/man${section}"
			[[ -d "${dname}" ]] || ${dryrun} mkdir -p "${dname}"
			${dryrun} ln "${item}" "${dname}" || ${dryrun} cp "${item}" "${dname}"
		elif [[ -n "${dryrun}" ]]
		then
			echo "Skipping ${item} with invalid section ${section}."
		fi
	done
}
[[ "${0}" = "${BASH_SOURCE[0]}" ]] && makeman "${@}"
