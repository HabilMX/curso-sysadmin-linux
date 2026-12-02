# Lección 01 — El primer día: red

**Por Dorian Chávez, fundador de Hábil y arquitecto de integración.**

**Antes de leer, seis palabras.** Una línea cada una; las demás llegan en el paso donde se usan.

- **Interfaz:** la «tarjeta de red» del servidor, vista por el sistema. Tiene un nombre (`enp0s8`, `enp0s3`) y puede
  estar arriba (`UP`) o abajo (`DOWN`).
- **Dirección IP:** el número con el que la red encuentra a tu servidor, por ejemplo `10.0.2.15`. El `/24` que la
  acompaña dice qué tan grande es su red.
- **Puerta de enlace:** la máquina a la que tu servidor le entrega todo lo que va fuera de su red. En la tabla de
  rutas aparece como `default via …`.
- **DNS:** el servicio que convierte un nombre (`ubuntu.com`) en una dirección IP.
- **DHCP:** la forma automática de recibir dirección, puerta y DNS al conectarte. Lo contrario es una configuración
  **estática**: la escribes tú.
- **Netplan:** el lugar donde Ubuntu guarda cómo debe quedar la red. Son archivos de texto en `/etc/netplan/`.

**Qué te llevas:** sabes leer la red de un servidor en cuatro comandos, cortar una interfaz desde la consola
sabiendo de antemano qué le pasa a tu sesión de SSH, y cambiar la configuración de la red con una prueba que se
deshace sola si te equivocas.

**Idea nueva de esta lección (la única que se evalúa):** la red de un servidor **se lee antes de tocarla**, y se
cambia con `netplan try`, que normalmente la regresa sola si no confirmas. Es una red de seguridad, no una garantía:
la consola y la instantánea siguen ahí. Y `try` regresa la red, **no el archivo**: el archivo lo arreglas tú.

**En qué orden va:** lees tu red y la anotas (paso 1), tomas una instantánea (paso 2), bajas la interfaz desde la
consola (paso 3), cambias la red a dirección fija con `netplan try` (paso 4), te equivocas a propósito y miras qué
regresa y qué no (paso 5), y decides cuándo usar `try`, cuándo `apply` y cuándo la consola (paso 6).

---

## La escena

*Escenario inventado.*

Martes, 18:10. Sofía tiene que fijar la dirección de un servidor que hasta hoy la recibía sola. Escribe el cambio
en el archivo de netplan, corre `netplan try` y su sesión de SSH se congela. Se equivocó en un número.

No entra en pánico: sabe que `try` se deshace solo. A los dos minutos la terminal despierta, el servidor dice
*Reverting.* y todo vuelve a funcionar. Sofía respira, piensa «ya quedó como estaba» y se va a su casa.

Miércoles, 03:00. El servidor se reinicia para aplicar unas actualizaciones. Al arrancar, lee la configuración de
la red de sus archivos. **El archivo todavía tiene el número equivocado.** Nadie lo corrigió: `try` regresó la red
que estaba funcionando, pero el archivo se quedó tal como Sofía lo dejó.

A las 03:02 el servidor está vivo, con una dirección que nadie conoce y sin poder recibir conexiones. A las 07:00
llegan los primeros clientes.

En esta lección vas a cometer el error de Sofía a propósito, en tu máquina virtual, y vas a ver con tus propios ojos
qué se deshace y qué no.

---

## Antes de empezar

**Qué necesitas:**

- Tu máquina virtual `servidor` de la lección 00, con `bash verifica 00 tu-usuario` en verde.
- Las dos puertas abiertas: una terminal con SSH (`ssh -p 2222 tu-usuario@127.0.0.1`) y la ventana de la consola.

**Qué tan probado está cada camino:**

| Tu computadora | Estado de esta lección |
|---|---|
| Mac con Apple silicon (M1 en adelante) | ✅ **Medido** el 2-dic-2026 en la misma máquina virtual de la lección 00 (VirtualBox 7.2.22, Ubuntu 26.04.1 arm64, netplan 1.2): cada salida que verás citada sale de esa medición |
| Linux en una PC normal | ⏳ **Sin medir todavía** |
| Windows 11 | ⏳ **Sin medir todavía** |

**El nombre de tu interfaz cambia según tu computadora.** En la Mac de la prueba se llama **`enp0s8`**. En una PC
con Linux o Windows lo más probable es que se llame **`enp0s3`** (sin medir). En esta lección escribimos `enp0s8`:
**donde lo veas, pon el nombre que te dé tu máquina en el paso 1.** Si escribes uno que no existe, el comando
contesta `Cannot find device` y no cambia nada.

