# Lección 00 — Tu servidor de práctica

**Por Dorian Chávez, fundador de Hábil y arquitecto de integración.**

**Antes de leer, cinco palabras.** Una línea cada una; las demás llegan en el paso donde se usan.

- **Servidor:** una computadora que existe para darle servicio a otras. Casi nunca tiene pantalla ni teclado: se
  le entra desde otra máquina.
- **Máquina virtual:** una computadora completa que vive dentro de un programa en tu computadora. Tiene su propio
  disco, su propia memoria y su propio sistema operativo, y si la rompes, la tiras y haces otra.
- **SSH:** la forma normal de entrar a un servidor desde otra computadora. Viaja por la red.
- **Consola:** la pantalla de la propia máquina virtual. No usa la red; es como estar sentado frente al servidor.
- **Instantánea:** una foto de la máquina virtual completa en un momento dado. Si después algo sale mal, regresas
  a la foto y es como si no hubiera pasado nada.

**Qué te llevas:** una máquina virtual con Ubuntu Server 26.04 que es tuya y de nadie más; sabes entrar a ella por
SSH y por la consola, y sabes tomar una instantánea y regresar a ella. Con eso puedes equivocarte en las trece
lecciones que siguen sin miedo a perder nada.

**Idea nueva de esta lección (la única que se evalúa):** un servidor no tiene pantalla: se crea, se apaga y se le
entra desde otra máquina. En este curso tienes **dos puertas**: SSH, que depende de la red, y la consola, que no.

**En qué orden va:** descargas lo necesario (paso 1), creas la máquina virtual (paso 2), instalas Ubuntu Server
(paso 3), entras por SSH (paso 4), cortas la red y entras por la consola (paso 5), tomas una instantánea y regresas
a ella (paso 6), y decides cuándo usar cada puerta (paso 7).

---

## La escena

*Escenario inventado.*

Viernes, 23:40. Diego lleva tres semanas a cargo del servidor de una tienda en línea. Le piden una cosa sencilla:
«cierra todos los puertos menos los de la página». Entra por SSH, escribe la regla del firewall, la activa y
presiona Enter.

La terminal se queda quieta. El cursor parpadea. Escribe otra cosa y no pasa nada.

Diego acaba de cerrar todos los puertos. **Incluido el 22, por el que él mismo estaba entrando.** El servidor sigue
vivo, la página sigue atendiendo clientes, y nadie puede entrar a arreglarlo. El servidor está en un centro de datos
a 400 kilómetros, y el proveedor abre su consola de emergencia hasta el lunes.

Diego no escribió mal el comando: hizo exactamente lo que el comando decía. Lo que le faltó fue **una segunda
puerta**, una que no dependiera de la red que estaba a punto de cerrar, y una foto del servidor de antes del cambio
para volver a ella.

En esta lección construyes las dos antes de tocar nada importante. En la lección 08 vas a cerrar puertos de verdad,
y si algo no sale a la primera, vas a poder volver en minutos a una foto conocida.

---

## Antes de empezar

**Qué necesitas:**

- Una computadora con **8 GB de memoria o más** y **unos 30 GB libres** en disco. Es una estimación del curso, no
  un mínimo medido: la máquina virtual usa 2 GB de memoria y crece hasta 20 GB de disco, la imagen de instalación
  pesa casi 3 GB, y cada instantánea ocupa espacio aparte.
- Conexión a internet para las dos descargas.
- Permiso para instalar programas en tu computadora. Si es de tu trabajo o de tu escuela, pregunta antes.

**Con qué la vamos a crear: VirtualBox 7.2.** Es gratuito, es software libre y existe para Mac, Linux y Windows con
la misma interfaz, así que la lección es una sola para los tres (las diferencias van marcadas). Tiene las tres cosas que
este curso necesita: consola que no depende de la red, instantáneas y la posibilidad de agregar un segundo disco (lo
usas en la lección 09). Revisamos otras cuatro herramientas antes de elegir; al final de la lección está por qué no las
usamos.

**Por qué una máquina virtual y no un contenedor:** lo que aprendes en este curso —la red de la máquina, el reloj,
el disco, los servicios que arrancan solos, el firewall— es justo lo que un contenedor le pide prestado a la
computadora donde corre. En un contenedor no lo podrías practicar.

