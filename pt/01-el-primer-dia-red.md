# Lição 01 — O primeiro dia: rede

**Por Dorian Chávez, fundador da Hábil e arquiteto de integração.**

**Antes de ler, seis palavras.** Uma linha cada uma; as demais chegam no passo em que são usadas.

- **Interface:** a «placa de rede» do servidor, vista pelo sistema. Tem um nome (`enp0s8`, `enp0s3`) e pode estar
  ligada (`UP`) ou desligada (`DOWN`).
- **Endereço IP:** o número com o qual a rede encontra o seu servidor, por exemplo `10.0.2.15`. O `/24` que o
  acompanha diz qual é o tamanho da rede dele.
- **Gateway:** a máquina a quem o seu servidor entrega tudo o que vai para fora da rede dele. Na tabela de rotas,
  aparece como `default via …`.
- **DNS:** o serviço que converte um nome (`ubuntu.com`) em um endereço IP.
- **DHCP:** a forma automática de receber endereço, gateway e DNS ao se conectar. O contrário é uma configuração
  **estática**: você mesmo a escreve.
- **Netplan:** o lugar onde o Ubuntu guarda como a rede deve ficar. São arquivos de texto em `/etc/netplan/`.

**O que você leva:** você sabe ler a rede de um servidor em quatro comandos, cortar uma interface a partir do console
sabendo de antemão o que acontece com a sua sessão de SSH, e mudar a configuração da rede com um teste que se desfaz
sozinho se você errar.

**Ideia nova desta lição (a única que se avalia):** a rede de um servidor **se lê antes de mexer nela**, e se muda
com `netplan try`, que normalmente a devolve sozinho se você não confirmar. É uma rede de segurança, não uma
garantia: o console e o instantâneo continuam ali. E o `try` devolve a rede, **não o arquivo**: o arquivo, quem
conserta é você.

**Em que ordem vai:** você lê a sua rede e anota (passo 1), tira um instantâneo (passo 2), derruba a interface a
partir do console (passo 3), muda a rede para endereço fixo com `netplan try` (passo 4), erra de propósito e olha o que
volta e o que não volta (passo 5), e decide quando usar `try`, quando `apply` e quando o console (passo 6).

---

## A cena

*Cenário inventado.*

Terça-feira, 18h10. Sofía precisa fixar o endereço de um servidor que até hoje o recebia sozinho. Ela escreve a mudança
no arquivo do netplan, roda `netplan try` e a sessão de SSH congela. Errou um número.

Ela não entra em pânico: sabe que o `try` se desfaz sozinho. Dois minutos depois o terminal acorda, o servidor diz
*Reverting.* e tudo volta a funcionar. Sofía respira, pensa «já ficou como estava» e vai para casa.

Quarta-feira, 3h00. O servidor reinicia para aplicar umas atualizações. Ao iniciar, lê a configuração da rede dos
seus arquivos. **O arquivo ainda tem o número errado.** Ninguém o corrigiu: o `try` devolveu a rede que estava
funcionando, mas o arquivo ficou exatamente como a Sofía o deixou.

Às 3h02 o servidor está vivo, com um endereço que ninguém conhece e sem poder receber conexões. Às 7h00 chegam os
primeiros clientes.

Nesta lição você vai cometer o erro da Sofía de propósito, na sua máquina virtual, e ver com os próprios olhos o que
se desfaz e o que não.

---

## Antes de começar

**O que você precisa:**

- Sua máquina virtual `servidor` da lição 00, com `bash verifica 00 nome-de-usuario` em verde.
- As duas portas abertas: um terminal com SSH (`ssh -p 2222 nome-de-usuario@127.0.0.1`) e a janela do console.

**Quão testado está cada caminho:**

| Seu computador | Estado desta lição |
|---|---|
| Mac com Apple silicon (M1 em diante) | ✅ **Medido** em 2/dez/2026 na mesma máquina virtual da lição 00 (VirtualBox 7.2.22, Ubuntu 26.04.1 arm64, netplan 1.2): cada saída citada aqui sai dessa medição |
| Linux em um PC normal | ⏳ **Ainda sem medir** |
| Windows 11 | ⏳ **Ainda sem medir** |

**O nome da sua interface muda conforme o seu computador.** No Mac do teste ela se chama **`enp0s8`**. Em um PC com
Linux ou Windows o mais provável é que se chame **`enp0s3`** (sem medir). Nesta lição escrevemos `enp0s8`: **onde você
o vir, coloque o nome que a sua máquina mostrar no passo 1.** Se você escrever um que não existe, o comando responde
`Cannot find device` e não muda nada.

