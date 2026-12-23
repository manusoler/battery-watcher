# Battery Watcher

**Avisos de escritorio para cuidar la batería del portátil: uno al llegar al 80 % mientras carga y otro al bajar al 20 % mientras se descarga.**

![Plataforma: Linux](https://img.shields.io/badge/plataforma-Linux-informational)
![Python 3](https://img.shields.io/badge/python-3-blue)
![systemd: unidad de usuario](https://img.shields.io/badge/systemd-usuario-lightgrey)
![Dependencias: notify--send](https://img.shields.io/badge/dependencias-notify--send-success)

Un único script de Python sin dependencias externas y un temporizador de systemd de usuario. No hay demonio residente: cada minuto el script se ejecuta, comprueba, avisa si toca y termina.

Estos son los dos avisos que envía:

> **Batería al 80%**
> Está al 80% y conectada a la corriente. Puedes desenchufar el cargador.

> **Batería al 20%**
> Queda un 20%. Conecta el cargador cuando puedas.

## Características

- **Dos umbrales**: 80 % con el cargador conectado y 20 % funcionando con batería.
- **Un aviso por ciclo**: cada umbral se recuerda una sola vez; no se repite cada minuto.
- **Histéresis de 2 puntos** para evitar avisos repetidos alrededor del límite.
- **Comprobación cada minuto** con un temporizador de systemd de usuario (la primera, 30 s después del arranque).
- **Detección automática de la batería** en `/sys/class/power_supply`: no hay que indicar `BAT0`, `BAT1`, etc.
- **Sin privilegios**: se instala en tu `$HOME`, sin `sudo`.
- **Solo avisa**: no cambia la carga ni suspende el equipo.

## Requisitos

- Linux con systemd de usuario.
- Python 3 (solo biblioteca estándar).
- `notify-send` (paquete `libnotify-bin` en Debian/Ubuntu; `libnotify` en varias distribuciones) y un servidor de notificaciones en el escritorio.

## Instalar

```sh
git clone <url-del-repo> battery-watcher
cd battery-watcher
sh install.sh
```

`install.sh` hace exactamente esto:

1. Copia `battery-watcher` a `~/.local/bin/battery-watcher` con permisos de ejecución.
2. Copia `battery-watcher.service` y `battery-watcher.timer` a `${XDG_CONFIG_HOME:-~/.config}/systemd/user/`.
3. Ejecuta `systemctl --user daemon-reload` y `systemctl --user enable --now battery-watcher.timer`.

Si ya había una versión instalada, esos tres ficheros se sobrescriben.

## Uso

Una vez instalado no hay que hacer nada más. Órdenes útiles:

| Orden | Para qué |
| --- | --- |
| `systemctl --user status battery-watcher.timer` | Ver si el temporizador está activo y cuándo vuelve a ejecutarse |
| `systemctl --user start battery-watcher.service` | Forzar una comprobación ahora |
| `journalctl --user -u battery-watcher.service` | Ver los mensajes de error del script |
| `~/.local/bin/battery-watcher` | Ejecutarlo a mano |

El sonido depende de la configuración del escritorio para las notificaciones. Los avisos se envían con urgencia crítica.

## Cómo funciona

| Aviso | Se envía cuando | Se rearma cuando |
| --- | --- | --- |
| **Batería al 80%** | Hay corriente externa, la batería está en estado de carga y el nivel es ≥ 80 % | Se desconecta el cargador o el nivel baja a 78 % o menos |
| **Batería al 20%** | No hay corriente externa, la batería se está descargando y el nivel es ≤ 20 % | Se conecta el cargador o el nivel sube a 22 % o más |

- El nivel y el estado se leen de la primera batería presente que se encuentre en `/sys/class/power_supply`.
- La corriente externa se deduce de las fuentes de tipo `Mains`, `USB*` o `Wireless`; si el kernel no expone ninguna, se usa el estado de la propia batería.
- Qué avisos se han enviado ya se guarda en `${XDG_STATE_HOME:-~/.local/state}/battery-watcher/state.json`.
- Si `notify-send` falla o no está instalado, el aviso no se da por enviado y se reintenta en la siguiente comprobación.
- Si no hay ninguna batería legible (un sobremesa, por ejemplo), el script termina sin error.

## Configuración

No hay fichero de configuración. Los valores están al principio de [`battery-watcher`](battery-watcher):

```python
HIGH_LIMIT = 80
LOW_LIMIT = 20
HYSTERESIS = 2
```

Cámbialos y vuelve a ejecutar `sh install.sh` para copiar la versión modificada. Los títulos de los avisos («Batería al 80%» y «Batería al 20%») son texto fijo: si cambias los límites, ajústalos también.

La frecuencia se define en [`systemd/battery-watcher.timer`](systemd/battery-watcher.timer) (`OnUnitActiveSec=1min`).

## Detener y desinstalar

Para detenerlo:

```sh
systemctl --user disable --now battery-watcher.timer
```

Para eliminarlo del todo, borra además lo que copió el instalador y el estado guardado:

```sh
rm -f ~/.local/bin/battery-watcher
rm -f "${XDG_CONFIG_HOME:-$HOME/.config}"/systemd/user/battery-watcher.service
rm -f "${XDG_CONFIG_HOME:-$HOME/.config}"/systemd/user/battery-watcher.timer
rm -rf "${XDG_STATE_HOME:-$HOME/.local/state}/battery-watcher"
systemctl --user daemon-reload
```

## Límite de carga del hardware

Este script solo avisa; no cambia la carga ni suspende el equipo. En el portátil donde se prepara, Linux expone el nivel y el estado de `BAT0`, pero no aparece una interfaz estándar `charge_control_*` para fijar el máximo al 80%. Si el fabricante ofrece un control en BIOS/UEFI o mediante una herramienta propia, se puede valorar aparte.

## Estructura

```text
battery-watcher                  Script de Python que comprueba y notifica
install.sh                       Instalador para el usuario actual
systemd/
├── battery-watcher.service      Unidad oneshot que ejecuta el script
└── battery-watcher.timer        Temporizador: una comprobación por minuto
```

## Licencia

battery-watcher se distribuye bajo la licencia **MIT**: consulta [LICENSE](LICENSE).