**Qué tan probado está cada camino.** Cada paso se sigue en una máquina real antes de publicar el curso. Hoy va así:

| Tu computadora | Estado de esta lección |
|---|---|
| Mac con Apple silicon (M1 en adelante) | ✅ **Medido** el 21-nov-2026, una corrida, en una Mac de 32 GB con VirtualBox 7.2.22 y la imagen arm64: instalación, SSH, consola e instantánea. La máquina virtual se creó con comandos (`VBoxManage`), no con la ventana **Nueva**: los nombres de los campos del paso 2 se cotejan antes de publicar |
| Linux en una PC normal (Ubuntu, Mint y similares) | ⏳ **Sin medir todavía**: se mide antes de publicar el curso |
| Windows 11 | ⏳ **Sin medir todavía** |

Donde un paso cambie según tu computadora, la lección te lo dice con una etiqueta: **[Mac]**, **[Linux]** o
**[Windows]**.

**Cómo entra la IA aquí.** Primero predices, haces y lees la pantalla: el mensaje exacto es la primera evidencia.
Si algo no coincide, puedes pedirle a una IA que te ayude a **interpretar** el mensaje, pero no pegues comandos que
cambien la red o SSH: esos se escriben a mano y se predicen. Los ejercicios marcados «sin IA» se hacen sin ella.

**Regla del curso, desde hoy:** todo comando que cambia la red, el acceso SSH o los permisos, o que borra algo,
**se escribe a mano y se predice antes de darle Enter.** Predecir es escribir, en una línea, qué crees que va a
pasar. En esta lección hay cinco acciones así (cortar la red, volver a conectarla, instalar el servidor de SSH si
hiciera falta, restaurar una instantánea y el reenvío del puerto); las reconoces porque llevan el letrero **Predice**.

**Cuánto tiempo:** unos 75 minutos la primera vez, casi todo esperando descargas (estimado; lo ajustamos con la
primera generación de alumnos).

---

## Paso 1 · Descarga VirtualBox y Ubuntu Server

**VirtualBox.** Entra a la página de descargas, https://www.virtualbox.org/wiki/Downloads , y baja el paquete de
la versión 7.2 para tu sistema. No necesitas el *Extension Pack*: es otra licencia y este curso no lo usa.

- **[Mac]** El paquete para «macOS / Apple Silicon hosts».
- **[Linux]** El paquete de tu distribución, de la lista «Linux distributions».
- **[Windows]** El paquete «Windows hosts».

Instálalo como cualquier programa.

**Ubuntu Server 26.04 LTS.** Es la versión de soporte largo que salió el 23 de abril de 2026; tiene actualizaciones
de seguridad estándar hasta mayo de 2031. La imagen de instalación cambia según el tipo de procesador de tu
computadora:

| Tu computadora | Imagen | Dónde |
|---|---|---|
| **[Mac]** Apple silicon (arm64) | `ubuntu-26.04.1-live-server-arm64.iso` | https://cdimage.ubuntu.com/ubuntu/releases/26.04/release/ |
| **[Linux]** y **[Windows]** en PC (x86_64) | `ubuntu-26.04.1-live-server-amd64.iso` | https://releases.ubuntu.com/26.04/ |

⚠️ La de Mac **no** está en `releases.ubuntu.com`; está en `cdimage.ubuntu.com`. Si bajas la de PC en una Mac con
Apple silicon, la máquina virtual no arranca: en esas Mac, VirtualBox solo corre sistemas hechos para procesadores
Arm.

**Comprueba que la descarga llegó completa.** En la misma página está el archivo `SHA256SUMS`, con la «huella» de
cada imagen. Saca la huella de la tuya y compárala:

```bash
shasum -a 256 ubuntu-26.04.1-live-server-arm64.iso     # [Mac]
sha256sum ubuntu-26.04.1-live-server-amd64.iso         # [Linux]
```

```powershell
Get-FileHash ubuntu-26.04.1-live-server-amd64.iso      # [Windows], en PowerShell
```

Las dos huellas tienen que ser **idénticas, letra por letra**. Si una sola cambia, la descarga se cortó o se
corrompió: bórrala y vuelve a bajarla. Instalar desde una imagen dañada da errores raros a media instalación, y una
descarga incompleta es de las primeras causas que conviene descartar.

