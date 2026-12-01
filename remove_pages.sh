#!/usr/bin/env bash

# remove_pages PAGES FILE
# PAGES one argument, comma separated with no spaces
#       items: single page (2,3), ranges (2-5),
#       negative indices with r (r1 = last, r2 = second-last, ...)
# FILE  path to a pdf
# OUTPUT same directory as FILE with RMD_<filename>
# Example:
# ./remove_pages.sh 1,10-r1 thesis.pdf

# Behaviour
# out of range and duplicate PAGES arguments ignored
# asking to remove every page is an error

[[ $# -eq 2 ]] || { echo >&2 "needs exactly 2 arguments"; exit 1;}
pages="$1"
input="$2"
[[ -e "$input" ]] || { echo >&2 "${input} does not exist"; exit 1; }
[[ -f "$input" ]] || { echo >&2 "${input} is not regular"; exit 1; }
[[ "$input" == *.[Pp][Dd][Ff] ]] || { echo >&2 "${input} is not a pdf"; exit 1;}
input_name=$(basename "$input")
input_dir=$(dirname "$input")
output="${input_dir}/RMD_${input_name}"
page_count=$(pdftk "$input" dump_data 2>/dev/null | grep "^NumberOfPages" | grep -Eo "[0-9]+")
[[ "$page_count" =~ ^[0-9]+$ ]] || { echo >&2 "could not read page count from ${input}"; exit 1; }
to_page_number() {
    local ref=$1
    if [[ $ref =~ ^[0-9]+$ ]]; then
        echo "$ref"
    elif [[ $ref =~ ^r[0-9]+$ ]]; then
        echo "$(( page_count - ${ref#r} + 1 ))"
    else
        echo >&2 "${ref} is incorrectly specified"
        return 1
    fi
}
remove_pages=$(
    echo "$pages" | tr ',' '\n' | while read -r item; do
    if [[ "$item" == *-* ]]; then
        left="${item%-*}"
        right="${item#*-}"
        start=$(to_page_number "$left") || { exit 1; }
        end=$(to_page_number "$right")  || { exit 1; }
        [[ $end -ge $start ]] || { echo >&2 "reversed: ${item}"; exit 1; }
        seq "$start" "$end"
    else
        to_page_number "$item" || exit 1
    fi
done
) || exit 1
keep_pages=$(
    seq 1 "$page_count" | grep -vxF -f <(echo "$remove_pages") 
) || { echo >&2 "no pages to keep"; exit 1; }
keep_array=()
while read -r p; do
    keep_array+=("$p")
done <<< "$keep_pages"
pdftk "$input" cat "${keep_array[@]}" output "$output" ||
    { echo >&2 "pdftk failed"; exit 1; }