**A regra do curso continua:** todo comando que muda a rede se escreve à mão e se prevê antes de apertar Enter. Nesta
lição os quatro momentos-chave levam o letreiro **Preveja**, mas a regra vale para todos.

**Quanto tempo:** cerca de 60 minutos (estimativa; ajustamos com a primeira turma de alunos).

---

## Passo 1 · Leia a sua rede

Antes de mexer na rede de um servidor, ela se lê. São quatro perguntas e quatro comandos. Rode todos **por SSH**: ler
não muda nada.

**Que interfaces eu tenho e que endereço cada uma tem?**

```bash
ip -br a
```

`-br` quer dizer «breve»: uma linha por interface. No Mac do teste respondeu:

```
lo               UNKNOWN        127.0.0.1/8 ::1/128
enp0s8           UP             10.0.2.15/24 metric 100 fd17:625c:f037:2:a00:27ff:fef2:dd81/64 fe80::a00:27ff:fef2:dd81/64
```

Leia por colunas: **nome**, **estado**, **endereços**. `lo` é a interface que a máquina usa para falar consigo mesma;
não sai para nenhuma rede. A que importa é a outra: `enp0s8`, ligada (`UP`), com o endereço `10.0.2.15/24`.
`metric 100` é a preferência desse endereço frente a outras rotas; hoje não a usamos. O que vem depois (`fd17:…`,
`fe80::…`) são endereços IPv6; hoje trabalhamos com IPv4.

`/24` diz que as três primeiras partes do número (`10.0.2`) são a rede, e a última (`15`) é a sua máquina dentro
dela. Para chegar a outra máquina `10.0.2.algo`, o seu servidor não precisa do gateway: a procura direto.

> 💡 `ip a`, sem `-br`, dá o mesmo com muito mais detalhe. Use quando precisar ver algo que a versão breve não traz.

**Por onde eu saio para a internet?**

```bash
ip route
```

```
default via 10.0.2.2 dev enp0s8 proto dhcp src 10.0.2.15 metric 100
10.0.2.0/24 dev enp0s8 proto kernel scope link src 10.0.2.15 metric 100
…
```

A linha que importa é a que começa com `default`: **tudo o que não for da minha rede, mande para `10.0.2.2` por
`enp0s8`**. `10.0.2.2` é o seu gateway. `proto` diz de onde veio a rota: `dhcp`, ou seja, alguém a deu por DHCP. Na
sua máquina virtual, esse alguém é o VirtualBox: o manual dele diz que, com o NAT que ele traz e um único adaptador, a
máquina recebe `10.0.2.15` e o gateway `10.0.2.2`. É o que medimos; **anote os seus**. Pode ser que você veja uma ou
duas linhas a mais; por ora, elas não são problema. (Neste curso o seu servidor tem uma única rota `default`; um
servidor com várias já é outra lição.)

**Quem traduz os nomes para mim?**

```bash
resolvectl dns
```

Responde com uma linha como `Link 2 (enp0s8): …` e um ou mais endereços. O manual do VirtualBox diz que o DNS usual
dele é `10.0.2.3`; no Mac do teste saiu outro: o da rede à qual o Mac estava conectado. **Não copie o nosso: anote o seu.** O que
tem de acontecer é que a sua interface apareça com pelo menos um endereço.

**Eu chego de verdade?**

```bash
ping -c 3 ubuntu.com
curl -sI https://ubuntu.com | head -1
```

O `ping` manda três mensagens de teste e espera resposta. Se responder, o servidor encontrou o endereço de
`ubuntu.com` e chegou até ele. O `curl -sI` pede só o cabeçalho de uma página web: confere que você também chega por
HTTPS. No teste respondeu `HTTP/2 200`, que quer dizer «aqui está»; se para você sair outro número de três dígitos,
você também chegou: o importante é que responda.

**Agora anote.** O `verifica` desta lição compara o que você leu com a máquina. Crie o arquivo `~/mi-red.txt` com três
linhas, **com os seus dados** (estes são os do Mac do teste):

```bash
nano ~/mi-red.txt
```

```
interfaz enp0s8
ip 10.0.2.15/24
puerta 10.0.2.2
```

No `nano` você salva com **Ctrl + O** e Enter, e sai com **Ctrl + X**.

---

## Passo 2 · Tire a foto antes de mexer

A partir daqui você vai mudar a rede. Primeiro, como diz a regra da lição 00: um instantâneo com nome. No terminal do
**seu computador** (não dentro do SSH):