---

## Paso 2 · Crea la máquina virtual

Abre VirtualBox y presiona **Nueva** (*New*). Llénalo así. Ojo: esta pantalla se midió solo en la Mac y por
comandos; si en tu sistema un nombre no coincide, no adivines: busca el campo que hace lo mismo y, ante la duda,
deja el valor que trae.

| Campo | Qué pones | Por qué |
|---|---|---|
| Nombre | `servidor` | Lo vas a escribir en los comandos; corto y sin espacios |
| Imagen ISO | La que bajaste en el paso 1 | Es el «disco de instalación» |
| Tipo y versión | Linux, Ubuntu de 64 bits (**[Mac]** «Ubuntu (ARM 64-bit)») | VirtualBox ajusta lo demás según esto |
| Instalación desatendida (*Install OS Using Unattended Installation*) | **Desmarcada** (o «Omitir» marcado, según cómo aparezca) | Vas a recorrer el instalador tú; así lo entiendes (**[Mac]** en Arm no existe la desatendida y la opción puede no aparecer) |
| Memoria | **2048 MB** | Suficiente para todo el curso |
| Procesadores | **2** | |
| EFI | **Activado** | Es la configuración medida en la Mac y la que usa el curso |
| Disco duro | **Nuevo, 20 GB** | Crece conforme lo usas; no aparta los 20 GB desde el principio |

Presiona **Terminar**. Todavía no la arranques. En su configuración, **Red → Adaptador 1** tiene que decir **NAT**
(es lo que trae); no elijas *Adaptador puente*, que la pondría en la red de tu casa u oficina.

**Abre la segunda puerta antes de necesitarla: el reenvío de puerto para SSH.** Tu máquina virtual va a estar en
una red privada que VirtualBox arma para ella (se llama NAT). Desde tu computadora no se ve, a menos que le digas a
VirtualBox: «lo que llegue al puerto 2222 de mi computadora, mándalo al puerto 22 de la máquina virtual». El 22 es
el puerto de SSH.

Con la máquina virtual **apagada**, en la terminal de tu computadora (en **[Windows]**, PowerShell):

```bash
VBoxManage modifyvm servidor --natpf1 "guestssh,tcp,127.0.0.1,2222,,22"
```

> 📝 **Predice.** Este comando cambia la red: escríbelo a mano. Antes de darle Enter, escribe en una línea a qué
> dirección y a qué puerto te vas a conectar después para entrar por SSH. La respuesta está en el paso 4.

`127.0.0.1` quiere decir «solo desde esta misma computadora». Así, nadie más en tu red puede tocar la puerta de tu
servidor de práctica.

> **[Mac]** Si la terminal contesta `command not found: VBoxManage`, VirtualBox sí está instalado: usa la ruta
> completa, `/Applications/VirtualBox.app/Contents/MacOS/VBoxManage`, en lugar de `VBoxManage` (medido el
> 21-nov-2026 en la Mac de la prueba).

> **[Windows]** Si `VBoxManage` «no se reconoce como comando», está instalado pero no en la ruta. Búscalo en la
> carpeta donde se instaló VirtualBox (sin medir todavía en Windows).

---

## Paso 3 · Instala Ubuntu Server

Selecciona `servidor` y presiona **Iniciar**. Se abre una ventana: esa ventana **es la consola** de tu máquina
virtual. En unos 20 segundos aparece el instalador. Aquí no hay ratón: te mueves con las flechas, **Tab** para
cambiar de campo, la **barra espaciadora** para marcar y **Enter** para aceptar.

La mayoría de las pantallas se aceptan como vienen. Estas cuatro no:

**1. Idioma.** Elige Español. Vas a notar que **varias pantallas siguen en inglés** (red, proxy, espejo, disco,
Ubuntu Pro y *snaps*). No es un error tuyo: así viene el instalador.

**2. Teclado: el de tu teclado físico, no el de tu idioma.** Si tu teclado es el de México, elige **Latin
American**. Si eliges otro, el instalador no se queja, pero los símbolos salen cambiados: cuando lo medimos, la
`;` salió como `ñ` y el `-` salió como `'`. Vas a escribir muchos símbolos en este curso.