**La regla del curso sigue:** todo comando que cambia la red se escribe a mano y se predice antes de darle Enter. En
esta lección los cuatro momentos clave llevan el letrero **Predice**, pero la regla vale para todos.

**Cuánto tiempo:** unos 60 minutos (estimado; lo ajustamos con la primera generación de alumnos).

---

## Paso 1 · Lee tu red

Antes de tocar la red de un servidor, se lee. Son cuatro preguntas y cuatro comandos. Corre todos **por SSH**: leer
no cambia nada.

**¿Qué interfaces tengo y qué dirección tiene cada una?**

```bash
ip -br a
```

`-br` quiere decir «breve»: una línea por interfaz. En la Mac de la prueba contestó:

```
lo               UNKNOWN        127.0.0.1/8 ::1/128
enp0s8           UP             10.0.2.15/24 metric 100 fd17:625c:f037:2:a00:27ff:fef2:dd81/64 fe80::a00:27ff:fef2:dd81/64
```

Léela por columnas: **nombre**, **estado**, **direcciones**. `lo` es la interfaz que la máquina usa para hablarse a
sí misma; no sale a ninguna red. La que importa es la otra: `enp0s8`, arriba (`UP`), con la dirección `10.0.2.15/24`.
`metric 100` es la preferencia de esa dirección frente a otras rutas; hoy no la usamos. Lo que sigue (`fd17:…`,
`fe80::…`) son direcciones IPv6; hoy trabajamos con IPv4.

`/24` dice que las primeras tres partes del número (`10.0.2`) son la red, y la última (`15`) es tu máquina dentro de
ella. Para llegar a otra máquina `10.0.2.algo`, tu servidor no necesita la puerta de enlace: la busca directo.

> 💡 `ip a`, sin `-br`, da lo mismo con mucho más detalle. Úsalo cuando necesites ver algo que la versión breve no
> trae.

**¿Por dónde salgo a internet?**

```bash
ip route
```

```
default via 10.0.2.2 dev enp0s8 proto dhcp src 10.0.2.15 metric 100
10.0.2.0/24 dev enp0s8 proto kernel scope link src 10.0.2.15 metric 100
…
```

La línea que importa es la que empieza con `default`: **todo lo que no sea de mi red, mándalo a `10.0.2.2` por
`enp0s8`**. `10.0.2.2` es tu puerta de enlace. `proto` dice de dónde salió la ruta: `dhcp`, que alguien se la dio
por DHCP. En tu máquina virtual, ese alguien es VirtualBox: su manual dice que, con el NAT que trae y un solo
adaptador, la máquina recibe `10.0.2.15` y la puerta `10.0.2.2`. Es lo que medimos; **anota los tuyos**. Puede que
veas una o dos líneas más; ahora no te preocupan. (En este curso tu servidor tiene una sola ruta `default`; un
servidor con varias ya es otra lección.)

**¿Quién me traduce los nombres?**

```bash
resolvectl dns
```

Contesta con una línea como `Link 2 (enp0s8): …` y una o más direcciones. El manual de VirtualBox dice que su DNS
de siempre es `10.0.2.3`; en la Mac de la prueba salió otro: el de la red donde estaba conectada la Mac. **No copies el nuestro: anota el tuyo.** Lo que
sí debe pasar es que aparezca tu interfaz con al menos una dirección.

**¿Llego de verdad?**

```bash
ping -c 3 ubuntu.com
curl -sI https://ubuntu.com | head -1
```

`ping` manda tres mensajes de prueba y espera respuesta. Si contesta, el servidor encontró la dirección de
`ubuntu.com` y llegó hasta ella. `curl -sI` pide solo el encabezado de una página web: comprueba que también llegas
por HTTPS. En la prueba contestó `HTTP/2 200`, que quiere decir «aquí está»; si a ti te sale otro número de tres
cifras, también llegaste: lo importante es que conteste.

**Ahora anótalo.** El `verifica` de esta lección compara lo que leíste contra la máquina. Crea el archivo
`~/mi-red.txt` con tres líneas, **con tus datos** (estos son los de la Mac de la prueba):

```bash
nano ~/mi-red.txt
```

```
interfaz enp0s8
ip 10.0.2.15/24
puerta 10.0.2.2
```

En `nano` guardas con **Ctrl + O** y Enter, y sales con **Ctrl + X**.

---

## Paso 2 · Toma la foto antes de tocar

Desde aquí vas a cambiar la red. Lo primero, como dice la regla de la lección 00: una instantánea con nombre. En la
terminal de **tu computadora** (no dentro de SSH):

