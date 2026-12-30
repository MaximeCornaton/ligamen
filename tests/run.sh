#!/bin/sh
# Every test, with the program run by each of the shells it is written for.
status=0
for sh in sh dash bash; do
  for test in "$(dirname "$0")"/*.test.sh; do SH=$sh sh "$test" || status=1; done
done
exit "$status"