```bash
VBoxManage snapshot servidor take antes-de-red --description "Lección 01, antes de tocar la red"
```

Se algo der errado nos passos seguintes e você não souber como voltar, desligue e restaure `antes-de-red`, como no
passo 6 da lição 00. É a terceira porta.

---

## Passo 3 · Derrube a interface a partir do console

Você vai desligar a placa de rede do servidor por dentro. Por isso se faz a partir do **console**: se você o fizesse
por SSH, cortaria a mesma rede por onde a sua conexão passa, e não poderia digitar o comando para subi-la de novo.

Prepare o lugar: no seu terminal de SSH, deixe rodando um relógio que imprime a hora a cada dois segundos.

```bash
while true; do date +%T; sleep 2; done
```

Agora vá à **janela do console**, entre com o seu usuário se ele pedir, e digite:

```bash
sudo ip link set enp0s8 down
```

> 📝 **Preveja.** Este comando muda a rede: escreva-o à mão e com o nome da sua interface. Antes de apertar Enter,
> escreva duas linhas: o que acontece com o relógio do seu terminal de SSH, e o que você acha que acontece quando
> subir a interface de novo.

Olhe as duas janelas:

- **SSH:** o relógio para. A janela não se fecha nem dá erro: simplesmente deixa de chegar.
- **Console:** você continua dentro. Pergunte à máquina:

```bash
ip -br a show enp0s8
ip route
ping -c 1 10.0.2.2
```

No teste, a interface disse `DOWN` **e já não tinha endereço**; o `ip route` não respondeu nada, e o `ping` disse
`connect: Network is unreachable`. Sem interface ligada, o servidor não sabe por onde mandar nada.

Suba-a, também a partir do console:

```bash
sudo ip link set enp0s8 up
```

> 📝 **Preveja.** Isto também muda a rede. Em quanto tempo você acha que o endereço volta? A sua sessão de SSH se
> recupera ou você precisa abrir outra?

Espere uns segundos e rode de novo `ip -br a show enp0s8`. No teste, aos **6 segundos** a interface já estava `UP`,
com a mesma `10.0.2.15/24` e a sua rota `default`: o sistema voltou a aplicar sozinho a configuração do netplan.

Agora olhe o seu terminal de SSH: **o relógio voltou**, e entrega de uma vez as horas que ficaram presas. No teste,
com a interface 15 segundos desligada, a sessão congelou esses 15 segundos e seguiu como se nada: o endereço era o
mesmo, então a conexão aguentou. Pare o relógio com **Ctrl + C**.

> ⚠️ **Que a sessão volte não é garantido.** Ela voltou porque o corte foi curto e o endereço não mudou. Se demorar
> muito ou o endereço mudar, a sessão não volta: feche-a com Enter, `~` e `.`, e abra outra.

---

## Passo 4 · Mude a rede para endereço fixo, com rede de segurança

Até agora o seu servidor recebe o endereço por DHCP. Um servidor precisa de um **endereço estável e conhecido**: os
outros têm de encontrá-lo sempre no mesmo lugar. Em produção isso se consegue de várias formas (um endereço fixo, uma
reserva no DHCP, o que o provedor oferecer); neste curso você o escreve fixo. Você vai deixar o mesmo endereço que já
tem, mas escrito por você, e trocar o DNS por dois públicos: `1.1.1.1` e `9.9.9.9`.

**Primeiro, veja que arquivos há, leia o seu e guarde uma cópia.** Por SSH:

```bash
sudo ls -l /etc/netplan/ /run/netplan/ /lib/netplan/
sudo cat /etc/netplan/00-installer-config.yaml
sudo cp /etc/netplan/00-installer-config.yaml ~/netplan-original.yaml
```

O netplan lê os arquivos `.yaml` dessas três pastas e os combina. No Mac do teste havia só um:
`/etc/netplan/00-installer-config.yaml` (as outras duas pastas não tinham nenhum). **Se você vir outro nome, use o seu
em todos os comandos desta lição. Se vir mais de um arquivo, pare aqui**: a sua máquina não é a da lição 00, e mudar
só um poderia não mudar a rede.

No Mac do teste, o instalador deixou este arquivo, legível apenas pelo `root` (`-rw-------`):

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