```bash
VBoxManage snapshot servidor take antes-de-red --description "Lección 01, antes de tocar la red"
```

Si algo sale mal en los pasos siguientes y no sabes cómo volver, apagas y restauras `antes-de-red`, como en el paso
6 de la lección 00. Es la tercera puerta.

---

## Paso 3 · Baja la interfaz desde la consola

Vas a apagar la tarjeta de red del servidor desde adentro. Por eso se hace desde la **consola**: si lo hicieras por
SSH, cortarías la misma red por la que estás conectada, y no podrías escribir el comando para subirla.

Prepara el lugar: en tu terminal de SSH deja corriendo un reloj que imprime la hora cada dos segundos.

```bash
while true; do date +%T; sleep 2; done
```

Ahora ve a la **ventana de la consola**, entra con tu usuario si te lo pide, y escribe:

```bash
sudo ip link set enp0s8 down
```

> 📝 **Predice.** Este comando cambia la red: escríbelo a mano y con el nombre de tu interfaz. Antes de darle
> Enter, escribe dos líneas: qué le pasa al reloj de tu terminal de SSH, y qué crees que pasa cuando subas la
> interfaz otra vez.

Mira las dos ventanas:

- **SSH:** el reloj se detiene. La ventana no se cierra ni da error: simplemente deja de llegar.
- **Consola:** sigues dentro. Pregúntale a la máquina:

```bash
ip -br a show enp0s8
ip route
ping -c 1 10.0.2.2
```

En la prueba, la interfaz dijo `DOWN` **y ya no tenía dirección**; `ip route` no contestó nada, y `ping` dijo
`connect: Network is unreachable`. Sin interfaz arriba, el servidor no sabe por dónde mandar nada.

Súbela, también desde la consola:

```bash
sudo ip link set enp0s8 up
```

> 📝 **Predice.** También cambia la red. ¿En cuánto tiempo crees que vuelve la dirección? ¿Se recupera tu sesión de
> SSH o tienes que abrir otra?

Espera unos segundos y vuelve a correr `ip -br a show enp0s8`. En la prueba, a los **6 segundos** la interfaz ya
estaba `UP`, con la misma `10.0.2.15/24` y su ruta `default`: el sistema volvió a aplicar la configuración de
netplan él solo.

Ahora mira tu terminal de SSH: **el reloj volvió**, y te entrega de golpe las horas que se quedaron atoradas. En la
prueba, con la interfaz 15 segundos abajo, la sesión se congeló esos 15 segundos y siguió como si nada: la dirección
era la misma, así que la conexión aguantó. Detén el reloj con **Ctrl + C**.

> ⚠️ **Que la sesión regrese no está garantizado.** Regresó porque el corte fue corto y la dirección no cambió. Si
> tarda mucho o la dirección cambia, la sesión no vuelve: la cierras con Enter, `~` y `.`, y abres otra.

---

## Paso 4 · Cambia la red a dirección fija, con red de seguridad

Hasta ahora tu servidor recibe su dirección por DHCP. Un servidor necesita una **dirección estable y conocida**: los
demás tienen que encontrarlo siempre en el mismo lugar. En producción eso se logra de varias formas (una dirección
fija, una reserva en el DHCP, lo que ofrezca el proveedor); en este curso la escribes fija. Vas a dejar la misma dirección que ya tienes, pero escrita
por ti, y a cambiar el DNS por dos públicos: `1.1.1.1` y `9.9.9.9`.

**Primero, mira qué archivos hay, lee el tuyo y guarda una copia.** Por SSH:

```bash
sudo ls -l /etc/netplan/ /run/netplan/ /lib/netplan/
sudo cat /etc/netplan/00-installer-config.yaml
sudo cp /etc/netplan/00-installer-config.yaml ~/netplan-original.yaml
```

Netplan lee los archivos `.yaml` de esas tres carpetas y los combina. En la Mac de la prueba solo había uno:
`/etc/netplan/00-installer-config.yaml` (las otras dos carpetas no tenían ninguno). **Si tú ves otro nombre, usa el
tuyo en todos los comandos de esta lección. Si ves más de un archivo, detente aquí**: tu máquina no es la de la
lección 00, y cambiar uno solo podría no cambiar la red.

En la Mac de la prueba, el instalador dejó este archivo, solo legible por `root` (`-rw-------`):

```yaml
# This is the network config written by 'subiquity'
network:
  ethernets:
    enp0s8:
      dhcp4: true
      dhcp6: true
      match:
        macaddress: 08:00:27:f2:dd:81
      set-name: enp0s8
  version: 2
```

