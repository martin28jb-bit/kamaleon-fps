#!/system/bin/sh
MODDIR=${0%/*}
# El gestor desinstala antes de que Android termine de arrancar y ahí settings todavía no responde.
T=/data/adb/kamaleon_restore
mkdir -p "$T"
cp "$MODDIR/kamaleon.sh" "$MODDIR/hz.bak" "$T/" 2>/dev/null
( until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 3; done
  sleep 5; sh "$T/kamaleon.sh" restore; rm -rf /data/adb/kamaleon_restore ) </dev/null >/dev/null 2>&1 &