**3. Tu usuario.** Pon tu nombre, un nombre para el servidor (`servidor` está bien), tu usuario (en minúsculas y
sin acentos, por ejemplo `alumna`) y una contraseña que recuerdes. Es una máquina de práctica que solo se ve desde
tu computadora, pero la contraseña igual es tuya: no la reuses de otra cuenta.

**4. La que más se olvida: «Instalar servidor OpenSSH».** En la pantalla de SSH, la casilla viene **apagada**.
Bájate a ella y márcala con la **barra espaciadora**; tiene que verse `[X]`. Si no la marcas, no hay servidor de SSH
y el paso 4 no funciona.

En la pantalla de *snaps* destacados no marques ninguno.

La instalación tarda **unos 4 minutos**. Cuando diga *Reboot now*, presiónalo. Si se queja de que no puede sacar el
disco de instalación, quítalo desde el menú de la ventana (Dispositivos → Unidades ópticas) y presiona Enter.

En **alrededor de un minuto** aparece la pantalla de entrada:

```
servidor login:
```

Escribe tu usuario y tu contraseña (la contraseña no se ve mientras la escribes; es normal). Ya estás dentro **por
la consola**.

> **[Búlgaro]** El instalador no trae búlgaro en su lista de idiomas. Elige English; todo lo demás es igual.

> **[Linux]** Si tu computadora tiene **arranque seguro** (*Secure Boot*) activado, puede pasar que VirtualBox se
> instale pero ninguna máquina virtual arranque, porque el sistema no deja cargar una pieza de VirtualBox que no
> reconoce. Cómo resolverlo se está midiendo; esta nota se completa antes de publicar el curso.

---

## Paso 4 · Entra por SSH

Ahora entra igual que se entra a un servidor de verdad: desde otra máquina, por la red. Deja la ventana de la
consola abierta y, en la terminal de **tu computadora**, escribe:

```bash
ssh -p 2222 alumna@127.0.0.1
```

Cambia `alumna` por tu usuario. `-p 2222` es el puerto que abriste en el paso 2; VirtualBox lo manda al 22 de la
máquina virtual.

La primera vez te pregunta si confías en la huella del servidor. Escribe `yes` solo si el comando dice `127.0.0.1`
y el puerto `2222`, y acabas de crear esta máquina virtual. Luego, tu contraseña. Si algún día aparece un aviso de
que la huella **cambió**, escribe `no` y ve a «¿No te corre?».

Ya dentro, pregúntale quién es:

```bash
cat /etc/os-release
```

Tiene que decir `Ubuntu 26.04.1 LTS`. Compara con tu predicción del paso 2: entraste a `127.0.0.1`, puerto `2222`.

Mira también la memoria:

```bash
free -m
```

Le diste 2048 MB. En la Mac de la prueba, el total dijo **1498**; anota el tuyo, puede variar. Que el total sea
menor que lo que le diste es normal, y en la lección 09 ves cómo se lee esta tabla.

**Si no entra:**

| Lo que ves | Lo más probable |
|---|---|
| `Connection refused` | No marcaste OpenSSH en el paso 3, o la máquina virtual todavía está arrancando |
| `Connection timed out` | Falta el reenvío del paso 2 (se pone con la máquina virtual apagada) |
| `Permission denied` | Usuario o contraseña; recuerda que el usuario va en minúsculas |

Si no marcaste OpenSSH: entra por la consola y escribe a mano `sudo apt install openssh-server`.

> 📝 **Predice.** Este comando cambia el acceso por SSH. Escribe qué crees que instala y desde dónde vas a poder
> entrar después. (Instala el servidor de SSH dentro de tu máquina virtual; tú sigues entrando solo por
> `127.0.0.1`, puerto `2222`.) Después, vuelve a probar solo `ssh -p 2222 tu-usuario@127.0.0.1`.

---

## Paso 5 · Corta la red y entra por la consola

Ahora vas a hacer, a propósito y sin riesgo, lo que le pasó a Diego: dejar al servidor sin red. Así vas a saber,
con tus propios ojos, cuál puerta se cierra y cuál no.