Es un archivo YAML: texto donde los espacios al inicio de cada renglón dicen qué va dentro de qué. Léelo de arriba
abajo: es la red (`network`), sus interfaces de cable (`ethernets`), la interfaz `enp0s8`, y dos órdenes: pide
dirección por DHCP en IPv4 y en IPv6. `match` y `set-name` amarran el nombre a la tarjeta por su MAC, el número de
fábrica de la tarjeta. **Esas dos líneas son de tu máquina: no copies las nuestras.**

**Ahora edítalo:**

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

Déjalo así, **con tu interfaz y tu MAC** (lo que cambia está marcado con `# ←`):

```yaml
network:
  version: 2
  ethernets:
    enp0s8:
      match:
        macaddress: 08:00:27:f2:dd:81
      set-name: enp0s8
      dhcp4: false                 # ← ya no pide dirección
      dhcp6: false                 # ←
      addresses: [10.0.2.15/24]    # ← la dirección, escrita por ti
      routes:                      # ← la puerta de enlace
        - to: default
          via: 10.0.2.2
      nameservers:                 # ← el DNS
        addresses: [1.1.1.1, 9.9.9.9]
```

En YAML **los espacios mandan**: en este archivo cada nivel va dos espacios más adentro que el anterior, siempre con
espacios y nunca con tabulador. Si un renglón queda desalineado, netplan no entiende el archivo.

**Revisa la escritura antes de aplicar:**

```bash
sudo netplan generate
```

Si no dice nada, netplan pudo leer el archivo. Eso todavía no prueba que la red funcione: eso lo compruebas con
`try` y con las lecturas del paso 1. Si se queja de un renglón, corrígelo antes de seguir. Un aviso que puede
salir: `Permissions for /etc/netplan/00-installer-config.yaml are too open`. Quiere decir que el archivo quedó
legible para todos; lo regresas con `sudo chmod 600 /etc/netplan/00-installer-config.yaml`.

**Pruébalo con red de seguridad:**

```bash
sudo netplan try
```

> 📝 **Predice.** Este comando cambia la red. Escribe qué crees que pasa si **no** presionas nada, y qué pasa si
> presionas Enter.

`netplan try` aplica la configuración nueva y te pregunta si la quieres conservar. En la prueba se vio así:

```
Do you want to keep these settings?

Press ENTER before the timeout to accept the new configuration

Changes will revert in 120 seconds
```

Tienes **120 segundos** (así viene, según la documentación). Si no presionas Enter, regresa la red a como estaba.
Esa es la red de seguridad: si el cambio te dejara sin SSH, no podrías presionar Enter, y a los dos minutos el
servidor regresaría solo. **Normalmente.** La documentación de netplan avisa que hay fallas conocidas y pide
comprobar que la red de verdad regresó. Por eso la consola y la instantánea siguen abiertas: si no regresa, entras
por la consola o restauras `antes-de-red`.

Como esta vez la dirección no cambia, tu sesión de SSH sigue viva. **Presiona Enter.** En la prueba contestó
`Configuration accepted.`

**Comprueba que quedó:**

```bash
ip route
resolvectl dns
ping -c 3 ubuntu.com
```

En la prueba: `default via 10.0.2.2 dev enp0s8 proto static` (ya no dice `dhcp`: ahora la escribiste tú),
`Link 2 (enp0s8): 1.1.1.1 9.9.9.9`, y `ping` contestó.

**¿Y `netplan apply`?** No lo necesitas: al presionar Enter, `try` ya dejó aplicada la configuración. `apply` lee
los archivos de netplan y los pone en marcha **sin preguntar y sin regresar nada**: vuelve a levantar la red aunque
nada haya cambiado. En la prueba tardó un segundo y la sesión de SSH siguió, pero eso no está garantizado. Por eso,
en este curso, `apply` se corre **desde la consola**, cuando ya no tienes SSH o cuando un cambio ya probado necesita
volver a aplicarse.

Puede que veas otra vez una dirección `fd17:…` en `ip -br a`, y también en `resolvectl dns`, aunque pusiste
`dhcp6: false`. `dhcp6: false` apaga una de las formas de recibir IPv6, no todas: el sistema también acepta los
avisos del router (se llaman RA, *Router Advertisements*), que pueden traer una dirección y un DNS. En la prueba
aparecieron después de bajar y subir la interfaz. Hoy trabajamos con IPv4 y no los vamos a cambiar.

---

## Paso 5 · Equivócate a propósito y mira qué regresa

Ahora el error de Sofía, en tu máquina de práctica. Vas a escribir una dirección equivocada y probarla con `try`.

