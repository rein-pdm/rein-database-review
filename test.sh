#!/bin/sh
# Walk the flow with fixed answers: each false safety fact must block.
cd "$(dirname "$0")" || exit 1
fail=0
db='main.scope={"has_database":true}'
facts() {
  { printf '{"both_versions":true,"no_data_loss":true,"access_kept":true,'
    printf '"short_locks":true,"way_back":true,"parameterized":true,'
    printf '"unsafe_details":"-","other_details":"-"}'
  } | sed "s/\"$1\":true/\"$1\":false/"
}
expect() {
  out=$(rein step --root . --json --input pr=PR "$@" | tr '\n' ' ')
  case $out in *'"kind":"done"'*"$want"*|*"$want"*'"kind":"done"'*) echo "ok   $name" ;;
    *) echo "FAIL $name: want '$want' in: $out"; fail=1 ;; esac
}
asks() {
  out=$(rein step --root . --json --input pr=PR "$@" | tr '\n' ' ')
  case $out in *'"kind":"request"'*'"key":"main.review"'*"$want"*|*"$want"*'"key":"main.review"'*'"kind":"request"'*) echo "ok   $name" ;;
    *) echo "FAIL $name: want '$want' in: $out"; fail=1 ;; esac
}
for f in both_versions no_data_loss access_kept short_locks way_back \
  parameterized; do
  name="$f false blocks" want='Answer blocking yes'
  asks --answer "$db" --answer "main.review>judge.facts=$(facts "$f")"
done
name="all facts true do not block" want='Answer blocking no'
asks --answer "$db" --answer "main.review>judge.facts=$(facts none)"
name="review answer blocks" want='Answer blocking yes, critical C1'
expect --answer "$db" \
  --answer 'main.review={"blocking":true,"critical":"C1","others":"-"}'
name="review answer does not block" want='Answer blocking no, critical \"-\", and others O1'
expect --answer "$db" \
  --answer 'main.review={"blocking":false,"critical":"-","others":"O1"}'
name="no database work does not block" want='Answer blocking no'
expect --answer 'main.scope={"has_database":false}'
exit $fail