É um arquivo YAML: texto onde os espaços no início de cada linha dizem o que vai dentro de quê. Leia-o de cima para
baixo: é a rede (`network`), as suas interfaces de cabo (`ethernets`), a interface `enp0s8`, e duas ordens: pedir
endereço por DHCP em IPv4 e em IPv6. `match` e `set-name` amarram o nome à placa pelo seu MAC, o número de fábrica da
placa. **Essas duas linhas são da sua máquina: não copie as nossas.**

**Agora edite-o:**

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

Deixe-o assim, **com a sua interface e o seu MAC** (o que muda está marcado com `# ←`):

```yaml
network:
  version: 2
  ethernets:
    enp0s8:
      match:
        macaddress: 08:00:27:f2:dd:81
      set-name: enp0s8
      dhcp4: false                 # ← já não pede endereço
      dhcp6: false                 # ←
      addresses: [10.0.2.15/24]    # ← o endereço, escrito por você
      routes:                      # ← o gateway
        - to: default
          via: 10.0.2.2
      nameservers:                 # ← o DNS
        addresses: [1.1.1.1, 9.9.9.9]
```

Em YAML **os espaços mandam**: neste arquivo cada nível vai dois espaços mais para dentro que o anterior, sempre com
espaços e nunca com tabulação. Se uma linha ficar desalinhada, o netplan não entende o arquivo.

**Confira a escrita antes de aplicar:**

```bash
sudo netplan generate
```

Se não disser nada, o netplan conseguiu ler o arquivo. Isso ainda não prova que a rede funcione: isso você confere com
o `try` e com as leituras do passo 1. Se ele reclamar de uma linha, corrija-a antes de seguir. Um aviso que pode
aparecer: `Permissions for /etc/netplan/00-installer-config.yaml are too open`. Quer dizer que o arquivo ficou legível
para todos; você o devolve com `sudo chmod 600 /etc/netplan/00-installer-config.yaml`.

**Teste com rede de segurança:**

```bash
sudo netplan try
```

> 📝 **Preveja.** Este comando muda a rede. Escreva o que você acha que acontece se **não** apertar nada, e o que
> acontece se apertar Enter.

O `netplan try` aplica a configuração nova e pergunta se você quer conservá-la. No teste apareceu assim:

```
Do you want to keep these settings?

Press ENTER before the timeout to accept the new configuration

Changes will revert in 120 seconds
```

Você tem **120 segundos** (é assim que vem, segundo a documentação). Se você não apertar Enter, a rede volta a como
estava. Essa é a rede de segurança: se a mudança o deixasse sem SSH, você não poderia apertar Enter, e em dois minutos
o servidor voltaria sozinho. **Normalmente.** A documentação do netplan avisa que há falhas conhecidas e pede para
conferir que a rede de fato voltou. Por isso o console e o instantâneo continuam abertos: se não voltar, você entra
pelo console ou restaura `antes-de-red`.

Como desta vez o endereço não muda, a sua sessão de SSH continua viva. **Aperte Enter.** No teste respondeu
`Configuration accepted.`

**Confira que ficou:**

```bash
ip route
resolvectl dns
ping -c 3 ubuntu.com
```

No teste: `default via 10.0.2.2 dev enp0s8 proto static` (já não diz `dhcp`: agora foi você que a escreveu),
`Link 2 (enp0s8): 1.1.1.1 9.9.9.9`, e o `ping` respondeu.

**E o `netplan apply`?** Você não precisa dele: ao apertar Enter, o `try` já deixou a configuração aplicada. O `apply`
lê os arquivos do netplan e os põe em marcha **sem perguntar e sem devolver nada**: levanta a rede de novo mesmo que
nada tenha mudado. No teste levou um segundo e a sessão de SSH seguiu, mas isso não é garantido. Por isso, neste
curso, o `apply` se roda **a partir do console**, quando você já não tem SSH ou quando uma mudança já testada precisa
ser aplicada de novo.

Pode ser que você veja outra vez um endereço `fd17:…` em `ip -br a`, e também em `resolvectl dns`, embora tenha
colocado `dhcp6: false`. O `dhcp6: false` desliga uma das formas de receber IPv6, não todas: o sistema também aceita
os anúncios do roteador (chamam-se RA, *Router Advertisements*), que podem trazer um endereço e um DNS. No teste
apareceram depois de derrubar e subir a interface. Hoje trabalhamos com IPv4 e não vamos mudá-los.

---

## Passo 5 · Erre de propósito e veja o que volta

Agora o erro da Sofía, na sua máquina de prática. Você vai escrever um endereço errado e testá-lo com `try`.

**Tire outra foto antes** (no seu computador):

```bash
VBoxManage snapshot servidor take antes-del-error
```