**Toma otra foto antes** (en tu computadora):

```bash
VBoxManage snapshot servidor take antes-del-error
```

Por SSH, abre el archivo y cambia **solo** la dirección, de `10.0.2.15/24` a `10.0.2.99/24`:

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

Pruébalo con un plazo corto, para no esperar dos minutos:

```bash
sudo netplan try --timeout 30
```

> 📝 **Predice.** Escribe tres líneas: qué le pasa a tu sesión de SSH, qué pasa a los 30 segundos, y qué número
> crees que dice el archivo después.

**Qué pasó en la prueba:** la sesión se congeló justo después de la pregunta. Tu SSH llegaba a la `10.0.2.15` y esa
dirección ya no existía, así que nadie podía presionar Enter. A los **28 segundos** la terminal despertó
de golpe con todo junto:

```
Changes will revert in  1 seconds
Reverting.
```

La red volvió a `10.0.2.15` y la sesión siguió. Comprueba la red y luego el archivo:

```bash
ip -br a show enp0s8
sudo grep addresses /etc/netplan/00-installer-config.yaml
```

La red dice `10.0.2.15`. **El archivo sigue diciendo `10.0.2.99`.** Ese es el error de Sofía: `try` regresó la red
que estaba funcionando, pero no tocó el archivo que tú escribiste antes de correrlo. La documentación de netplan dice
que la configuración se vuelve a leer al arrancar, y pide revisar el archivo antes de reiniciar. En esta máquina, el
siguiente reinicio o el siguiente `apply` leería el archivo con la `10.0.2.99` (no lo medimos reiniciando: es lo
que dicen la documentación y el archivo).

**Arréglalo tú:** abre el archivo, regresa la dirección a `10.0.2.15/24`, y vuelve a probar:

```bash
sudo nano /etc/netplan/00-installer-config.yaml
sudo netplan try
```

Esta vez la sesión sigue viva: presiona Enter. Revisa con `ip -br a` que quedó `10.0.2.15`.

**La regla que te llevas:** cuando `try` dice *Reverting.*, comprueba que la red de verdad regresó (`ip -br a`,
`ip route`) y recuerda que **el archivo no regresó**. Antes de hacer cualquier otra cosa, corrige el archivo o
regresa tu copia.

---

## Paso 6 · ¿`try`, `apply` o consola?

| | `netplan try` | `netplan apply` |
|---|---|---|
| Aplica el archivo | Sí | Sí |
| Pregunta si lo conservas | Sí, con cuenta regresiva (120 s si no dices otra cosa) | No |
| Si pierdes la conexión | Normalmente regresa la red sola; compruébalo | Te quedas sin red hasta que entres por la consola |
| Arregla el archivo si te equivocaste | **No** | No |
| Cuándo lo usas | Cada vez que cambias la red **desde SSH** | **Desde la consola**, para volver a aplicar un cambio ya probado o rescatar la red |

Y una trampa más: en la prueba, `netplan try` terminó con el mismo código de salida, `0`, cuando aceptamos y cuando
regresó. Ese número no te dice cuál de los dos pasó, así que la respuesta se la pides **a la máquina**: `ip -br a`,
`ip route` y `resolvectl dns`.

---

## Cómo se comprueba

| Objetivo | Lo que el `verifica` puede ver hoy | Lo que compruebas tú |
|---|---|---|
| 1.1 Leer la red | Tu `~/mi-red.txt` coincide con la máquina: interfaz, dirección y puerta | — |
| 1.2 Bajar y subir la interfaz | La interfaz está `UP`, con su dirección | Que la bajaste y la subiste desde la consola, y tus predicciones del paso 3 |
| 1.3 Netplan | La dirección es `10.0.2.15/24` y fija (`proto static`), la puerta es `10.0.2.2`, el DNS incluye `1.1.1.1` y `9.9.9.9`, y el servidor encuentra `ubuntu.com` | Que el archivo de netplan dice lo mismo (el `verifica` no lo puede leer) y lo que viste en el paso 5 |

El `verifica` mira **cómo está la red hoy**. No puede saber qué hiciste antes ni si el archivo de netplan aguantaría
un reinicio: eso lo dicen tus casillas de abajo.

**Córrelo con el `verifica`.** En la carpeta del curso (si la bajaste para la lección 00, actualízala con `git pull`
o vuelve a bajar el ZIP), en la terminal de **tu computadora**:

```bash
bash verifica 01 tu-usuario
```

