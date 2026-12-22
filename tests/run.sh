#!/usr/bin/env bash
# Run one test snippet (or all) against index.html in a throwaway headless Edge profile.
# usage: bash tests/run.sh [browse|roundtrip|csv|about|perf ...]   (no argument = the ten functional tests)
# Each snippet is injected before </body> of a copy of index.html (tests/out/page.html), with an error
# collector in <head>; it POSTs its results to the local server, which writes tests/out/result.txt.
# Uses made-up slabs only, in a fresh --user-data-dir: never touches real data.
cd "$(dirname "$0")"; T="$(pwd)"; mkdir -p out
E="/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
HOOK='<head><script>window.__e=[];addEventListener("error",e=>__e.push(e.message));addEventListener("unhandledrejection",e=>__e.push("rej: "+(e.reason\&\&e.reason.message||e.reason)));</script>'
[ $# -eq 0 ] && set -- browse roundtrip csv about collage viewer lists crop zip listing
py -I srv.py 8765 & SP=$!; sleep 1.5; fails=0
for t in "$@"; do
  sed "s#<head>#$HOOK#" ../index.html | awk -v f="$t.html" '/<\/body>/{while((getline l<f)>0)print l} {print}' > out/page.html
  rm -f out/result.txt; rm -rf out/prof
  extra=""; [ "$t" = perf ] && extra="--enable-precise-memory-info"
  timeout 150 "$E" --headless=new --disable-gpu --no-first-run $extra --user-data-dir="$T/out/prof" "http://127.0.0.1:8765/tests/out/page.html" >/dev/null 2>&1 & EP=$!
  for i in $(seq 1 145); do [ -s out/result.txt ] && break; sleep 1; done
  kill $EP 2>/dev/null; wait $EP 2>/dev/null; rm -rf out/prof
  echo "== $t: $(grep -c '^PASS' out/result.txt 2>/dev/null) pass, $(grep -c '^FAIL' out/result.txt 2>/dev/null) fail"
  grep -v '^PASS' out/result.txt 2>/dev/null || { echo "NO RESULT"; fails=1; }
  grep -q '^FAIL' out/result.txt 2>/dev/null && fails=1
done
kill $SP 2>/dev/null; wait $SP 2>/dev/null; exit $fails
