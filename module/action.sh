#!/system/bin/sh
MODDIR=${0%/*}
UI=io.github.a13e300.ksuwebui
echo "Kamaleón FPS, por Martin28_tech"
if [ "$(getprop ro.build.version.sdk)" -lt 26 ]; then
  # KsuWebUI no existe para estas versiones: se detecta y se muestra el resultado aquí mismo.
  echo "- Buscando juegos..."
  sh "$MODDIR/kamaleon.sh" scan
  echo "- Juegos de este teléfono y el modelo que ven:"
  pm list packages | sed 's/^package://' | while read -r p; do
    sed -n "s/^$p|[^|]*|/  $p: /p" "$MODDIR/active.conf"
  done
elif [ "$KSU" = true ] || [ "$APATCH" = true ]; then
  echo "- Abre la interfaz desde tu gestor, en este mismo módulo."
elif pm path $UI >/dev/null 2>&1; then
  echo "- Abriendo la interfaz en KsuWebUI..."
  am start -n $UI/.WebUIActivity --es id kamaleon_fps --es name Kamaleon 2>&1 | grep -i error &&
    echo "- No abrió. Entra tú a KsuWebUI, dale permiso root y toca Kamaleón FPS."
else
  echo "- Te falta KsuWebUI para ver la interfaz. Abro su página de descarga."
  sleep 2
  am start -a android.intent.action.VIEW -d https://github.com/KOWX712/KsuWebUIStandalone/releases >/dev/null 2>&1
fi
exit 0
