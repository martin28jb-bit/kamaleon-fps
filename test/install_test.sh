#!/bin/sh
# Simula la instalación en Magisk: limpia, y encima de la versión anterior (martin28_fps).
Z=$1; T=$(mktemp -d); mkdir "$T/b"; export PATH=$T/b:$PATH
for c in cmd setprop settings; do printf '#!/bin/sh\n:' > "$T/b/$c"; done
printf '#!/bin/sh\necho 16\n' > "$T/b/getprop"; printf '#!/bin/sh\necho fps=120\n' > "$T/b/dumpsys"; printf '#!/bin/sh\necho package:com.tencent.ig\n' > "$T/b/pm"; chmod +x "$T"/b/*
ui_print(){ echo "  $1"; }; abort(){ echo "ABORT $1"; exit 1; }; set_perm_recursive(){ find "$1" -type d -exec chmod $4 {} +; find "$1" -type f -exec chmod $5 {} +; }
API=${API:-36}; BOOTMODE=true; ZYGISK_ENABLED=1
inst(){ mkdir -p "$MODPATH"; unzip -qo "$Z" -x 'META-INF/*' -d "$MODPATH"; . "$MODPATH/customize.sh"; }
MODPATH=$T/modules_update/kamaleon_fps; inst; echo "juegos: $(wc -l < "$MODPATH/active.conf")"
mv "$MODPATH" "$T/limpia"; mkdir -p "$T/modules/martin28_fps"; echo 'com.tencent.ig|xiaomi14' > "$T/modules/martin28_fps/targets.conf"
inst >/dev/null; grep -q 'com.tencent.ig|Xiaomi' "$MODPATH/active.conf" && [ -e "$T/modules/martin28_fps/remove" ] && echo "OK hereda ajustes y retira el anterior" || exit 1