No cambia tu configuración ni tus archivos, ni en tu computadora ni en la máquina virtual. Lo que sí hace es entrar
por SSH y buscar un nombre en el DNS, así que eso queda en las bitácoras de tu servidor, como cualquier entrada.
Revisa que la máquina esté encendida, con el cable conectado y con la instantánea `antes-de-red`. Luego entra **una
vez** por SSH (te pide tu contraseña) y lee la red sin `sudo`: el estado de tu interfaz, su dirección IPv4, la ruta
`default`, el DNS de tu interfaz, si `ubuntu.com` se resuelve, y tu `~/mi-red.txt`. Cada renglón dice qué midió.

> **[Windows]** Córrelo en *Git Bash*, como en la lección 00. Sin medir todavía en Windows.

Hay cosas que el `verifica` no puede ver, porque ya pasaron. Esas las marcas tú:

- [ ] Con la interfaz abajo, el reloj de SSH se detuvo y la consola siguió funcionando (paso 3).
- [ ] Viste `Reverting.` con la dirección equivocada, y después el archivo seguía con `10.0.2.99` (paso 5).
- [ ] Corregiste el archivo y `netplan try` terminó con `Configuration accepted.` (paso 5).

**Deja la máquina virtual como está**, con la dirección fija. La lección 02 empieza desde aquí.

### ¿No te corre?

| Ves | Causa probable | Qué haces |
|---|---|---|
| `Cannot find device "enp0s8"` | Tu interfaz tiene otro nombre | Míralo con `ip -br a` y usa el tuyo |
| `netplan generate` se queja de un renglón | Espacios mal alineados o un tabulador en el YAML | Alinea cada nivel con espacios, como en el ejemplo del paso 4 |
| `Permissions … are too open` | El archivo quedó legible para todos | `sudo chmod 600 /etc/netplan/00-installer-config.yaml` |
| Tu sesión de SSH no regresa después de `try` | El corte fue largo o la conexión se cerró | Enter, `~` y `.`; abre otra sesión. Si no entra, ve a la consola |
| SSH no entra y la consola dice otra dirección | Te quedó una dirección equivocada en el archivo y se aplicó | **La salida segura es la foto:** apaga y restaura `antes-de-red` (o `antes-del-error`) como en el paso 6 de la lección 00. Si prefieres arreglarlo a mano, desde la consola: corrige el archivo, `sudo netplan generate` y `sudo netplan apply`, y comprueba con `ip -br a` |
| Pusiste `10.0.2.15` fija, la consola dice `10.0.2.15` y SSH no entra | La regla del puerto 2222 de la lección 00 no lleva la dirección de la máquina. Con DHCP no hace falta; el manual de VirtualBox pide ponerla cuando la dirección es fija (en la Mac de la prueba funcionó sin ella) | Con la máquina apagada, en tu computadora: `VBoxManage modifyvm servidor --natpf1 delete guestssh` y luego `VBoxManage modifyvm servidor --natpf1 "guestssh,tcp,127.0.0.1,2222,10.0.2.15,22"`. Predícelo: cambia la red |
| Nada de lo anterior | — | Restaura `antes-de-red` como en el paso 6 de la lección 00 y empieza el paso 3 de nuevo |

---

## Tus ejercicios

1. **Lee una red que no es la tuya** (sin IA). Esta es la salida de `ip -br a` y `ip route` de un servidor
   inventado. Escribe su interfaz, su dirección, su puerta de enlace y si la dirección es fija o por DHCP.
   ```
   lo               UNKNOWN        127.0.0.1/8 ::1/128
   ens18            UP             10.20.30.40/24
   default via 10.20.30.1 dev ens18 proto static
   10.20.30.0/24 dev ens18 proto kernel scope link src 10.20.30.40
   ```
2. **Predice y comprueba** (sin IA). Desde la **consola**, baja tu interfaz. Antes de correr `resolvectl dns`,
   escribe qué crees que contesta. Córrelo, compara y vuelve a subir la interfaz.
3. **La puerta equivocada.** Toma una instantánea `antes-de-la-puerta`. En el archivo de netplan, cambia la puerta
   de enlace (`via`) de `10.0.2.2` a `10.0.2.9`, que no existe. Antes de correr `sudo netplan try --timeout 60`,
   escribe tu predicción para cuatro cosas: ¿se congela tu sesión de SSH?, ¿contesta `ping -c 1 10.0.2.2`?,
   ¿contesta `ping -c 1 1.1.1.1`?, ¿contesta `ping -c 1 ubuntu.com`? Mientras corre la cuenta regresiva, abre
   **otra** sesión de SSH y pruébalas. No presiones Enter: espera el `Reverting.` y **regresa el archivo a
   `10.0.2.2`** (ya sabes por qué).

