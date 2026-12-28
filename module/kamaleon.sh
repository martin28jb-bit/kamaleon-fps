#!/system/bin/sh
# Kamaleón FPS, Martin28_tech. Motor para Magisk, KernelSU y APatch.
# Uso: kamaleon.sh all|scan|apply|boot|rebuild|restore | open PAQUETE | canal youtube|telegram
#      set PAQUETE auto|off|PERFIL | opt auto|default|hz VALOR
DIR=${0%/*}
cd "$DIR" || exit 1
touch targets.conf detected.conf 2>/dev/null

# Los Android viejos traen un grep limitado y ni unzip ni awk. Con el busybox del gestor de root
# todas esas herramientas son iguales en cualquier versión; pm, settings y demás siguen siendo del sistema.
if [ -z "$KAMALEON_BB" ]; then
  for b in /data/adb/magisk/busybox /data/adb/ksu/bin/busybox /data/adb/ap/bin/busybox; do
    [ -x "$b" ] && KAMALEON_BB=1 ASH_STANDALONE=1 exec "$b" sh "$PWD/${0##*/}" "$@"
  done
fi

die() { echo "error: $1" >&2; exit 1; }
opt() { v=$(sed -n "s/^$1=//p" settings.conf 2>/dev/null); echo "${v:-$2}"; }
save() { # archivo; contenido por stdin. mv para que Zygisk nunca lea a medias
  cat > "$1.tmp" && chmod 644 "$1.tmp" && mv -f "$1.tmp" "$1" || die "no pude guardar $1"
  chcon u:object_r:system_file:s0 "$1" 2>/dev/null
  return 0
}
is_package() { echo "$1" | grep -qE '^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$'; }
is_profile() { cut -d'|' -f1 profiles.conf | grep -qxF -- "$1"; }
packages() { pm list packages --user 0 "$@" </dev/null 2>/dev/null | sed -n 's/^package://p' | tr -d '\r'; }

# Nunca se tocan: navegadores, WebView, tienda, servicios y apps del sistema.
PROTECTED='^(android|com\.android\..*|com\.google\..*|com\.miui\..*|com\.xiaomi\..*|com\.samsung\..*|com\.sec\..*|com\.chrome\..*|org\.chromium\..*|org\.mozilla\..*|com\.brave\..*|com\.opera\..*|com\.microsoft\..*|com\.duckduckgo\..*|com\.kiwibrowser\..*|com\.vivaldi\..*|com\.whatsapp.*|com\.facebook\..*|org\.telegram\..*|com\.topjohnwu\..*|io\.github\..*)(\||$)'

# Primera piel recomendada; con pantalla de 165 Hz o más, la que da 165 FPS si el juego la tiene.
PICK='function pick(list,   n, i, c, k) {
  n = split(list, c, ",")
  if (hz >= 165) for (i = 1; i <= n; i++) { split(c[i], k, ":"); if (k[2] == 165) return k[1] }
  split(c[1], k, ":"); return k[1]
}'

# paquete|perfil|origen. Manda lo que eligió el usuario, luego la lista y al final lo detectado.
resolve() {
  awk -F'|' -v auto="$(opt auto 1)" -v def="$(opt default rog8)" -v hz="$(max_hz)" "$PICK"'
    t=="g" && auto==1 { r[$1]=pick($3); s[$1]="lista" }
    t=="d" && auto==1 && !($1 in r) { r[$1]=def; s[$1]="motor" }
    t=="u" { r[$1]=$2; s[$1]="manual" }
    END { for (p in r) print p "|" r[p] "|" s[p] }
  ' t=g games.conf t=d detected.conf t=u targets.conf | grep -vE "$PROTECTED"
}

rebuild() {
  resolve | awk -F'|' '
    t=="p" { d[$1]=$3 "|" $4; next }
    $2 in d { print $1 "|" d[$2] }
  ' t=p profiles.conf t=r - | sort | save active.conf
}

