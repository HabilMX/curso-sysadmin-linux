#!/usr/bin/env bash
# probar-verifica.sh — comprueba que bash verifica 00 y 01 dicen verde cuando todo está bien
# y rojo en cada cosa que puede faltar. No necesita VirtualBox: pone un VBoxManage y
# un ssh de mentira al frente de la ruta de comandos, y un servidor que saluda como
# SSH en un puerto libre. Si un caso que debe salir rojo sale verde, la prueba falla:
# un verifica que nunca dice rojo no revisa nada.
#
# Uso:  ./probar-verifica.sh      → sale 0 si todos los casos dan lo esperado
set -uo pipefail
cd "$(dirname "$0")"

tmp=$(mktemp -d)
trap 'kill "${servidor_pid:-0}" 2>/dev/null; rm -rf "${tmp}"' EXIT
mkdir -p "${tmp}/bin"

# Un puerto libre y un servidor que saluda como SSH en él.
puerto=$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1]); s.close()')
python3 - "${puerto}" <<'PY' &
import socket, sys
s = socket.socket(); s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
s.bind(("127.0.0.1", int(sys.argv[1]))); s.listen(16)
while True:
    c, _ = s.accept(); c.sendall(b"SSH-2.0-OpenSSH_prueba\r\n"); c.close()
PY
servidor_pid=$!; disown "${servidor_pid}" 2>/dev/null
sleep 1

# El VBoxManage de mentira contesta lo que diga ${tmp}/info (o falla si no existe).
cat > "${tmp}/bin/VBoxManage" <<EOF
#!/usr/bin/env bash
[ -f "${tmp}/info" ] || exit 1
cat "${tmp}/info"
EOF
# El ssh de mentira contesta lo que diga ${tmp}/adentro (o falla si no existe).
cat > "${tmp}/bin/ssh" <<EOF
#!/usr/bin/env bash
[ -f "${tmp}/adentro" ] || exit 255
cat "${tmp}/adentro"
EOF
# El ssh-keygen de mentira dice que la huella ya se conoce, salvo si existe ${tmp}/desconocido.
cat > "${tmp}/bin/ssh-keygen" <<EOF
#!/usr/bin/env bash
[ -f "${tmp}/desconocido" ] && exit 1
exit 0
EOF
chmod +x "${tmp}/bin/VBoxManage" "${tmp}/bin/ssh" "${tmp}/bin/ssh-keygen"

# Un puerto donde no escucha nadie: se abre y se cierra antes de usarlo.
cerrado=$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1",0)); print(s.getsockname()[1]); s.close()')

bueno_info='name="servidor"
VMState="running"
nic1="nat"
cableconnected1="on"
Forwarding(0)="guestssh,tcp,127.0.0.1,2222,,22"
SnapshotName="limpia"
SnapshotUUID="1"
CurrentSnapshotName="limpia"'
bueno_adentro='SISTEMA ubuntu 26.04
PRUEBA-NO'

fallas=0; casos=0
caso() {  # caso «nombre» rc-esperado «texto que debe aparecer» info adentro
  local nombre="$1" esperado="$2" texto="$3" salida rc
  local puerto_caso="${PUERTO_CASO:-${puerto}}" argumentos="${ARGUMENTOS_CASO:-00 alumna}"
  rm -f "${tmp}/info" "${tmp}/adentro"
  [ -n "$4" ] && printf '%s\n' "$4" > "${tmp}/info"
  [ -n "$5" ] && printf '%s\n' "$5" > "${tmp}/adentro"
  salida=$(PATH="${tmp}/bin:${PATH}" VERIFICA_PUERTO_PRUEBA="${puerto_caso}" bash ./verifica ${argumentos} < /dev/null 2>&1); rc=$?
  casos=$((casos + 1))
  if [ "${rc}" -eq "${esperado}" ] && printf '%s\n' "${salida}" | grep -qF -- "${texto}"; then
    echo "✅ ${nombre} (rc=${rc})"
  else
    echo "❌ ${nombre}: esperaba rc=${esperado} y «${texto}»; salió rc=${rc}"; printf '%s\n' "${salida}" | sed 's/^/     /'
    fallas=$((fallas + 1))
  fi
}
cambia() { printf '%s\n' "${bueno_info}" | sed "$1"; }