**Repaso.** Para cada situación elige **una opción y escribe una razón de una oración**. Pasas si aciertas 4 de 5
y, en cada acierto, tu razón nombra lo que decide: si estás por SSH, si el cambio puede cortarte, si ya no tienes red
o si el archivo quedó mal.

1. Por SSH, vas a cambiar la dirección IP del servidor. a) `sudo netplan apply` b) `sudo netplan try` c) bajar la
   interfaz
2. `try` dijo *Reverting.* y esta noche el servidor se reinicia. a) nada: ya regresó b) corregir el archivo y probarlo
   con `try` c) `sudo netplan apply`
3. Ya probaste el cambio con `try` y lo aceptaste. a) `sudo netplan apply` por SSH, para confirmar b) leer la red con
   `ip -br a`, `ip route` y `resolvectl dns` c) reiniciar para ver si aguanta
4. Te equivocaste, el cambio se aplicó y ya no puedes entrar por SSH. a) esperar 120 segundos b) entrar por la
   consola o restaurar la foto c) volver a intentar SSH cada minuto
5. Vas a cambiar solo el DNS y estás entrando por SSH. a) `sudo netplan try` b) `sudo netplan apply`, porque el DNS
   no corta SSH c) editar el archivo y no aplicar nada

---

## Para cerrar

Sofía hizo bien en usar `try`: le salvó la noche del martes. Lo que le faltó fue una sola pregunta después del
*Reverting.*: «¿y el archivo?». Tú ya la hiciste en tu máquina, y viste la respuesta.

Lo que te llevas de aquí:

- La red se lee con cuatro preguntas: **`ip -br a`** (interfaces y direcciones), **`ip route`** (por dónde salgo),
  **`resolvectl dns`** (quién traduce nombres) y **`ping`** o **`curl`** (si llego de verdad).
- Una interfaz se baja y se sube **desde la consola**. Por SSH te cortas tú.
- La red se cambia **con `try` desde SSH**: si te quedas sin conexión, normalmente regresa sola. La consola y la
  instantánea siguen siendo tu salida si no regresa.
- `apply` no pregunta ni regresa nada: **desde la consola**.
- **`try` regresa la red, no el archivo.** Después de un *Reverting.*, corrige el archivo antes de cualquier otra
  cosa.
- Si funcionó o no, se lo preguntas **a la máquina** (`ip -br a`, `ip route`, `resolvectl dns`), no al código de
  salida del comando.

En la lección 02 le pones a tu servidor su nombre y su hora correctos, y ves por qué un reloj equivocado rompe
cosas que no parecen tener nada que ver con la hora.

---

## Compara tus respuestas

**Paso 3, predicciones.** Al bajar la interfaz, el reloj de SSH se detiene, porque SSH viaja por esa interfaz. Al
subirla, la dirección regresa en unos segundos (en la prueba, 6) y la sesión se recupera, porque el corte fue corto y
la dirección no cambió.

**Paso 4, predicción.** Si no presionas nada, a los 120 segundos la red regresa a como estaba. Si presionas Enter,
la configuración nueva se queda.

**Paso 5, predicciones.** La sesión se congela, porque la dirección a la que llega tu SSH dejó de existir. A los 30
segundos la red regresa a `10.0.2.15` y la sesión despierta. El archivo **sigue diciendo `10.0.2.99`**.

**Ejercicio 1.** Interfaz `ens18`, dirección `10.20.30.40/24`, puerta `10.20.30.1`, fija (`proto static`).

**Ejercicio 2.** En la prueba, `resolvectl dns` **siguió mostrando `1.1.1.1` y `9.9.9.9`**: están escritos en tu
configuración y no se borraron porque la interfaz estuviera abajo. Si a ti te sale distinto, anótalo y explícalo con
lo que dice `ip -br a` en ese momento. Pero no puedes llegar a ellos: sin
interfaz no hay ruta. Saber quién es tu DNS no es poder hablarle.

**Ejercicio 3.** Así salió en la prueba (puede variar en otra máquina; lo que vale es que tu predicción la
escribiste antes). La sesión **no** se congela: tu SSH llega desde VirtualBox, que está dentro
de la misma red `10.0.2.0/24`, y para eso no hace falta la puerta. `ping -c 1 10.0.2.2` contesta, por la misma
razón. `ping -c 1 1.1.1.1` no contesta (`100% packet loss`): está fuera de tu red y la puerta no existe. Y `ping -c 1
ubuntu.com` falla antes de mandar nada (`Temporary failure in name resolution`): tus DNS también están fuera.
**Que SSH funcione no prueba que el servidor tenga salida.**

