![Kamaleón FPS](module/banner.png)

# Kamaleón FPS

Módulo para Android con root, creado por **Martin28_tech**. Le presenta a cada juego el modelo de un teléfono que ya trae habilitados los FPS altos. El resto de las aplicaciones sigue viendo el teléfono real.

[Descargar Kamaleón FPS v1.1](https://github.com/martin28jb-bit/kamaleon-fps/raw/main/Kamaleon_FPS_v1.1.zip) · [Ver el video](https://youtu.be/a9DnCVrFcVg)

## Qué hace

- Asigna un modelo recomendado a cada juego de su lista, entre ellos Call of Duty Mobile, PUBG Mobile, Free Fire, Delta Force y Arena Breakout.
- Busca otros juegos instalados y permite elegir el modelo a mano, juego por juego.
- Sube la pantalla a su máximo al entrar al juego y la devuelve al salir. También se puede fijar entre 60 y 240 Hz, si el teléfono la admite.
- Muestra los FPS reales de la última partida.
- Tiene una interfaz propia que abre en KsuWebUI.

## Novedades de la 1.1

En la 1.0, algunos juegos mostraban la opción de más FPS, pero el medidor seguía clavado en 60. Ya está corregido. El juego veía un teléfono con FPS altos, pero la pantalla seguía a 60 Hz.

- La pantalla sube a su máximo al entrar al juego y vuelve a como estaba al salir.
- Si tu teléfono la baja en plena partida, el módulo intenta subirla otra vez.
- Ahora ves los FPS reales de tu última partida dentro del módulo.
- Si algo sigue limitando, te dice si es la pantalla o el juego.
- Corregido: algunas pantallas de 120 Hz no mostraban la opción de 120.

Para actualizar, instala la 1.1 encima de la 1.0 y reinicia. Tus ajustes se conservan y los Hz pasan a Automático. Luego entra al módulo, toca **Abrir juego**, elige los FPS altos en los gráficos y juega un minuto. Al volver verás tus FPS reales.

Si no te sube, entra a **Diagnóstico > Copiar diagnóstico** y mándalo al [grupo de Telegram](https://t.me/+h6CACVPbhrxmMzYx) con el nombre del juego.

## Requisitos

- Android 6 o superior. La interfaz necesita Android 8; en Android 6 y 7 el módulo trabaja en automático.
- Root con Magisk, KernelSU o APatch.
- Zygisk activado. En KernelSU y APatch hace falta ReZygisk o Zygisk Next.
- En Magisk, la app [KsuWebUI](https://github.com/KOWX712/KsuWebUIStandalone/releases) para ver la interfaz.

## Instalación

1. Descarga [Kamaleon_FPS_v1.1.zip](https://github.com/martin28jb-bit/kamaleon-fps/raw/main/Kamaleon_FPS_v1.1.zip). No lo descomprimas.
2. Instálalo desde la sección de módulos de tu app de root, no desde el recovery.
3. Reinicia el teléfono.
4. En Magisk, toca **Acción** en el módulo. En KernelSU o APatch, abre la interfaz desde el gestor.
5. Entra a los ajustes gráficos del juego y elige los FPS.

## Antes de instalar

- Si tu pantalla es de 60 Hz, no verás más de 60 FPS.
- El módulo habilita la opción de FPS altos, pero no aumenta la potencia del teléfono. El resultado depende del juego, del procesador y de la pantalla.
- Desactiva otros módulos que cambien el modelo, como COPG, porque chocan entre sí.
- Algunos juegos pueden sancionar cuentas que usan root o modificaciones. Úsalo bajo tu responsabilidad.

Para quitarlo, desinstálalo desde la app de root y reinicia. La frecuencia de pantalla vuelve a su valor anterior.

## Contenido del repositorio

- `Kamaleon_FPS_v1.1.zip`: el módulo listo para instalar.
- `Kamaleon_FPS_1.zip`: el mismo archivo de la 1.1, para que sigan sirviendo los enlaces anteriores.
- `module/`: archivos del módulo.
- `native/`: código de la librería Zygisk y `build.sh` para compilarla.
- `test/`: pruebas.

## Créditos

Creado por Martin28_tech. La lista de modelos por juego se armó consultando Spoof Root Temporary (@LeanHijosdesusMadres / @modulostk), COPG (AlirezaParsi, Apache 2.0) y Game-Unlocker (rushiranpise, MIT). `zygisk.hpp` es de John "topjohnwu" Wu, con licencia ISC.

[YouTube](https://youtube.com/@martin28_tech) · [Telegram](https://t.me/+h6CACVPbhrxmMzYx)