Por SSH, abra o arquivo e mude **somente** o endereço, de `10.0.2.15/24` para `10.0.2.99/24`:

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

Teste com um prazo curto, para não esperar dois minutos:

```bash
sudo netplan try --timeout 30
```

> 📝 **Preveja.** Escreva três linhas: o que acontece com a sua sessão de SSH, o que acontece aos 30 segundos, e que
> número você acha que o arquivo diz depois.

**O que aconteceu no teste:** a sessão congelou logo depois da pergunta. O seu SSH chegava à `10.0.2.15` e esse
endereço já não existia, então ninguém podia apertar Enter. Aos **28 segundos** o terminal acordou de uma vez com tudo
junto:

```
Changes will revert in  1 seconds
Reverting.
```

A rede voltou à `10.0.2.15` e a sessão seguiu. Confira a rede e depois o arquivo:

```bash
ip -br a show enp0s8
sudo grep addresses /etc/netplan/00-installer-config.yaml
```

A rede diz `10.0.2.15`. **O arquivo continua dizendo `10.0.2.99`.** Esse é o erro da Sofía: o `try` devolveu a rede
que estava funcionando, mas não tocou no arquivo que você escreveu antes de rodá-lo. A documentação do netplan diz que
a configuração é lida de novo na inicialização, e pede para revisar o arquivo antes de reiniciar. Nesta máquina, a
próxima reinicialização ou o próximo `apply` leria o arquivo com a `10.0.2.99` (não medimos reiniciando: é o que dizem
a documentação e o arquivo).

**Conserte você mesmo:** abra o arquivo, devolva o endereço a `10.0.2.15/24`, e teste de novo:

```bash
sudo nano /etc/netplan/00-installer-config.yaml
sudo netplan try
```

Desta vez a sessão continua viva: aperte Enter. Confira com `ip -br a` que ficou `10.0.2.15`.

**A regra que você leva:** quando o `try` disser *Reverting.*, confira que a rede de fato voltou (`ip -br a`,
`ip route`) e lembre que **o arquivo não voltou**. Antes de fazer qualquer outra coisa, corrija o arquivo ou devolva a
sua cópia.

---

## Passo 6 · `try`, `apply` ou console?

| | `netplan try` | `netplan apply` |
|---|---|---|
| Aplica o arquivo | Sim | Sim |
| Pergunta se você o conserva | Sim, com contagem regressiva (120 s se você não disser outra coisa) | Não |
| Se você perder a conexão | Normalmente devolve a rede sozinho; confira | Você fica sem rede até entrar pelo console |
| Conserta o arquivo se você errou | **Não** | Não |
| Quando você o usa | Toda vez que mudar a rede **por SSH** | **A partir do console**, para voltar a aplicar uma mudança já testada ou resgatar a rede |

E mais uma armadilha: no teste, o `netplan try` terminou com o mesmo código de saída, `0`, quando aceitamos e quando
voltou atrás. Esse número não diz qual das duas coisas aconteceu, então a resposta você pede **à máquina**:
`ip -br a`, `ip route` e `resolvectl dns`.

---

## Como se comprova

| Objetivo | O que o `verifica` consegue ver hoje | O que você confere |
|---|---|---|
| 1.1 Ler a rede | O seu `~/mi-red.txt` coincide com a máquina: interface, endereço e gateway | — |
| 1.2 Derrubar e subir a interface | A interface está `UP`, com o seu endereço | Que você a derrubou e a subiu a partir do console, e as suas previsões do passo 3 |
| 1.3 Netplan | O endereço é `10.0.2.15/24` e fixo (`proto static`), o gateway é `10.0.2.2`, o DNS inclui `1.1.1.1` e `9.9.9.9`, e o servidor encontra `ubuntu.com` | Que o arquivo do netplan diz o mesmo (o `verifica` não consegue lê-lo) e o que você viu no passo 5 |

O `verifica` olha **como a rede está hoje**. Não pode saber o que você fez antes nem se o arquivo do netplan aguentaria
uma reinicialização: isso dizem as suas caixinhas abaixo.

**Confira com o `verifica`.** Na pasta do curso (se você a baixou para a lição 00, atualize-a com `git pull` ou baixe
o ZIP de novo), no terminal do **seu computador**:

```bash
bash verifica 01 nome-de-usuario
```