Antes de cortar, prepara el lugar: deja abierta tu sesión de SSH del paso 4 y abre **otra terminal en tu
computadora** (otra ventana o pestaña). En esa segunda terminal, no dentro de SSH, desconecta el cable de red virtual:

```bash
VBoxManage controlvm servidor setlinkstate1 off
```

> 📝 **Predice.** Este comando cambia la red: escríbelo a mano. Escribe dos líneas: qué le pasa a tu sesión de
> SSH, y qué le pasa a la ventana de la consola.

Ahora prueba las dos puertas:

1. **SSH.** En la segunda terminal intenta una sesión nueva, con un límite de cinco segundos para no quedarte
   esperando:
   ```bash
   ssh -o ConnectTimeout=5 -p 2222 alumna@127.0.0.1
   ```
   **No conecta.** La primera ventana, la que ya tenías abierta, deja de responder: no la cierres todavía.
2. **Consola.** Ve a la ventana de la máquina virtual. Si ves tu indicador, ya estás dentro desde el paso 3; si ves
   `servidor login:`, escribe tu usuario y tu contraseña. **Entras sin problema.**

Desde la consola, mira la red:

```bash
ip a
```

Busca tu interfaz de red (la que no se llama `lo`). Va a decir `NO-CARRIER` y `DOWN`: no hay cable. El servidor
sigue vivo, tú sigues dentro, y la red no existe. **Esa es tu salida de emergencia.**

Vuelve a conectar el cable, desde la segunda terminal de tu computadora:

```bash
VBoxManage controlvm servidor setlinkstate1 on
```

> 📝 **Predice.** También cambia la red: escríbelo a mano. ¿Qué crees que pasa con la sesión congelada, y con una
> nueva?

Espera unos segundos y comprueba que SSH vuelve a entrar. Si la sesión congelada no se recupera, ciérrala con
**Enter**, luego `~` y luego `.` (en ese orden), y abre una nueva.

> **[Mac]** La consola de la ventana es la única que hay: en máquinas virtuales Arm, VirtualBox no ofrece puerto
> serial. Para este curso no hace falta otra.

---

## Paso 6 · Toma una foto y regresa a ella

Una instantánea guarda el disco, la memoria y el estado completo de la máquina virtual. VirtualBox no te limita
cuántas tomes, pero cada una ocupa espacio en disco.

**Toma la foto** con la máquina virtual encendida (tarda unos segundos):

```bash
VBoxManage snapshot servidor take limpia --description "Recién instalado, antes de tocar nada"
```

**Rompe algo a propósito.** Entra por SSH y crea un archivo de prueba:

```bash
echo "esto no debería sobrevivir" > ~/prueba.txt
ls ~
```

`prueba.txt` está ahí.

**Regresa a la foto.** Restaurar descarta **todo** lo que cambió desde que tomaste `limpia`: no solo
`prueba.txt`. Si quisieras conservar el estado de ahora, tomarías antes otra instantánea (por ejemplo,
`antes-de-restaurar`). Aquí no hace falta: lo que hay es desechable.

> 📝 **Predice.** Restaurar borra cambios: escribe los comandos a mano. Antes, escribe qué archivo se va a perder y
> confirma que `limpia` es la foto que quieres.

Este es el procedimiento que se midió: cierra tu sesión de SSH (`exit`), apaga la máquina virtual, restaura y
vuelve a arrancar.

```bash
VBoxManage controlvm servidor poweroff
VBoxManage snapshot servidor restore limpia
VBoxManage startvm servidor --type gui
```

`poweroff` es como desconectar la corriente: lo que no se había escrito en el disco se pierde. En esta máquina de
práctica, que vas a restaurar de todos modos, no importa. Un servidor de verdad nunca se apaga así: se apaga desde
adentro, y eso lo ves en la lección 05.

Como tomaste `limpia` con la máquina encendida, la foto guardó también su memoria. Al arrancar, la máquina virtual
**sigue desde el momento de la foto**, con la sesión que tenía abierta en la consola: puede que no veas la pantalla
de entrada, sino tu indicador. Ahí mismo, o entrando por SSH, busca el archivo:

```bash
ls ~
```

`prueba.txt` ya no existe. Nunca pasó.

