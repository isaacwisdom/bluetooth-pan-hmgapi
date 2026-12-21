#!/bin/sh
set -eu

. "$HMGAPI_SDK/test/lib.sh"

MOD=$(CDPATH= cd -- "$(dirname "$0")" && pwd)

check "mod id" "bluetooth-pan" "$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["id"])' "$MOD/mod.json")"
check "built APK" yes "$([ -f "$HMGAPI_MOD_BUILD/app/BluetoothPan.apk" ] && echo yes || echo no)"
check "supervisor included" yes "$([ -f "$MOD/svc/pan-supervisor.sh" ] && echo yes || echo no)"
has "supervisor restores disabled baseline" 'pm disable --user 0 "$PAN_COMPONENT"' "$(cat "$MOD/svc/pan-supervisor.sh")"
has "supervisor refuses unknown baseline" 'refusing to change it' "$(cat "$MOD/svc/pan-supervisor.sh")"

if command -v plan_test >/dev/null 2>&1; then
    plan_test "$MOD"
else
    echo "HMG-API 1.1 SDK: package and script validation run separately"
fi
exit "$fail"