Ele não muda a sua configuração nem os seus arquivos, nem no seu computador nem na máquina virtual. O que ele faz é
entrar por SSH e buscar um nome no DNS, então isso fica nos registros do seu servidor, como qualquer entrada. Confere
que a máquina esteja ligada, com o cabo conectado e com o instantâneo `antes-de-red`. Depois entra **uma vez** por SSH
(pede a sua senha) e lê a rede sem `sudo`: o estado da sua interface, o endereço IPv4, a rota `default`, o DNS da sua
interface, se `ubuntu.com` se resolve, e o seu `~/mi-red.txt`. Cada linha diz o que mediu.

> **[Windows]** Rode no *Git Bash*, como na lição 00. Ainda sem medir no Windows.

Há coisas que o `verifica` não consegue ver, porque já aconteceram. Essas você marca:

- [ ] Com a interface derrubada, o relógio do SSH parou e o console continuou funcionando (passo 3).
- [ ] Você viu `Reverting.` com o endereço errado, e depois o arquivo continuava com `10.0.2.99` (passo 5).
- [ ] Você corrigiu o arquivo e o `netplan try` terminou com `Configuration accepted.` (passo 5).

**Deixe a máquina virtual como está**, com o endereço fixo. A lição 02 começa daqui.

### Não funcionou?

| O que aparece | Causa provável | O que fazer |
|---|---|---|
| `Cannot find device "enp0s8"` | A sua interface tem outro nome | Veja-o com `ip -br a` e use o seu |
| O `netplan generate` reclama de uma linha | Espaços mal alinhados ou uma tabulação no YAML | Alinhe cada nível com espaços, como no exemplo do passo 4 |
| `Permissions … are too open` | O arquivo ficou legível para todos | `sudo chmod 600 /etc/netplan/00-installer-config.yaml` |
| A sua sessão de SSH não volta depois do `try` | O corte foi longo ou a conexão se fechou | Enter, `~` e `.`; abra outra sessão. Se não entrar, vá ao console |
| O SSH não entra e o console diz outro endereço | Ficou um endereço errado no arquivo e ele foi aplicado | **A saída segura é a foto:** desligue e restaure `antes-de-red` (ou `antes-del-error`) como no passo 6 da lição 00. Se preferir consertar à mão, a partir do console: corrija o arquivo, `sudo netplan generate` e `sudo netplan apply`, e confira com `ip -br a` |
| Você colocou `10.0.2.15` fixa, o console diz `10.0.2.15` e o SSH não entra | A regra da porta 2222 da lição 00 não leva o endereço da máquina. Com DHCP não faz falta; o manual do VirtualBox pede para colocá-lo quando o endereço é fixo (no Mac do teste funcionou sem ele) | Com a máquina desligada, no seu computador: `VBoxManage modifyvm servidor --natpf1 delete guestssh` e depois `VBoxManage modifyvm servidor --natpf1 "guestssh,tcp,127.0.0.1,2222,10.0.2.15,22"`. Preveja: muda a rede |
| Nada do anterior | — | Restaure `antes-de-red` como no passo 6 da lição 00 e comece o passo 3 de novo |

---

## Seus exercícios

1. **Leia uma rede que não é a sua** (sem IA). Esta é a saída de `ip -br a` e `ip route` de um servidor inventado.
   Escreva a interface, o endereço, o gateway e se o endereço é fixo ou por DHCP.
   ```
   lo               UNKNOWN        127.0.0.1/8 ::1/128
   ens18            UP             10.20.30.40/24
   default via 10.20.30.1 dev ens18 proto static
   10.20.30.0/24 dev ens18 proto kernel scope link src 10.20.30.40
   ```
2. **Preveja e confira** (sem IA). A partir do **console**, derrube a sua interface. Antes de rodar `resolvectl dns`,
   escreva o que você acha que ele responde. Rode, compare e suba a interface de novo.
3. **O gateway errado.** Tire um instantâneo `antes-de-la-puerta`. No arquivo do netplan, mude o gateway (`via`) de
   `10.0.2.2` para `10.0.2.9`, que não existe. Antes de rodar `sudo netplan try --timeout 60`, escreva a sua previsão
   para quatro coisas: a sua sessão de SSH congela? O `ping -c 1 10.0.2.2` responde? O `ping -c 1 1.1.1.1` responde?
   O `ping -c 1 ubuntu.com` responde? Enquanto a contagem regressiva corre, abra **outra** sessão de SSH e teste.
   Não aperte Enter: espere o `Reverting.` e **devolva o arquivo a `10.0.2.2`** (você já sabe por quê).

