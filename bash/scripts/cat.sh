#!/bin/bash

cat() {
	# Wrap cat to prevent catting large files.
	local args=()
	local limit=$((LINES*COLUMNS*10))
	while (($#)); do
		case "${1}" in
			-h|--help)
				msg='usage: cat [flags...] [files...]

				Wrap cat and pipe to less if outputting to terminal and:
				1. Large data (>= limit)
				2. Any input files are binary

				Flags
				-l|--limit, case insensitive size limit before triggering behavior.
				    [Count][kmg][b]
				    kmg = kilo, mega, giga
				    b: use powers of 1000 instead of 1024
				-----------------------------------------
				'
				echo "${msg//$'\t'/}"
				command cat --help
				return
				;;
			-l|--limit)
				shift
				if [[ "${1,,}" =~ ^([[:digit:]]*)([kmg])?(b)?$ ]]
				then
					[[ -n "${BASH_REMATCH[3]}" ]] && limit=1000 || limit=1024
					case "${BASH_REMATCH[2]}" in
						k) : ;;
						m) ((limit=limit**2));;
						g) ((limit=limit**3));;
						*) limit=1;;
					esac
					((limit *= "${BASH_REMATCH[1]:-1}"))
				else
					echo "Invalid limit ${1}"
					return 1
				fi
				;;
			*) args+=("${1}");;
		esac
		shift
	done
	# not outputting to terminal
	# or input from terminal (no huge data), cat as normal
	if [[ ( ! -t 1 ) || ("${#args[@]}" -eq 0 && -t 0 ) || "${limit}" -le 0 ]]
	then
		command cat "${args[@]}"
		return
	fi

	local convert revert ratio
	if hash base64 &>/dev/null; then
		convert=(base64)
		revert=(base64 -d)
		ratio=(3 4)
	elif hash xxd &>/dev/null; then
		convert=(xxd -p)
		revert=(xxd -r -p)
		ratio=(1 2)
	elif local pyexe= candidate
		for candidate in py python{,3,2}
		do
			if hash "${candidate}" &>/dev/null
			then
				pyexe="${candidate}"
				break
			fi
		done
		[[ -n "${pyexe}" ]]
	then
		convert=("${pyexe}" -m base64)
		revert=("${pyexe}" -m base64 -d)
		ratio=(3 4)
	else
		command cat "${args[@]}"
		return
	fi
	command cat "${args[@]}" | {
		local buf=$(head -c "${limit}" | "${convert[@]}")
		if (("${#buf}"*ratio[0] < limit*ratio[1]))
		then
			printf '%s' "${buf}" | "${revert[@]}"
			command cat
		else
			{
				printf '%s' "${buf}" | "${revert[@]}"
				command cat
			} | less
		fi
	}
	return
}
