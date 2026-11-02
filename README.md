# Battery Watcher

Avisos de escritorio al alcanzar el 80% mientras carga y el 20% mientras se descarga. Comprueba el nivel cada minuto y recuerda cada umbral una sola vez por ciclo; usa 2 puntos de histéresis para evitar avisos repetidos alrededor del límite.

## Instalar

Necesita Linux con systemd de usuario y `notify-send` (paquete `libnotify-bin` en Debian/Ubuntu; `libnotify` en varias distribuciones).

```sh
sh install.sh
```

El sonido depende de la configuración del escritorio para las notificaciones. El aviso del 20% usa urgencia crítica.

Para detenerlo:

```sh
systemctl --user disable --now battery-watcher.timer
```

## Límite de carga del hardware

Este script solo avisa; no cambia la carga ni suspende el equipo. En el portátil donde se prepara, Linux expone el nivel y el estado de `BAT0`, pero no aparece una interfaz estándar `charge_control_*` para fijar el máximo al 80%. Si el fabricante ofrece un control en BIOS/UEFI o mediante una herramienta propia, se puede valorar aparte.
