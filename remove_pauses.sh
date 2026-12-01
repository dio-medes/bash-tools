#!/usr/bin/env sh
# Stolen from https://gist.github.com/hannesfrank/35f4472c8294ddeb26055672d2114bd9
# Removes beamer overlay pages, keeping the last page of each frame.
# Requires: pdftk-java

if [ $# -ne 2 ]; then
  echo "usage: $0 <input pdf> <output pdf>" >&2
  exit 1
fi

IN_PDF=$1
OUT_PDF=$2

# PageLabelNewIndex = 1-based first page of each frame.
# Last page of frame k = (first page of frame k+1) - 1; final frame via `end`.
PAGES=$(
  pdftk "$IN_PDF" dump_data \
    | awk '/PageLabelNewIndex/ {print $2}' \
    | sort -n -u \
    | awk 'NR > 1 {print $1 - 1}' \
    | paste -s -d' ' -
)

pdftk "$IN_PDF" cat $PAGES end output "$OUT_PDF"