caso "todo bien"                 0 "todo en verde"                         "${bueno_info}" "${bueno_adentro}"
caso "sin la máquina virtual"    1 "No existe una máquina virtual"          ""               "${bueno_adentro}"
caso "adaptador en puente"       1 "no NAT"                                 "$(cambia 's/^nic1="nat"/nic1="bridged"/')" "${bueno_adentro}"
caso "sin reenvío"               1 "No encontré el reenvío"                 "$(cambia '/^Forwarding/d')" "${bueno_adentro}"
caso "reenvío abierto a todos"   1 "No encontré el reenvío"                 "$(cambia 's/127.0.0.1,2222/,2222/')" "${bueno_adentro}"
caso "apagada"                   1 "no encendida"                           "$(cambia 's/^VMState="running"/VMState="poweroff"/')" "${bueno_adentro}"
caso "cable desconectado"        1 "desconectado"                           "$(cambia 's/^cableconnected1="on"/cableconnected1="off"/')" "${bueno_adentro}"
caso "sin limpia"                1 "No existe la instantánea «limpia»"      "$(cambia 's/^SnapshotName="limpia"/SnapshotName="otra"/')" "${bueno_adentro}"
caso "sin entrar por SSH"        1 "No pude entrar por SSH"                 "${bueno_info}" ""
caso "sin ninguna instantánea"   1 "No existe la instantánea «limpia»"      "$(cambia '/^Snapshot/d;/^CurrentSnapshot/d')" "${bueno_adentro}"
caso "huella cambiada"           1 "la huella del servidor cambió"          "${bueno_info}" "@    WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!     @
Host key verification failed."
caso "todo bien con líneas de Windows" 0 "todo en verde"                "$(printf '%s\n' "${bueno_info}" | sed 's/$/\r/')" "${bueno_adentro}"
PUERTO_CASO="${cerrado}" \
caso "SSH no contesta"           1 "no contesta un servidor de SSH"         "${bueno_info}" "${bueno_adentro}"
touch "${tmp}/desconocido"
caso "huella todavía desconocida" 1 "todavía no conoce la huella"           "${bueno_info}" "${bueno_adentro}"
rm -f "${tmp}/desconocido"
ARGUMENTOS_CASO="00" \
caso "sin usuario"               2 "Uso: bash verifica 00 tu-usuario"       "${bueno_info}" "${bueno_adentro}"
ARGUMENTOS_CASO="99 alumna" \
caso "lección que no existe"     2 "Uso: bash verifica 00 tu-usuario"       "${bueno_info}" "${bueno_adentro}"
caso "otro sistema"              1 "No es Ubuntu 26.04"                     "${bueno_info}" "SISTEMA ubuntu 24.04
PRUEBA-NO"
caso "prueba.txt sigue"          1 "sigue ahí"                              "${bueno_info}" "SISTEMA ubuntu 26.04
PRUEBA-SIGUE"