También lo puedes hacer desde la ventana de VirtualBox, en la pestaña **Instantáneas** (*Snapshots*): **Tomar** y
**Restaurar**. Los comandos te sirven para hacerlo igual de rápido cuando tengas prisa.

**La regla para el resto del curso:** antes de tocar la red, SSH, el firewall o los permisos, **toma una
instantánea con un nombre que diga qué vas a hacer** (`antes-de-firewall`, `antes-de-netplan`). Si algo sale mal,
regresas a una foto conocida en minutos, en lugar de reconstruir el servidor.

---

## Paso 7 · ¿SSH o consola?

Ya conoces las dos puertas. No son intercambiables:

| | SSH | Consola |
|---|---|---|
| Depende de la red | Sí | No |
| Para qué es | El trabajo de todos los días | Las emergencias y lo que corta la red |
| Copiar y pegar, varias ventanas | Sí, desde tu terminal | Limitado |
| Funciona si te equivocas con el firewall | No | Sí |
| En un servidor de verdad | Siempre está | La da el proveedor, a veces tarde o con costo |

**Trabajas por SSH. La consola es la puerta que mantienes en reserva** para cuando SSH se cierra.

Y una costumbre que vas a usar en la lección 07: cuando cambies algo de SSH, **deja abierta una sesión que ya
funciona** y prueba el cambio desde una segunda. Si la segunda no entra, la primera sigue ahí para deshacerlo.

---

## Cómo se comprueba

| Objetivo | Lo que tiene que pasar |
|---|---|
| 0.1 Crear y entrar por SSH | `ssh -p 2222 tu-usuario@127.0.0.1` entra, y `cat /etc/os-release` dice Ubuntu 26.04 |
| 0.2 Consola e instantánea | Con la red cortada entras por la consola; la instantánea `limpia` existe, y al restaurarla `prueba.txt` desaparece |
| 0.3 SSH o consola | El repaso de abajo: 4 de 5 |

**Córrelo con el `verifica`.** Revisa todo esto desde tu computadora, sin entrar a la consola. Está en la carpeta
del curso: si todavía no la tienes, bájala con `git clone https://github.com/HabilMX/curso-sysadmin-linux.git` o,
sin git, desde esa misma página con **Code → Download ZIP** (al descomprimirlo, la carpeta se llama
`curso-sysadmin-linux-main`). Entra a la carpeta con `cd` y, en la terminal de **tu
computadora** (no dentro de la máquina virtual), corre:

```bash
bash verifica 00 tu-usuario
```

Cambia `tu-usuario` por el que creaste en el paso 3. El `verifica` solo lee: no crea, no borra y no cambia nada.
Revisa que VirtualBox y la máquina virtual `servidor` existan, que el adaptador esté en NAT con el reenvío de
`127.0.0.1:2222` al 22, que la máquina esté encendida y con el cable de red conectado, y que exista la instantánea
`limpia`. Al final entra **una vez** por SSH (te pide tu contraseña) para ver que sea Ubuntu 26.04 y que `prueba.txt`
ya no exista. Para no escribir nada en tu computadora, solo entra si tu computadora ya conoce la huella del servidor, la que
aceptaste con `yes` en el paso 4. Cada renglón dice qué midió, y si algo sale en rojo, qué paso repetir.

El `verifica` revisa los objetivos 0.1 y 0.2. El repaso (0.3) y tus predicciones los compruebas tú, con «Compara tus
respuestas».

> **[Windows]** Córrelo en *Git Bash*, que se instala junto con Git para Windows. Sin medir todavía en Windows.

Hay dos cosas que el `verifica` no puede ver, porque ya pasaron: esas las marcas tú.

- [ ] Con `setlinkstate1 off`, SSH no conectó y la consola sí (paso 5).
- [ ] Creaste `prueba.txt` antes de restaurar `limpia`, y después ya no estaba (paso 6).

**Deja la máquina virtual como está.** La lección 01 empieza desde aquí.

### ¿No te corre?

