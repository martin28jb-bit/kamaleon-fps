ui_print "       .-----.__"
ui_print "     .'  (o)    '-.___"
ui_print "    <____          _  '."
ui_print "         '-._||_.-'||-. )"
ui_print "   ==========''====''==(_@"
ui_print " "
ui_print "  Kamaleón FPS"
ui_print "  por Martin28_tech"
ui_print " "
ui_print "- Equipo: $(getprop ro.product.model), Android $(getprop ro.build.version.release)"

[ "$BOOTMODE" = true ] || abort "! Instálalo desde la app de root, no desde el recovery"
[ "$API" -ge 23 ] || abort "! Se necesita Android 6 o superior"
[ "$API" -ge 26 ] || ui_print "- En Android 6 y 7 va en automático: KsuWebUI pide Android 8."
if [ "$KSU" = true ] || [ "$APATCH" = true ]; then
  ui_print "- En este gestor hace falta ReZygisk o Zygisk Next."
elif [ "$ZYGISK_ENABLED" != 1 ]; then
  ui_print "! Zygisk está apagado. Actívalo en Magisk > Ajustes."
fi

# Al actualizar se conserva lo configurado, también lo de la versión que se llamaba FPS Unlocker.
MODS=${MODPATH%/*/*}/modules
OLD=$MODS/kamaleon_fps; LEGACY=$MODS/martin28_fps
[ -d "$OLD" ] || OLD=$LEGACY
for m in leanspoof CODMFPS COPG; do
  [ -d "$MODS/$m" ] && [ ! -e "$MODS/$m/disable" ] &&
    ui_print "! Tienes $m activo. Desactívalo: los dos cambian el modelo y chocan."
done
for f in targets.conf settings.conf detected.conf applied.list hz.bak; do
  [ -f "$OLD/$f" ] && cp "$OLD/$f" "$MODPATH/$f"
done
# En la 1.0 "Como estaba" dejaba la pantalla a 60 y el juego no pasaba de ahí: se cambia al modo automático.
if [ -f "$OLD/module.prop" ] && [ "$(sed -n 's/^versionCode=//p' "$OLD/module.prop")" -lt 13 ] && [ -f "$MODPATH/settings.conf" ]; then
  sed -i '/^hz=0$/d' "$MODPATH/settings.conf"
fi
if [ -d "$LEGACY" ]; then
  touch "$LEGACY/remove"
  ui_print "- FPS Unlocker se quitará al reiniciar; este lo reemplaza."
fi
sh "$MODPATH/kamaleon.sh" rebuild || abort "! No pude generar la configuración"
set_perm_recursive "$MODPATH" 0 0 0755 0644
ui_print "- Listo. Reinicia y toca Acción para abrir la interfaz."
ui_print " "
ui_print "  Suscríbete y entra al canal:"
ui_print "  YouTube:  youtube.com/@martin28_tech"
ui_print "  Telegram: t.me/+h6CACVPbhrxmMzYx"