**Revisão.** Para cada situação escolha **uma opção e escreva uma razão de uma frase**. Você passa se acertar 4 de 5 e,
em cada acerto, a sua razão nomear o que decide: se você está por SSH, se a mudança pode cortá-lo, se você já não tem
rede ou se o arquivo ficou errado.

1. Por SSH, você vai mudar o endereço IP do servidor. a) `sudo netplan apply` b) `sudo netplan try` c) derrubar a
   interface
2. O `try` disse *Reverting.* e esta noite o servidor reinicia. a) nada: já voltou b) corrigir o arquivo e testar com
   `try` c) `sudo netplan apply`
3. Você já testou a mudança com `try` e a aceitou. a) `sudo netplan apply` por SSH, para confirmar b) ler a rede com
   `ip -br a`, `ip route` e `resolvectl dns` c) reiniciar para ver se aguenta
4. Você errou, a mudança foi aplicada e já não consegue entrar por SSH. a) esperar 120 segundos b) entrar pelo console
   ou restaurar a foto c) tentar o SSH de novo a cada minuto
5. Você vai mudar só o DNS e está entrando por SSH. a) `sudo netplan try` b) `sudo netplan apply`, porque o DNS não
   corta o SSH c) editar o arquivo e não aplicar nada

---

## Para fechar

A Sofía fez bem em usar o `try`: salvou a noite de terça. O que lhe faltou foi uma única pergunta depois do
*Reverting.*: «e o arquivo?». Você já a fez na sua máquina, e viu a resposta.

O que você leva daqui:

- A rede se lê com quatro perguntas: **`ip -br a`** (interfaces e endereços), **`ip route`** (por onde eu saio),
  **`resolvectl dns`** (quem traduz nomes) e **`ping`** ou **`curl`** (se eu chego de verdade).
- Uma interface se derruba e se sobe **a partir do console**. Por SSH, você se corta.
- A rede se muda **com `try` por SSH**: se você ficar sem conexão, normalmente ela volta sozinha. O console e o
  instantâneo continuam sendo a sua saída se não voltar.
- O `apply` não pergunta nem devolve nada: **a partir do console**.
- **O `try` devolve a rede, não o arquivo.** Depois de um *Reverting.*, corrija o arquivo antes de qualquer outra
  coisa.
- Se funcionou ou não, você pergunta **à máquina** (`ip -br a`, `ip route`, `resolvectl dns`), não ao código de saída
  do comando.

Na lição 02 você dá ao seu servidor o nome e a hora corretos, e vê por que um relógio errado quebra coisas que parecem
não ter nada a ver com a hora.

---

## Compare as respostas

**Passo 3, previsões.** Ao derrubar a interface, o relógio do SSH para, porque o SSH viaja por essa interface. Ao
subi-la, o endereço volta em uns segundos (no teste, 6) e a sessão se recupera, porque o corte foi curto e o endereço
não mudou.

**Passo 4, previsão.** Se você não apertar nada, aos 120 segundos a rede volta a como estava. Se apertar Enter, a
configuração nova fica.

**Passo 5, previsões.** A sessão congela, porque o endereço a que o seu SSH chega deixou de existir. Aos 30 segundos a
rede volta à `10.0.2.15` e a sessão acorda. O arquivo **continua dizendo `10.0.2.99`**.

**Exercício 1.** Interface `ens18`, endereço `10.20.30.40/24`, gateway `10.20.30.1`, fixo (`proto static`).

**Exercício 2.** No teste, o `resolvectl dns` **continuou mostrando `1.1.1.1` e `9.9.9.9`**: estão escritos na sua
configuração e não foram apagados porque a interface estava desligada. Se para você sair diferente, anote e explique
com o que diz o `ip -br a` naquele momento. Mas você não consegue chegar a eles: sem interface não há rota. Saber quem
é o seu DNS não é poder falar com ele.

**Exercício 3.** Foi assim no teste (pode variar em outra máquina; o que vale é que você escreveu a sua previsão
antes). A sessão **não** congela: o seu SSH chega pelo VirtualBox, que está dentro da mesma rede `10.0.2.0/24`, e para
isso não faz falta o gateway. O `ping -c 1 10.0.2.2` responde, pela mesma razão. O `ping -c 1 1.1.1.1` não responde
(`100% packet loss`): está fora da sua rede e o gateway não existe. E o `ping -c 1 ubuntu.com` falha antes de mandar
qualquer coisa (`Temporary failure in name resolution`): os seus DNS também estão fora. **Que o SSH funcione não prova
que o servidor tenha saída.**