| Ves | Causa probable | Qué haces |
|---|---|---|
| `VBoxManage: command not found` | **[Mac]** El instalador no lo deja en la ruta de comandos (medido) | Usa la ruta completa: `/Applications/VirtualBox.app/Contents/MacOS/VBoxManage` |
| `Connection timed out` o `Connection refused` al entrar por SSH | La máquina virtual está apagada, falta el reenvío del paso 2, o no se instaló OpenSSH | Mira la ventana de la máquina virtual; repite el paso 2; si falta OpenSSH, el rescate del paso 4 |
| `REMOTE HOST IDENTIFICATION HAS CHANGED` | La huella del servidor cambió: pasa si recreaste la máquina virtual | Escribe `no`. Confirma en la consola que es tu máquina recién recreada, y solo entonces borra esa entrada con `ssh-keygen -R "[127.0.0.1]:2222"` |
| La consola no pide usuario | La sesión de la consola ya estaba abierta (también después de restaurar) | Ya estás dentro: escribe tu comando |

---

## Tus ejercicios

1. **Una foto antes del cambio** (sin IA). Toma una instantánea llamada `antes-del-ejercicio`. Crea tres archivos
   con los nombres que quieras. Regresa a `antes-del-ejercicio` y comprueba que los tres desaparecieron. Escribe en
   una línea qué se pierde al restaurar, además de los tres archivos.
2. **Predice y comprueba** (sin IA). Con la red cortada (`setlinkstate1 off`), escribe primero qué crees que
   contesta `ping -c 3 ubuntu.com` desde la consola. Córrelo y compara. Vuelve a conectar la red.
3. **Lo que tu máquina virtual sabe de sí misma.** Por SSH, corre `hostname`, `whoami`, `uptime` y `df -h /`. Escribe
   qué contestó cada uno, en una línea, con tus palabras. No adivines: si un dato no lo entiendes, anótalo como
   pregunta; lo resuelves en las lecciones 02 y 09.

**Repaso.** Para cada situación escribe **SSH o consola, y una razón de una oración**. Pasas si aciertas 4 de 5
y, en cada acierto, tu razón nombra lo que decide: si hay red, si necesitas copiar y pegar o varias ventanas, o si
es la puerta de emergencia.

1. Vas a instalar un paquete y quieres copiar el comando de esta lección.
2. Acabas de activar el firewall y tu sesión de SSH se congeló.
3. Cambiaste la dirección IP del servidor y ya no sabes cuál quedó.
4. Necesitas revisar diez archivos de configuración, uno por uno, en dos ventanas.
5. Desactivaste la entrada con contraseña y tu llave de SSH no funciona.

---

## Para cerrar

Diego no necesitaba escribir mejor los comandos; necesitaba una segunda puerta y una foto de antes. Tú ya tienes
las dos, y las construiste antes de necesitarlas: la salida de emergencia se prepara antes del cambio.

Lo que te llevas de aquí:

- Un servidor no tiene pantalla: se le entra por **SSH**, que depende de la red.
- La **consola** no depende de la red: en este curso es tu puerta de reserva. En un servidor real, comprueba qué
  consola de emergencia te da el proveedor.
- Antes de cambiar la red, SSH, el firewall o los permisos: **una instantánea con nombre**.
- Un comando que corta la red **se escribe a mano y se predice** antes de darle Enter.

En la lección 01 aprendes a leer, cortar y reconfigurar con seguridad la red que ya trae tu máquina virtual. Vas a
cortar una interfaz desde la consola, a propósito, y a predecir qué le pasa a tu sesión de SSH antes de hacerlo.

---

## Compara tus respuestas

**Paso 2, predicción.** Te conectas a `127.0.0.1`, puerto `2222`. VirtualBox lo manda al 22 de la máquina virtual.

**Paso 5, predicción.** La sesión de SSH se congela y una nueva no conecta, porque SSH viaja por la red. La consola
sigue funcionando, porque es la pantalla de la máquina virtual y no usa la red.

**Ejercicio 1.** Se pierde **todo** lo que cambió desde la foto: archivos, paquetes, configuración y la sesión que
tenías. Si quisieras conservar algo, tomarías antes otra instantánea.

**Ejercicio 2.** `ping` no llega: sin cable no hay salida. Según el momento, verás que no encuentra el nombre o que
la red no se alcanza. Las dos respuestas dicen lo mismo: no hay red.