# --- Lección 01 ---------------------------------------------------------------------
info01="${bueno_info}
SnapshotName-1=\"antes-de-red\""
adentro01() {  # adentro01 [sed sobre la salida buena]
  printf '%s\n' 'ENTRE si' \
    'RUTA default via 10.0.2.2 dev enp0s8 proto static' \
    'IFAZ enp0s8           UP             10.0.2.15/24' \
    'DNS Link 2 (enp0s8): 1.1.1.1 9.9.9.9 fd17:625c:f037:2::3' \
    'NOMBRE si' 'MIRED si' 'MI interfaz enp0s8' 'MI ip 10.0.2.15/24' 'MI puerta 10.0.2.2' | sed "${1:-}"
}
ARGUMENTOS_CASO="01 alumna" caso "01 todo bien"            0 "Lección 01: todo en verde"          "${info01}" "$(adentro01)"
ARGUMENTOS_CASO="01 alumna" caso "01 líneas de Windows"    0 "Lección 01: todo en verde"          "$(printf '%s\n' "${info01}" | sed 's/$/\r/')" "$(adentro01 's/$/\r/')"
ARGUMENTOS_CASO="01 alumna" caso "01 ip sin prefijo en mi-red" 0 "dirección correcta: 10.0.2.15"   "${info01}" "$(adentro01 's#^MI ip 10.0.2.15/24#MI ip 10.0.2.15#')"
ARGUMENTOS_CASO="01 alumna" caso "01 sin antes-de-red"     1 "No existe la instantánea «antes-de-red»" "${bueno_info}" "$(adentro01)"
ARGUMENTOS_CASO="01 alumna" caso "01 cable desconectado"   1 "desconectado"                       "$(printf '%s\n' "${info01}" | sed 's/^cableconnected1="on"/cableconnected1="off"/')" "$(adentro01)"
ARGUMENTOS_CASO="01 alumna" caso "01 todavía DHCP"         1 "todavía viene de DHCP"              "${info01}" "$(adentro01 's/proto static/proto dhcp src 10.0.2.15 metric 100/')"
ARGUMENTOS_CASO="01 alumna" caso "01 puerta equivocada"    1 "no 10.0.2.2"                        "${info01}" "$(adentro01 's/via 10.0.2.2/via 10.0.2.9/')"
ARGUMENTOS_CASO="01 alumna" caso "01 dirección equivocada" 1 "no 10.0.2.15/24"                    "${info01}" "$(adentro01 's#^IFAZ \(.*\)10.0.2.15/24#IFAZ \110.0.2.99/24#')"
ARGUMENTOS_CASO="01 alumna" caso "01 DNS sin cambiar"      1 "no incluye 1.1.1.1 y 9.9.9.9"       "${info01}" "$(adentro01 's/1.1.1.1 9.9.9.9/10.0.2.3/')"
ARGUMENTOS_CASO="01 alumna" caso "01 DNS a medias"         1 "no incluye 1.1.1.1 y 9.9.9.9"       "${info01}" "$(adentro01 's/ 9.9.9.9//')"
ARGUMENTOS_CASO="01 alumna" caso "01 no resuelve nombres"  1 "no encuentra ubuntu.com"            "${info01}" "$(adentro01 's/^NOMBRE si/NOMBRE no/')"
ARGUMENTOS_CASO="01 alumna" caso "01 interfaz abajo"       1 "La interfaz no está arriba"         "${info01}" "$(adentro01 's/^RUTA .*/RUTA /;s/^IFAZ .*/IFAZ enp0s8           DOWN/')"
ARGUMENTOS_CASO="01 alumna" caso "01 sin ruta default"     1 "No hay ruta default"                "${info01}" "$(adentro01 's/^RUTA .*/RUTA /')"
ARGUMENTOS_CASO="01 alumna" caso "01 sin mi-red"           1 "No encontré ~/mi-red.txt"           "${info01}" "$(adentro01 's/^MIRED si/MIRED no/;/^MI /d')"
ARGUMENTOS_CASO="01 alumna" caso "01 mi-red con otra puerta" 1 "dice «puerta 10.0.2.3»"           "${info01}" "$(adentro01 's/^MI puerta .*/MI puerta 10.0.2.3/')"
ARGUMENTOS_CASO="01 alumna" caso "01 mi-red con otra interfaz" 1 "dice «interfaz enp0s3»"         "${info01}" "$(adentro01 's/^MI interfaz .*/MI interfaz enp0s3/')"
ARGUMENTOS_CASO="01 alumna" caso "01 no entra por SSH"     1 "No pude entrar por SSH"             "${info01}" "Permission denied (publickey,password)."
ARGUMENTOS_CASO="01" caso "01 sin usuario"                 2 "Uso: bash verifica 01 tu-usuario"   "${info01}" "$(adentro01)"
ARGUMENTOS_CASO="01 alumna" caso "01 ruta fija con metric"  0 "Lección 01: todo en verde"          "${info01}" "$(adentro01 's/proto static/proto static metric 100/')"
ARGUMENTOS_CASO="01 alumna" caso "01 mi-red con mayúsculas y espacios" 0 "Lección 01: todo en verde" "${info01}" "$(adentro01 's/^MI interfaz/MI   Interfaz/;s/^MI puerta/MI PUERTA /')"
ARGUMENTOS_CASO="01 alumna" caso "01 otra interfaz (ens18)" 0 "Lección 01: todo en verde"        "${info01}" "$(adentro01 's/enp0s8/ens18/g')"
PUERTO_CASO="2222;id" ARGUMENTOS_CASO="01 alumna" \
caso "puerto de prueba no numérico"                        2 "no es un número"                    "${info01}" "$(adentro01)"
PUERTO_CASO="${cerrado}" ARGUMENTOS_CASO="01 alumna" \
caso "01 SSH no contesta"                                  1 "no contesta un servidor de SSH"     "${info01}" "$(adentro01)"

echo
echo "Casos: ${casos} · fallaron: ${fallas}"
[ "${casos}" -ge 41 ] || { echo "❌ Se corrieron menos casos de los esperados: la prueba no midió todo."; exit 1; }
exit $(( fallas > 0 ? 1 : 0 ))
