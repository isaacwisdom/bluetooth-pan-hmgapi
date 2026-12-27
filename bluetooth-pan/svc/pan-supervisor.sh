#!/system/bin/sh

# HMG-API owns this process, its restart policy and its persistent service log.
# The small root bridge is needed only because the stock PAN service is disabled
# and may only be enabled by a privileged caller. The APK performs all PAN state
# reconciliation through Android's Bluetooth APIs.

PAN_COMPONENT=com.android.bluetooth/.pan.PanService
APP_COMPONENT=org.egmp.bluetoothpan/org.egmp.bluetoothpan.PanControllerService
PREFS=/data/data/org.egmp.bluetoothpan/shared_prefs/pan.xml
BASELINE="$HMGAPI_DATA/pan-component-state"
LOGCAT_PID=

restore_component() {
    state=$(cat "$BASELINE" 2>/dev/null)
    if [ "$state" = disabled ]; then
        echo "Bluetooth PAN: restoring stock PAN component to disabled"
        pm disable --user 0 "$PAN_COMPONENT"
    elif [ "$state" = enabled ]; then
        echo "Bluetooth PAN: stock PAN component was already enabled; leaving it enabled"
    else
        echo "Bluetooth PAN: component baseline unknown; leaving current state unchanged"
    fi
}

cleanup() {
    trap - 1 2 15
    echo "Bluetooth PAN: supervisor stopping"
    # HMG-API can kill the supervisor five seconds after TERM.
    restore_component
    am startservice -n "$APP_COMPONENT" --es command disconnect >/dev/null 2>&1
    sleep 2
    am stopservice -n "$APP_COMPONENT" >/dev/null 2>&1
    if [ -n "$LOGCAT_PID" ]; then
        kill "$LOGCAT_PID" >/dev/null 2>&1
        wait "$LOGCAT_PID" >/dev/null 2>&1
    fi
}

trap 'exit 0' 1 2 15
trap cleanup 0

while [ "$(getprop sys.boot_completed)" != 1 ]; do
    sleep 2
done

echo "===== Bluetooth PAN 3.1.2 HMG-API session $(date) ====="
echo "Bluetooth PAN: supervisor started for mod $HMGAPI_MOD"
logcat -v time -s BluetoothPanDiag:I '*:S' &
LOGCAT_PID=$!
echo "Bluetooth PAN: diagnostic logcat pid=$LOGCAT_PID"

# Start the app first so it can remember the component's original state before
# this service changes it. HMGAPI_DATA keeps that baseline across service and
# unit restarts, and cleanup restores it when HMG-API stops the mod.
am startservice -n "$APP_COMPONENT"
if [ ! -f "$BASELINE" ]; then
    tries=0
    while [ "$tries" -lt 10 ]; do
        if grep -q 'name="pan_component_initially_enabled" value="true"' "$PREFS" 2>/dev/null; then
            echo enabled > "$BASELINE"
            break
        fi
        if grep -q 'name="pan_component_initially_enabled" value="false"' "$PREFS" 2>/dev/null; then
            echo disabled > "$BASELINE"
            break
        fi
        tries=$((tries + 1))
        sleep 1
    done
fi

case $(cat "$BASELINE" 2>/dev/null) in
    enabled) echo "Bluetooth PAN: stock PAN component was already enabled" ;;
    disabled) echo "Bluetooth PAN: stock PAN component was disabled" ;;
    *)
        echo "Bluetooth PAN: could not record the stock PAN component state; refusing to change it"
        exit 1
        ;;
esac

echo "Bluetooth PAN: enabling stock PAN component"
pm enable --user 0 "$PAN_COMPONENT"
am startservice -n "$APP_COMPONENT"

while true; do
    sleep 15
    if ! dumpsys activity services "$APP_COMPONENT" 2>/dev/null | grep -q ServiceRecord; then
        echo "Bluetooth PAN: controller stopped; starting it"
        am startservice -n "$APP_COMPONENT"
    fi
done