**Repaso.** 1, b: estás por SSH y el cambio te puede cortar; `try` regresa si no confirmas. 2, b: *Reverting.*
regresó la red pero no el archivo, y el reinicio leerá el archivo. 3, b: `try` ya dejó aplicada la configuración;
lo que falta es preguntarle a la máquina, no volver a levantar la red por SSH. 4, b: ya no tienes red, así que entras
por la puerta que no depende de ella; `try` no está corriendo, así que esperar no regresa nada. 5, a: aunque sea
solo el DNS, estás por SSH, y un cambio de red se prueba con la red de seguridad puesta.

---

## Fuentes de la lección

1. Netplan, «netplan-try»: aplica la configuración y la regresa sola si no la confirmas; plazo de 120 segundos. En
   «Known issues» pide comprobar que la red de verdad regresó y revisar el archivo antes de reiniciar.
   https://netplan.readthedocs.io/en/stable/netplan-try/
2. Netplan, «netplan-apply»: aplica la configuración actual al sistema en marcha.
   https://netplan.readthedocs.io/en/stable/netplan-apply/
3. Netplan, «netplan-generate»: convierte el YAML en la configuración del sistema, se corre «at boot» y lee
   `/lib/netplan`, `/etc/netplan` y `/run/netplan`.
   https://netplan.readthedocs.io/en/stable/netplan-generate/
4. Netplan, «YAML configuration» (`addresses`, `routes`, `nameservers`, `dhcp4`, `match`, `set-name`).
   https://netplan.readthedocs.io/en/stable/netplan-yaml/
5. Netplan, guías de uso: dirección estática y DNS. https://netplan.readthedocs.io/en/stable/examples/
6. Ubuntu Server, «Configuring networks»: identificar interfaces con `ip`, direcciones, puerta y DNS.
   https://documentation.ubuntu.com/server/explanation/networking/configuring-networks/
7. Ubuntu, página de manual de `ip(8)` en 26.04 (opción `-br`, «Print only basic information in a tabular format»).
   https://manpages.ubuntu.com/manpages/resolute/en/man8/ip.8.html
8. Ubuntu, página de manual de `ip-link(8)` en 26.04 (`ip link set DEVICE up|down`).
   https://manpages.ubuntu.com/manpages/resolute/en/man8/ip-link.8.html
9. Ubuntu, página de manual de `resolvectl(1)` en 26.04 («Shows the global and per-link DNS settings currently in
   effect»). https://manpages.ubuntu.com/manpages/resolute/en/man1/resolvectl.1.html
10. Oracle, *VirtualBox User Manual*, «Networking details»: con NAT y un solo adaptador, la máquina recibe
    `10.0.2.15`, la puerta `10.0.2.2` y el DNS `10.0.2.3`; con dirección fija, la regla de reenvío debe llevar la
    dirección de la máquina. https://www.virtualbox.org/manual/topics/networkingdetails.html

Medición propia: cada salida citada se midió el 2 de diciembre de 2026 en la máquina virtual de la lección 00
(Mac con Apple silicon, VirtualBox 7.2.22, Ubuntu 26.04.1 arm64, netplan.io 1.2, systemd 259). Entre lo medido: la
interfaz abajo sin dirección y la sesión congelada 15 segundos que se recuperó; la interfaz de vuelta a los 6
segundos; `netplan try` con dirección equivocada que regresó a los 28 segundos y dejó el archivo con la dirección
equivocada; el código de salida `0` de `try` tanto al aceptar como al regresar; y el DNS de la Mac de la prueba
(el de la red donde estaba la Mac) distinto del que dice el manual.

Reglas del curso, sin fuente externa:

- «Una interfaz se baja desde la consola»: existe porque por SSH cortas la conexión por la que la ibas a subir.
- «Después de un *Reverting.*, corrige el archivo antes de cualquier otra cosa»: sale de la medición del paso 5; la
  documentación de `try` dice que regresa la configuración, y lo que medimos es que el archivo que ya habías escrito
  no cambia.

---

## Qué hace Hábil

En Hábil operamos y modernizamos la infraestructura donde corren sistemas que no pueden fallar: servidores, redes,
respaldos y despliegues. Cada cambio de red en producción lo hacemos como en esta lección: leído antes, probado con
red de seguridad y comprobado en la máquina, no en el mensaje del comando. Si tu equipo tiene servidores que nadie se
atreve a tocar, platiquemos: la primera conversación es sin costo. https://www.habil.mx/es/