# Un juego se reconoce por la librería de su motor, dentro o fuera del APK.
ENGINES='lib(unity|il2cpp|UE4|Unreal|cocos2d[a-z]*|godot_android|gdx|yoyo|GameMaker|cryengine|messiah|NeoX|flax)\.so'
scan() {
  packages -f -3 | while IFS= read -r line; do
    pkg=${line##*=}; base=${line%=*}; d=${base%/*}
    [ "$pkg" = "$line" ] && continue
    if ls "$d"/lib/* 2>/dev/null | grep -qE "$ENGINES"; then echo "$pkg"; continue; fi
    for a in "$d"/*.apk; do
      if unzip -l "$a" </dev/null 2>/dev/null | grep -qE "$ENGINES"; then echo "$pkg"; break; fi
    done
  done | sort | save detected.conf
}

max_hz() {
  dumpsys display </dev/null 2>/dev/null | grep -oE '(fps|refreshRate|vsyncRate)[=: ]+[0-9]+' | grep -oE '[0-9]+$' |
    awk '$1>m && $1<=240 {m=$1} END {print (m ? m : 60)}'
}

restore_hz() {
  [ -s hz.bak ] || return 0
  while read -r ns key old; do
    if [ "$old" = null ]; then settings delete "$ns" "$key"; else settings put "$ns" "$key" "$old"; fi </dev/null >/dev/null 2>&1
  done < hz.bak
  rm -f hz.bak
}

apply_hz() {
  hz=$(opt hz 0)
  [ "$hz" = 0 ] && { restore_hz; return; }
  keys=$(for k in "system peak_refresh_rate" "system min_refresh_rate" "secure miui_refresh_rate" "secure user_refresh_rate"; do
    v=$(settings get $k </dev/null 2>/dev/null)
    # Las claves de Xiaomi solo se tocan si el equipo ya las usa.
    case "$k" in secure*) [ -z "$v" ] || [ "$v" = null ] && continue ;; esac
    echo "$k ${v:-null}"
  done)
  [ -s hz.bak ] || echo "$keys" | save hz.bak
  echo "$keys" | while read -r ns key old; do settings put "$ns" "$key" "$hz" </dev/null >/dev/null 2>&1; done
}

apply() {
  rebuild
  # Desde Android 15 el sistema puede limitar los juegos a 60; es el mismo interruptor de Opciones de desarrollador.
  if [ "$(getprop ro.build.version.sdk)" -ge 35 ] 2>/dev/null; then
    if [ -s active.conf ]; then setprop debug.graphics.game_default_frame_rate.disabled true
    else setprop debug.graphics.game_default_frame_rate.disabled false; fi
  fi
  apply_hz
  return 0
}

restore() {
  setprop debug.graphics.game_default_frame_rate.disabled false 2>/dev/null
  restore_hz
}

# Otros módulos que también cambian el modelo pelean con este, y algunos lo cambian en todo el teléfono.
rivals() {
  for m in leanspoof CODMFPS COPG martin28_fps; do
    [ -d "/data/adb/modules/$m" ] && [ ! -e "/data/adb/modules/$m/disable" ] && [ ! -e "/data/adb/modules/$m/remove" ] && printf '%s ' "$m"
  done
}

zygisk_state() {
  for m in rezygisk zygisksu neozygisk; do
    [ -d "../$m" ] && [ ! -f "../$m/disable" ] && { echo on; return; }
  done
  command -v magisk >/dev/null 2>&1 || { echo off; return; }
  case "$(magisk --sqlite "SELECT value FROM settings WHERE key='zygisk'" 2>/dev/null)" in
    *value=1*) echo on ;; *) echo off ;;
  esac
}

case "$1" in
  all)
    # Todo lo que pinta la interfaz en una sola llamada: estado @@ pieles @@ juegos
    echo "version=$(sed -n 's/^version=//p' module.prop)"
    echo "zygisk=$(zygisk_state)"
    for k in auto:1 default:rog8 hz:0; do echo "${k%:*}=$(opt "${k%:*}" "${k#*:}")"; done
    echo "rivals=$(rivals)"
    echo "maxhz=$(max_hz)"
    echo "model=$(getprop ro.product.model)"
    echo "maker=$(getprop ro.product.manufacturer)"
    echo "sdk=$(getprop ro.build.version.sdk)"
    echo "abi=$(getprop ro.product.cpu.abi)"
    if command -v magisk >/dev/null 2>&1 && magisk --denylist status >/dev/null 2>&1 </dev/null; then
      magisk --denylist ls 2>/dev/null </dev/null | cut -d'|' -f1 | sort -u > deny.tmp
      echo "deny=$(cut -d'|' -f1 active.conf | grep -xFf deny.tmp | tr '\n' ' ')"
      rm -f deny.tmp
    fi
    # Juegos en los que la librería ya actuó desde el último arranque.
    logcat -d -s KAMALEON:I 2>/dev/null </dev/null | sed -n 's/.*KAMALEON *: \([^ ]*\) -> /ok=\1|/p' | sort -u
    echo @@
    cat profiles.conf
    echo @@
    # paquete|nombre|perfil|origen|perfil automático|pieles recomendadas
    packages > installed.tmp; packages -3 | grep -vE "$PROTECTED" > user.tmp
    resolve > resolved.tmp
    awk -F'|' -v auto="$(opt auto 1)" -v def="$(opt default rog8)" -v hz="$(max_hz)" "$PICK"'
      t=="g" { name[$1]=$2; cand[$1]=$3; prof[$1]=pick($3) }
      t=="d" { eng[$1]=1 }
      t=="r" { r[$1]=$2; s[$1]=$3 }
      t=="u" { show[$1]=1 }
      t=="i" && ($1 in prof || $1 in r) { show[$1]=1 }
      END { for (p in show) {
        kind = (p in s) ? s[p] : (p in prof || p in eng) ? "juego" : "app"
        a = auto!=1 ? "off" : (p in prof) ? prof[p] : (p in eng) ? def : "off"
        print p "|" name[p] "|" ((p in r) ? r[p] : "off") "|" kind "|" a "|" cand[p]
      } }
    ' t=g games.conf t=d detected.conf t=r resolved.tmp t=u user.tmp t=i installed.tmp | sort
    rm -f installed.tmp user.tmp resolved.tmp ;;
  set)
    is_package "$2" || die "paquete inválido"
    echo "$2" | grep -qE "$PROTECTED" && die "esa app está protegida"
    [ "$3" = auto ] || [ "$3" = off ] || is_profile "$3" || die "perfil inválido"
    { awk -F'|' -v p="$2" '$1!=p' targets.conf; [ "$3" = auto ] || echo "$2|$3"; } | save targets.conf
    apply ;;
  opt)
    case "$2=$3" in
      auto=0|auto=1|hz=0|hz=60|hz=90|hz=120|hz=144|hz=165|hz=185|hz=240) ;;
      default=*) is_profile "$3" || die "perfil inválido" ;;
      *) die "opción inválida" ;;
    esac
    { grep -v "^$2=" settings.conf 2>/dev/null; echo "$2=$3"; } | save settings.conf
    apply ;;
  open)
    is_package "$2" || die "paquete inválido"
    am force-stop "$2" </dev/null >/dev/null 2>&1
    monkey -p "$2" -c android.intent.category.LAUNCHER 1 </dev/null >/dev/null 2>&1 || die "no pude abrir $2" ;;
  canal)
    case "$2" in
      youtube) url='https://www.youtube.com/@martin28_tech?sub_confirmation=1' ;;
      telegram) url='https://t.me/+h6CACVPbhrxmMzYx' ;;
      *) die "canal desconocido" ;;
    esac
    am start -a android.intent.action.VIEW -d "$url" </dev/null 2>&1 | grep -qi '^error' && die "no hay una app para abrir $url"
    exit 0 ;;
  scan) scan; apply ;;
  rebuild) rebuild ;;
  apply) apply ;;
  boot)
    until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 3; done
    sleep 10
    # La beta anterior ponía los juegos en modo rendimiento; se devuelven a como estaban.
    if [ -f applied.list ]; then
      while read -r p; do cmd game mode standard "$p" </dev/null >/dev/null 2>&1; done < applied.list
      rm -f applied.list
    fi
    scan; apply ;;
  restore) restore ;;
  *) die "comando desconocido" ;;
esac
