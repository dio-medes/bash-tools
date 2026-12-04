#!/usr/bin/env bash

# Usage: start_rtf X [Y]

# Validation (all checks run before anything is created):

# If the number of arguments isn't 1 or 2: print usage to stderr, exit 1.
# X must match ^[1-9][0-9]?$ (1–99, no leading zeros). Otherwise: error to stderr, exit 1.
# dir="${2:-.}"
# If $dir isn't an existing directory: error to stderr, exit 1.
# If any of document1.rtf … documentX.rtf already exists in $dir: warn once and ask [y/N].
# Proceed only on y or Y.
# Anything else, including Enter or empty input: abort, exit 1.

# check the number of arguments
if (( $# < 1 || $# > 2 )); then
    echo "Required usage: start_rtf INT [DIR]" 1>&2
    exit 1
fi

# assign arguments
num="$1"
dir="${2:-.}" # meaning: if unused/empty, use default . instead

 # check num is a good argument
if [[ ! "$num" =~  ^[1-9][0-9]?$ ]]; then
    echo "$num invalid" 1>&2
    exit 1
fi

 # if provided, check Y is a good directory
 if [[ ! -d "$dir" ]]; then
    echo "Directory provided is not good" 1>&2
    exit 1
fi

# filename
filename() {
    printf '%s/document%d.rtf' "$dir" "$1"
}

 # if any of the files already exist, prompt user to decide y/n
prompt=0
for (( i = 1; i <= num; i++ )); do 
if [[ -e "$(filename "$i")" ]]; then
    prompt=1
    break
fi
done

if (( prompt )); then
    read -r -p "Overwrite existing files? [y/N] " yn
    if [[ ! "$yn" =~ ^[Yy]$ ]]; then
        echo "No files created" >&2
        exit 1
    fi
fi

 # create files
for (( i = 1; i <= num; i++ )); do
    printf '%s' '{\rtf1\ansi}' > "$(filename "$i")"
done