**Repaso.** 1, SSH: la red funciona y necesitas copiar y pegar. 2, consola: SSH viaja por la red y el firewall
acaba de cerrarle el paso; la consola no depende de la red. 3, consola: sin saber la dirección no hay a dónde
conectarse por la red. 4, SSH: es trabajo de todos los días y necesitas varias ventanas. 5, consola: la puerta de
SSH ya no te deja pasar, así que entras por la de emergencia.

---

## Por qué VirtualBox y no otra herramienta

Antes de escribir esta lección revisamos cinco formas de crear la máquina virtual contra lo que el curso necesita:
que funcione igual en Mac, Linux y Windows, que tenga consola sin red, instantáneas y un segundo disco, que esté
mantenida y que sea gratuita y libre.

| Herramienta | Por qué no |
|---|---|
| **Multipass** | Muy fácil de usar, pero no permite agregar un segundo disco y no tiene consola: si cortas la red, no hay forma normal de entrar |
| **Lima** | Sin consola interactiva, sin soporte real en Windows, y en Mac sus instantáneas no funcionan con la opción que trae por defecto |
| **UTM** | Excelente, pero solo existe para Mac |
| **QEMU directo** | Cumple todo, pero el comando es distinto en cada sistema y no tiene interfaz: demasiado para empezar |

VirtualBox es la que elegimos: cumple los requisitos según su documentación y el camino en Mac ya se midió; Linux
y Windows se miden antes de publicar. El detalle está en el research de la lección.

---

## Fuentes de la lección

1. Canonical, «Canonical releases Ubuntu 26.04 LTS Resolute Raccoon», 23 de abril de 2026.
   https://ubuntu.com/blog/canonical-releases-ubuntu-26-04-lts-resolute-raccoon
2. Ubuntu, «Release cycle»: soporte estándar hasta mayo de 2031. https://ubuntu.com/about/release-cycle
3. Ubuntu, imágenes de Ubuntu Server 26.04 para PC (amd64): https://releases.ubuntu.com/26.04/ ; y para Arm
   (arm64): https://cdimage.ubuntu.com/ubuntu/releases/26.04/release/
4. Oracle, *Oracle VirtualBox User Manual* (versión 7.2): sistemas anfitriones, máquinas virtuales Arm («Virtual
   machines must use an Arm-based guest operating system»), sin instalación desatendida ni puerto serial en Arm,
   reenvío de puertos NAT, instantáneas («imposes no limits on the number of snapshots») y `VBoxManage`.
   https://www.virtualbox.org/manual/UserManual.html
5. VirtualBox, «Changelog»: versión 7.2.22, 20 de octubre de 2026. https://www.virtualbox.org/wiki/Changelog
6. VirtualBox, «Licensing FAQ»: el paquete base es GPL versión 3. https://www.virtualbox.org/wiki/Licensing_FAQ
7. Multipass, documentación: el disco solo crece («The disk size can only be increased»), sin segundo disco.
   https://documentation.ubuntu.com/multipass/latest/
8. Lima, FAQ: «You have to use limactl shell <INSTANCE> (or lima) instead of the video console».
   https://lima-vm.io/docs/faq/

Medición propia: la lección se siguió completa en una Mac con Apple silicon el 21 de noviembre de 2026, con
VirtualBox 7.2.22 y `ubuntu-26.04.1-live-server-arm64.iso`. Los tiempos (instalador en ~20 s, instalación de ~4 min,
primer arranque en ~1 min), los tropiezos del instalador y el resultado de cada paso salen de esa medición.

Reglas del curso, sin fuente externa:

- «Todo comando que cambia la red, el acceso SSH o los permisos, o que borra algo, se escribe a mano y se predice»:
  existe porque un comando copiado sin entenderlo es el que tumba un servidor.
- «Antes de un cambio riesgoso, una instantánea con nombre»: existe para que equivocarte cueste minutos y no días.

---

## Qué hace Hábil

En Hábil operamos y modernizamos la infraestructura donde corren sistemas que no pueden fallar: servidores,
redes, respaldos y despliegues, con la misma disciplina de esta lección —una salida de emergencia antes de cada
cambio— aplicada a producción. Si tu equipo tiene servidores que nadie se atreve a tocar, platiquemos: la primera
conversación es sin costo. https://www.habil.mx/es/
