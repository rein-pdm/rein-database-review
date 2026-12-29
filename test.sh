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
check() {
  case $out in
    *"$1"*) ;;
    *) echo "FAIL $name: want '$1' in: $out"; fail=1; return 1 ;;
  esac
}
expect() {
  out=$(rein step --root . --json --input pr=PR "$@" | tr '\n' ' ')
  check '"kind":"done"' && check "$want" \
    && { [ -z "$more" ] || check "$more"; } \
    && { [ -z "$run" ] || check "$run"; } \
    && { [ -z "$req" ] || check "$req"; } && echo "ok   $name"
}
for f in both_versions no_data_loss access_kept short_locks way_back \
  parameterized; do
  name="$f false blocks" want='Answer blocking yes'
  more="fact $f is false" run='(run code <run code>)'
  req='CLAUDE_CODE_SESSION_ID:-$(date -u'
  expect --answer "$db" --answer "judge.facts=$(facts "$f")"
done
name="all facts true do not block" want='Answer blocking no' more= run= req=
expect --answer "$db" --answer "judge.facts=$(facts none)"
name="no database work does not block" want='Answer blocking no' more= run= req=
expect --answer 'main.scope={"has_database":false}'
exit $fail