**Revisão.** 1, b: você está por SSH e a mudança pode cortá-lo; o `try` volta atrás se você não confirmar. 2, b:
*Reverting.* devolveu a rede mas não o arquivo, e a reinicialização vai ler o arquivo. 3, b: o `try` já deixou a
configuração aplicada; o que falta é perguntar à máquina, não levantar a rede de novo por SSH. 4, b: você já não tem
rede, então entra pela porta que não depende dela; o `try` não está rodando, então esperar não devolve nada. 5, a:
mesmo sendo só o DNS, você está por SSH, e uma mudança de rede se testa com a rede de segurança ligada.

---

## Fontes da lição

1. Netplan, «netplan-try»: aplica a configuração e a devolve sozinho se você não a confirmar; prazo de 120 segundos.
   Em «Known issues» pede para conferir que a rede de fato voltou e revisar o arquivo antes de reiniciar.
   https://netplan.readthedocs.io/en/stable/netplan-try/
2. Netplan, «netplan-apply»: aplica a configuração atual ao sistema em funcionamento.
   https://netplan.readthedocs.io/en/stable/netplan-apply/
3. Netplan, «netplan-generate»: converte o YAML na configuração do sistema, roda «at boot» e lê `/lib/netplan`,
   `/etc/netplan` e `/run/netplan`.
   https://netplan.readthedocs.io/en/stable/netplan-generate/
4. Netplan, «YAML configuration» (`addresses`, `routes`, `nameservers`, `dhcp4`, `match`, `set-name`).
   https://netplan.readthedocs.io/en/stable/netplan-yaml/
5. Netplan, guias de uso: endereço estático e DNS. https://netplan.readthedocs.io/en/stable/examples/
6. Ubuntu Server, «Configuring networks»: identificar interfaces com `ip`, endereços, gateway e DNS.
   https://documentation.ubuntu.com/server/explanation/networking/configuring-networks/
7. Ubuntu, página de manual do `ip(8)` na 26.04 (opção `-br`, «Print only basic information in a tabular format»).
   https://manpages.ubuntu.com/manpages/resolute/en/man8/ip.8.html
8. Ubuntu, página de manual do `ip-link(8)` na 26.04 (`ip link set DEVICE up|down`).
   https://manpages.ubuntu.com/manpages/resolute/en/man8/ip-link.8.html
9. Ubuntu, página de manual do `resolvectl(1)` na 26.04 («Shows the global and per-link DNS settings currently in
   effect»). https://manpages.ubuntu.com/manpages/resolute/en/man1/resolvectl.1.html
10. Oracle, *VirtualBox User Manual*, «Networking details»: com NAT e um único adaptador, a máquina recebe `10.0.2.15`,
    o gateway `10.0.2.2` e o DNS `10.0.2.3`; com endereço fixo, a regra de redirecionamento deve levar o endereço da
    máquina. https://www.virtualbox.org/manual/topics/networkingdetails.html

Medição própria: cada saída citada foi medida em 2 de dezembro de 2026 na máquina virtual da lição 00 (Mac com Apple
silicon, VirtualBox 7.2.22, Ubuntu 26.04.1 arm64, netplan.io 1.2, systemd 259). Entre o que foi medido: a interface
desligada sem endereço e a sessão congelada por 15 segundos que se recuperou; a interface de volta aos 6 segundos; o
`netplan try` com endereço errado que voltou atrás aos 28 segundos e deixou o arquivo com o endereço errado; o código
de saída `0` do `try` tanto ao aceitar quanto ao voltar atrás; e o DNS do Mac do teste (o da rede onde o Mac estava)
diferente do que diz o manual.

Regras do curso, sem fonte externa:

- «Uma interface se derruba a partir do console»: existe porque, por SSH, você corta a conexão por onde ia subi-la de
  novo.
- «Depois de um *Reverting.*, corrija o arquivo antes de qualquer outra coisa»: sai da medição do passo 5; a
  documentação do `try` diz que ele devolve a configuração, e o que medimos é que o arquivo que você já tinha escrito
  não muda.

---

## O que a Hábil faz

Na Hábil operamos e modernizamos a infraestrutura onde rodam sistemas que não podem falhar: servidores, redes, backups
e deploys. Cada mudança de rede em produção nós a fazemos como nesta lição: lida antes, testada com rede de segurança
e conferida na máquina, não na mensagem do comando. Se a equipe da empresa tem servidores em que ninguém se atreve a
mexer, vamos conversar: a primeira conversa é sem custo. https://www.habil.mx/pt/
