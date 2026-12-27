#!/bin/sh
# trap-judge.sh PROGRAM : every wrong call must stop the program inside the library, and the right one must not.
fail() { echo "$1: $2"; echo "$out"; exit 1; }

out=$("$1" right 2>&1) || fail right "it must end with 0"
case $out in *"after 202612"*) ;; *) fail right "it must print both groups" ;; esac

for name in wrong-name empty-name no-match-name wrong-number negative-number no-match-number; do
  out=$("$1" $name 2>&1) && fail $name "it must not end with 0"
  case $out in *after*) fail $name "the call came back" ;; esac
  case $out in *before*Regex.ob:*"runtime error: assertion failed"*) ;; *) fail $name "it stopped somewhere else" ;; esac
done
echo "trap-judge: 7 calls passed"
