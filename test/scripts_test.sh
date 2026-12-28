#!/bin/sh
# Prueba kamaleon.sh con comandos de Android simulados. Uso: test_scripts.sh "<shell>"
SH=$1; H=$(cd "$(dirname "$0")/.." && pwd); T=$(mktemp -d); trap 'pkill -f "$T/mod/kamaleon.sh"; rm -rf "$T"' EXIT
mkdir -p "$T/bin" "$T/app/uni/lib/arm64" "$T/app/plain" "$T/app/split"; cp -r "$H/module" "$T/mod"; LOG=$T/log; : > "$LOG"
touch "$T/app/uni/lib/arm64/libunity.so" "$T/app/uni/base.apk"
(cd "$T" && mkdir -p z/lib/arm64-v8a && touch z/lib/arm64-v8a/libUE4.so z/x && cd z && zip -qr ../app/split/split_config.arm64_v8a.apk lib && zip -q ../app/plain/base.apk x && cp ../app/plain/base.apk ../app/split/base.apk)
cat > "$T/bin/pm" <<X
#!/bin/sh
case "\$*" in *-f*) printf 'package:$T/app/uni/base.apk=com.indie.uni\npackage:$T/app/plain/base.apk=com.banco.app\npackage:$T/app/split/base.apk=com.indie.ue\npackage:$T/app/plain/base.apk=com.tencent.ig\n';;
*) printf 'package:com.indie.uni\npackage:com.banco.app\npackage:com.indie.ue\npackage:com.tencent.ig\n';; esac
X
for c in cmd setprop am monkey svc; do printf '#!/bin/sh\necho "%s $*" >> %s\n' $c "$LOG" > "$T/bin/$c"; done
cat > "$T/bin/settings" <<X
#!/bin/sh
mkdir -p $T/set; case \$1 in get) cat "$T/set/\$2.\$3" 2>/dev/null || echo null;; put) echo "\$4" > "$T/set/\$2.\$3";; delete) rm -f "$T/set/\$2.\$3";; list) cd "$T/set" && for f in \$2.*; do [ -f "\$f" ] && echo "\${f#*.}=\$(cat "\$f")"; done;; esac
X
printf '#!/bin/sh\ncase $1 in ro.build.version.sdk) echo 35;; sys.boot_completed) echo 1;; *) echo x;; esac\n' > "$T/bin/getprop"
printf '#!/bin/sh\necho "DisplayModeRecord{id=1, width=1220, height=2712, fps=120.00001, vsync=120}, {fps=60.0}"\n' > "$T/bin/dumpsys"
printf '#!/bin/sh\necho "12-25 10:00:00.000  999  999 I KAMALEON  : com.tencent.ig -> NX809J"\n' > "$T/bin/logcat"
chmod +x "$T"/bin/*; export PATH="$T/bin:$PATH"
m() { $SH "$T/mod/kamaleon.sh" "$@"; }
n=0; ok() { n=$((n+1)); if eval "$2"; then :; else echo "FALLA [$SH]: $1"; cat "$T/mod/active.conf" | head -5; exit 1; fi; }
C=$T/mod
mkdir -p "$T/set"; echo 60 > "$T/set/system.peak_refresh_rate"; echo 60 > "$T/set/secure.user_refresh_rate"
m scan
ok "detecta Unity suelto y UE4 en split, no la app normal" '[ "$(cat $C/detected.conf | tr "\n" ,)" = "com.indie.ue,com.indie.uni," ]'
ok "PUBG con su perfil" 'grep -qx "com.tencent.ig|Nubia|NX809J" $C/active.conf'
ok "detectado usa el predeterminado" 'grep -q "^com.indie.uni|asus|ASUS_AI2401" $C/active.conf'
ok "banco fuera" '! grep -q banco $C/active.conf'
ok "todas las líneas tienen 3 columnas" '! awk -F"|" "NF!=3" $C/active.conf | grep -q .'
for p in com.android.chrome com.google.android.webview org.mozilla.firefox com.whatsapp com.miui.home; do echo "$p|rog8" >> $C/targets.conf; echo $p >> $C/detected.conf; done; m apply
ok "navegadores y sistema fuera aunque estén en la configuración" '! grep -qE "chrome|webview|mozilla|whatsapp|miui" $C/active.conf && ! m set com.android.chrome rog8 2>/dev/null'
ok "quita límite de 60 en Android 15" 'grep -q "default_frame_rate.disabled true" $LOG'
ok "sin tocar pantalla de fábrica" '[ "$(cat $T/set/system.peak_refresh_rate)" = 60 ]'
m set com.tencent.ig off
ok "apagar juego" '! grep -q "^com.tencent.ig|" $C/active.conf'
m set com.tencent.ig xiaomi14; ok "perfil manual" 'grep -q "^com.tencent.ig|Xiaomi|23116PN5BC" $C/active.conf'
m all > "$T/l"
ok "listado" 'grep -qx "com.tencent.ig|PUBG Mobile|xiaomi14|manual|redmagic11|redmagic11,oneplus15,s24ultra" $T/l && grep -qx "com.banco.app||off|app|off|" $T/l && [ "$(grep -cx @@ $T/l)" = 2 ]'
m set com.tencent.ig auto; ok "volver a auto" 'grep -q "^com.tencent.ig|Nubia" $C/active.conf'
ok "rechaza inyección" '! m set "com.a;id" off 2>/dev/null && ! m set com.a.b "x y" 2>/dev/null && ! m opt hz 999 2>/dev/null && ! m opt default nada 2>/dev/null'
m opt default s24ultra; ok "cambia predeterminado" 'grep -q "^com.indie.uni|samsung|SM-S928B" $C/active.conf'
m opt hz 120; ok "hz 120" '[ "$(cat $T/set/system.peak_refresh_rate)$(cat $T/set/system.min_refresh_rate)$(cat $T/set/secure.user_refresh_rate)" = 120120120 ] && [ ! -e $T/set/secure.miui_refresh_rate ]'
m opt hz 90; m opt hz 0; ok "restaura pantalla" '[ "$(cat $T/set/system.peak_refresh_rate)$(cat $T/set/secure.user_refresh_rate)" = 6060 ] && [ ! -e $T/set/system.min_refresh_rate ]'
m set com.activision.callofduty.shooter auto
ok "120 Hz: COD con la de 144" 'grep -qx "com.activision.callofduty.shooter|vivo|V2417A" $C/active.conf'
cp "$T/bin/dumpsys" "$T/dumpsys120"; printf '#!/bin/sh\necho "{fps=60.0}, {fps=165.0}"\n' > "$T/bin/dumpsys"; m apply; m all > "$T/l"
ok "165 Hz: elige la de 165 donde existe" 'grep -qx "com.activision.callofduty.shooter|OnePlus|PLK110" $C/active.conf && grep -qx "com.supercell.brawlstars|OnePlus|PLK110" $C/active.conf && grep -qx "com.tencent.ig|Nubia|NX809J" $C/active.conf && grep -qx maxhz=165 $T/l'
m opt hz 165; ok "fija 165 Hz" '[ "$(cat $T/set/system.peak_refresh_rate)" = 165 ]'; m opt hz 0
cp "$T/dumpsys120" "$T/bin/dumpsys"
m opt auto 0; ok "auto apagado" '[ ! -s $C/active.conf ]'
m set com.indie.uni rog8; ok "manual con auto apagado" '[ "$(wc -l < $C/active.conf)" -eq 1 ]'
m all > "$T/l"; ok "estado" 'grep -qx maxhz=120 $T/l && grep -qx "ok=com.tencent.ig|NX809J" $T/l && grep -qx zygisk=off $T/l'
m set com.activision.callofduty.shooter legiony700; ok "COD con el modelo exacto" 'grep -qx "com.activision.callofduty.shooter|lenovo|Lenovo TB-9707F" $C/active.conf'
m opt hz auto; m open com.indie.uni; ok "abrir un juego de la lista sube la pantalla" '[ "$(cat $T/set/system.peak_refresh_rate)" = 120 ]'
m open com.tencent.ig; ok "abrir reinicia el juego" 'grep -q "am force-stop com.tencent.ig" $LOG && grep -q "monkey -p com.tencent.ig" $LOG && ! m open "a;b" 2>/dev/null'
echo com.x.y > $C/applied.list; mkdir -p "$T/nosleep"; printf '#!/bin/sh\n:' > "$T/bin/sleep"; chmod +x "$T/bin/sleep"; m boot; ok "arranque limpia el modo juego de la beta anterior" 'grep -q "game mode standard com.x.y" $LOG && [ ! -e $C/applied.list ]'
m canal youtube; m canal telegram; ok "abre los canales" 'grep -q "am start .*youtube.com/@martin28_tech?sub_confirmation=1" $LOG && grep -q "am start .*t.me/+h6CACVPbhrxmMzYx" $LOG && ! m canal otro 2>/dev/null'
m restore; ok "nunca crea system.prop" '[ ! -e $C/system.prop ]'
ok "sin temporales" '! ls $C/*.tmp 2>/dev/null | grep -q .'
ok "perfiles referidos existen" '! cut -d"|" -f3 $C/games.conf | tr , "\n" | cut -d: -f1 | sort -u | while read -r x; do cut -d"|" -f1 $C/profiles.conf | grep -qx "$x" || echo "$x"; done | grep .'
echo "OK [$SH]: $n comprobaciones"
