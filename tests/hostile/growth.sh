#!/bin/sh
# growth.sh PROGRAM: four times the text must take about four times the processor time, for every match, replacement and piece of hostile patterns.
# A search that grows with the square takes sixteen times. The line is at eight, so that a busy machine does not matter.
exe=${1:?program missing}
hundredths() {   # of processor time in this program and its children
  { LC_ALL=C; export LC_ALL; time -p "$exe" "$1" "$2" >&3; } 2>&1 | awk '/^(user|sys)/ { t += $2 } END { printf "%d", 100 * t + 0.5 }'
}
bad=0
for case in fall-back:50000 groups:50000 nested:50000 optional:5000 words:20000; do
  name=${case%:*} n=${case#*:}
  exec 3>&1; one=$(hundredths "$name" "$n"); four=$(hundredths "$name" $((4 * n)))
  [ "$one" -gt 0 ] && [ "$four" -gt 0 ] || { echo "$name: no time was measured" >&2; bad=1; continue; }
  echo "$name: $one and $four hundredths of a second"
  [ "$four" -le $((8 * one + 10)) ] || { echo "$name: the time grows faster than the text" >&2; bad=1; }
done
exit $bad
