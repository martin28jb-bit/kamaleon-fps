![Kamaleón FPS](module/banner.png)

# Kamaleón FPS

Módulo para Android con root, creado por **Martin28_tech**. Le presenta a cada juego el modelo de un teléfono que ya trae habilitados los FPS altos. El resto de las aplicaciones sigue viendo el teléfono real.

[Descargar Kamaleón FPS v1.0](https://github.com/martin28jb-bit/kamaleon-fps/raw/main/Kamaleon_FPS_1.zip) · [Ver el video](https://youtu.be/a9DnCVrFcVg)

## Qué hace

- Asigna un modelo recomendado a cada juego de su lista, entre ellos Call of Duty Mobile, PUBG Mobile, Free Fire, Delta Force y Arena Breakout.
- Busca otros juegos instalados y permite elegir el modelo a mano, juego por juego.
- Permite fijar la frecuencia de la pantalla entre 60 y 240 Hz, si el teléfono la admite.
- Tiene una interfaz propia que abre en KsuWebUI.

## Requisitos

- Android 6 o superior. La interfaz necesita Android 8; en Android 6 y 7 el módulo trabaja en automático.
- Root con Magisk, KernelSU o APatch.
- Zygisk activado. En KernelSU y APatch hace falta ReZygisk o Zygisk Next.
- En Magisk, la app [KsuWebUI](https://github.com/KOWX712/KsuWebUIStandalone/releases) para ver la interfaz.

## Instalación

1. Descarga [Kamaleon_FPS_1.zip](https://github.com/martin28jb-bit/kamaleon-fps/raw/main/Kamaleon_FPS_1.zip). No lo descomprimas.
2. Instálalo desde la sección de módulos de tu app de root, no desde el recovery.
3. Reinicia el teléfono.
4. En Magisk, toca **Acción** en el módulo. En KernelSU o APatch, abre la interfaz desde el gestor.
5. Entra a los ajustes gráficos del juego y elige los FPS.

## Antes de instalar

- El módulo habilita la opción de FPS altos, pero no aumenta la potencia del teléfono. El resultado depende del juego, del procesador y de la pantalla.
- Desactiva otros módulos que cambien el modelo, como COPG, porque chocan entre sí.
- Algunos juegos pueden sancionar cuentas que usan root o modificaciones. Úsalo bajo tu responsabilidad.

Para quitarlo, desinstálalo desde la app de root y reinicia. La frecuencia de pantalla vuelve a su valor anterior.

## Contenido del repositorio

- `Kamaleon_FPS_1.zip`: el módulo listo para instalar.
- `module/`: archivos del módulo.
- `native/`: código de la librería Zygisk y `build.sh` para compilarla.
- `test/`: pruebas.

## Créditos

Creado por Martin28_tech. La lista de modelos por juego se armó consultando Spoof Root Temporary (@LeanHijosdesusMadres / @modulostk), COPG (AlirezaParsi, Apache 2.0) y Game-Unlocker (rushiranpise, MIT). `zygisk.hpp` es de John "topjohnwu" Wu, con licencia ISC.

[YouTube](https://youtube.com/@martin28_tech) · [Telegram](https://t.me/+h6CACVPbhrxmMzYx)
