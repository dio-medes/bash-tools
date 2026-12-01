#!/usr/bin/env bash
# Word counter.
#   ./wc.sh "some text"        # argument
#   pbpaste | ./wc.sh          # pipe (macOS clipboard)
#   ./wc.sh                    # paste interactively, then Control D

if [[ $# -gt 0 ]]; then
  text="$*"
elif [[ -t 0 ]]; then
  echo "Paste text, then press Ctrl-D:" >&2
  text="$(cat)"
else
  text="$(cat)"
fi
words=$(printf '%s' "$text" | wc -w | tr -d ' ')
chars=$(printf '%s' "$text" | wc -m | tr -d ' ')
echo "Words: $words"
echo "Chars: $chars"