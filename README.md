# lab-bas — Laboratorio académico: consola web de cajeros (BAS)

Proyecto Final Grupo 4 · Auditoría y Seguridad Informática · Universidad Autónoma del Perú · 2026-2

> **Solo laboratorio.** Banco Andino del Sur S.A. es ficticio. `app_vulnerable.py` contiene fallas
> deliberadas (CWE-22, CWE-639, CWE-321, CWE-434) y solo debe ejecutarse en redes internas de
> VirtualBox, sin puente a la red física. Todos los datos y archivos de prueba son ficticios e inocuos.

## Contenido
| Archivo | Uso |
|---|---|
| `bas-consola/app_vulnerable.py` | Versión "antes" con las 4 fallas marcadas |
| `bas-consola/app_segura.py` | Versión "después" con los controles aplicados |
| `bas-consola/crear_usuarios.py` | Genera `usuarios.json` con hashes Argon2id |
| `setup.sh` | Instala todo en Ubuntu Server (`/opt/bas-consola`) y crea los servicios |
| `bas-consola/modo.sh` | Cambia entre `vulnerable` y `segura` |
| `bas-consola/red-lab.sh` | Fija la IP del laboratorio (10.10.20.10 consola / 10.10.30.10 ATM) |
| `bas-consola/atm.sh` | Convierte el clon de Ubuntu en ATM simulado |
| `bas-consola/pruebas.sh` | P01, P02, P04 desde Kali |
| `bas-consola/revisar_secretos.sh` | P03 en Ubuntu |
| `bas-consola/segmentacion.sh` | P05 desde Kali y ATM |
| `bas-consola/dispensador.py` | Dispensador de billetes **simulado** del ATM (puerto 9999) |
| `bas-consola/dispensador.sh` | Instala y arranca el dispensador simulado en el ATM |

## Dispensador del ATM (puerto 9999)

En un cajero **real** el dispensador de billetes **no se controla por un puerto de red**: se maneja
con el estándar **CEN/XFS**, que es una API **local de hardware**. Para poder *demostrar en red* el
"puerto del dispensador" en este laboratorio, se incluye un servicio **simulado** (`dispensador.py`)
que escucha en **TCP 9999** en el ATM (`10.10.30.10:9999`). **No dispensa dinero real**: responde un
billete "entregado" ficticio y registra cada petición. El 9999 es un puerto elegido para el laboratorio.

```bash
# en el ATM: instalar/arrancar el dispensador simulado
cd /opt/bas-consola && ./dispensador.sh

# ver el puerto del dispensador a la escucha
sudo ss -lntp | grep 9999

# probar el dispensador (desde el ATM o una VM permitida por el firewall)
echo DISPENSAR | nc 10.10.30.10 9999
```

## Uso rápido
```bash
# Ubuntu (consola)
git clone https://github.com/<usuario>/lab-bas && cd lab-bas && bash setup.sh
cd /opt/bas-consola && ./red-lab.sh 10.10.20.10 10.10.20.1

# Kali
git clone https://github.com/<usuario>/lab-bas && cd lab-bas/bas-consola
./pruebas.sh http://10.10.20.10:8080 vulnerable
```
