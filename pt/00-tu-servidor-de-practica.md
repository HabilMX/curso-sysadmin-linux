# Lição 00 — Seu servidor de prática

**Por Dorian Chávez, fundador da Hábil e arquiteto de integração.**

**Antes de ler, cinco palavras.** Uma linha cada uma; as demais chegam no passo em que são usadas.

- **Servidor:** um computador que existe para dar serviço a outros. Quase nunca tem tela nem teclado: entra-se nele
  a partir de outra máquina.
- **Máquina virtual:** um computador completo que vive dentro de um programa no seu computador. Tem o próprio
  disco, a própria memória e o próprio sistema operacional, e, se você a quebrar, descarta e faz outra.
- **SSH:** a forma normal de entrar em um servidor a partir de outro computador. Viaja pela rede.
- **Console:** a tela da própria máquina virtual. Não usa a rede; é como estar sentado na frente do servidor.
- **Instantâneo:** uma foto da máquina virtual completa em um momento dado. Se depois algo der errado, você volta à
  foto e é como se nada tivesse acontecido.

**O que você leva:** uma máquina virtual com Ubuntu Server 26.04 que é sua e de mais ninguém; você sabe entrar nela por
SSH e pelo console, e sabe tirar um instantâneo e voltar a ele. Com isso você pode errar nas treze lições seguintes
sem medo de perder nada.

**Ideia nova desta lição (a única que se avalia):** um servidor não tem tela: cria-se, desliga-se e entra-se nele a
partir de outra máquina. Neste curso você tem **duas portas**: o SSH, que depende da rede, e o console, que não.

**Em que ordem vai:** você baixa o necessário (passo 1), cria a máquina virtual (passo 2), instala o Ubuntu Server
(passo 3), entra por SSH (passo 4), corta a rede e entra pelo console (passo 5), tira um instantâneo e volta a ele
(passo 6) e decide quando usar cada porta (passo 7).

---

## A cena

*Cenário inventado.*

Sexta-feira, 23h40. Diego está há três semanas encarregado do servidor de uma loja online. Pedem a ele uma coisa
simples: «feche todas as portas, menos as da página». Ele entra por SSH, escreve a regra do firewall, ativa e
aperta Enter.

O terminal fica parado. O cursor pisca. Ele digita outra coisa e nada acontece.

Diego acaba de fechar todas as portas. **Inclusive a 22, por onde ele mesmo estava entrando.** O servidor continua
vivo, a página continua atendendo clientes, e ninguém consegue entrar para consertar. O servidor está em um data center
a 400 quilômetros, e o provedor só abre o console de emergência na segunda-feira.

Diego não digitou o comando errado: fez exatamente o que o comando dizia. O que lhe faltou foi **uma segunda
porta**, uma que não dependesse da rede que ele estava prestes a fechar, e uma foto do servidor de antes da mudança
para voltar a ela.

Nesta lição você constrói as duas antes de mexer em qualquer coisa importante. Na lição 08 você vai fechar portas de
verdade, e, se algo não sair de primeira, vai poder voltar em minutos a uma foto conhecida.

---

## Antes de começar

**O que você precisa:**

- Um computador com **8 GB de memória ou mais** e **cerca de 30 GB livres** em disco. É uma estimativa do curso, não
  um mínimo medido: a máquina virtual usa 2 GB de memória e cresce até 20 GB de disco, a imagem de instalação
  pesa quase 3 GB, e cada instantâneo ocupa espaço à parte.
- Conexão com a internet para os dois downloads.
- Permissão para instalar programas no seu computador. Se ele for do trabalho ou da escola, pergunte antes.

**Com que vamos criá-la: VirtualBox 7.2.** É gratuito, é software livre e existe para Mac, Linux e Windows com a
mesma interface, então a lição é uma só para os três (as diferenças vão marcadas). Tem as três coisas de que este
curso precisa: console que não depende da rede, instantâneos e a possibilidade de adicionar um segundo disco (você o
usa na lição 09). Revisamos outras quatro ferramentas antes de escolher; no fim da lição está por que não as
usamos.

**Por que uma máquina virtual e não um contêiner:** o que você aprende neste curso —a rede da máquina, o relógio,
o disco, os serviços que iniciam sozinhos, o firewall— é justamente o que um contêiner pede emprestado ao
computador onde roda. Em um contêiner você não poderia praticá-lo.

**Quão testado está cada caminho.** Cada passo é seguido em uma máquina real antes de publicar o curso. Hoje está assim:

| Seu computador | Estado desta lição |
|---|---|
| Mac com Apple silicon (M1 em diante) | ✅ **Medido** em 21/nov/2026, uma rodada, em um Mac de 32 GB com VirtualBox 7.2.22 e a imagem arm64: instalação, SSH, console e instantâneo. A máquina virtual foi criada com comandos (`VBoxManage`), não com a janela **New**: os nomes dos campos do passo 2 são conferidos antes de publicar |
| Linux em um PC normal (Ubuntu, Mint e similares) | ⏳ **Ainda sem medir**: mede-se antes de publicar o curso |
| Windows 11 | ⏳ **Ainda sem medir** |

Onde um passo mudar conforme o seu computador, a lição avisa com uma etiqueta: **[Mac]**, **[Linux]** ou
**[Windows]**.

**Como a IA entra aqui.** Primeiro você prevê, faz e lê a tela: a mensagem exata é a primeira evidência.
Se algo não coincidir, você pode pedir a uma IA que ajude a **interpretar** a mensagem, mas não cole comandos que
mudem a rede ou o SSH: esses se escrevem à mão e se preveem. Os exercícios marcados «sem IA» se fazem sem ela.

**Regra do curso, a partir de hoje:** todo comando que muda a rede, o acesso SSH ou as permissões, ou que apaga algo,
**se escreve à mão e se prevê antes de apertar Enter.** Prever é escrever, em uma linha, o que você acha que vai
acontecer. Nesta lição há cinco ações assim (cortar a rede, reconectá-la, instalar o servidor de SSH se for
necessário, restaurar um instantâneo e o redirecionamento da porta); você as reconhece porque levam o letreiro **Preveja**.

**Quanto tempo:** cerca de 75 minutos na primeira vez, quase tudo esperando downloads (estimativa; ajustamos com a
primeira turma de alunos).

---

## Passo 1 · Baixe o VirtualBox e o Ubuntu Server

**VirtualBox.** Entre na página de downloads, https://www.virtualbox.org/wiki/Downloads , e baixe o pacote da
versão 7.2 para o seu sistema. Você não precisa do *Extension Pack*: é outra licença e este curso não o usa.

- **[Mac]** O pacote para «macOS / Apple Silicon hosts».
- **[Linux]** O pacote da sua distribuição, da lista «Linux distributions».
- **[Windows]** O pacote «Windows hosts».

Instale-o como qualquer programa.

**Ubuntu Server 26.04 LTS.** É a versão de suporte longo que saiu em 23 de abril de 2026; tem atualizações
de segurança padrão até maio de 2031. A imagem de instalação muda conforme o tipo de processador do seu
computador:

| Seu computador | Imagem | Onde |
|---|---|---|
| **[Mac]** Apple silicon (arm64) | `ubuntu-26.04.1-live-server-arm64.iso` | https://cdimage.ubuntu.com/ubuntu/releases/26.04/release/ |
| **[Linux]** e **[Windows]** em PC (x86_64) | `ubuntu-26.04.1-live-server-amd64.iso` | https://releases.ubuntu.com/26.04/ |

⚠️ A do Mac **não** está em `releases.ubuntu.com`; está em `cdimage.ubuntu.com`. Se você baixar a de PC em um Mac com
Apple silicon, a máquina virtual não inicia: nesses Macs, o VirtualBox só roda sistemas feitos para processadores
Arm.

**Confira se o download chegou completo.** Na mesma página está o arquivo `SHA256SUMS`, com a «impressão digital» de
cada imagem. Tire a impressão digital da sua e compare:

```bash
shasum -a 256 ubuntu-26.04.1-live-server-arm64.iso     # [Mac]
sha256sum ubuntu-26.04.1-live-server-amd64.iso         # [Linux]
```

```powershell
Get-FileHash ubuntu-26.04.1-live-server-amd64.iso      # [Windows], en PowerShell
```

As duas impressões digitais têm de ser **idênticas, letra por letra**. Se uma só mudar, o download foi cortado ou
corrompeu: apague-o e baixe de novo. Instalar a partir de uma imagem danificada dá erros estranhos no meio da
instalação, e um download incompleto é uma das primeiras causas que convém descartar.

---

## Passo 2 · Crie a máquina virtual

Abra o VirtualBox e aperte **New**. Preencha assim. Atenção: esta tela foi medida apenas no Mac e por
comandos; se no seu sistema um nome não coincidir, não adivinhe: procure o campo que faz o mesmo e, na dúvida,
deixe o valor que ele traz.

| Campo | O que você coloca | Por quê |
|---|---|---|
| Nome | `servidor` | Você vai digitá-lo nos comandos; curto e sem espaços |
| Imagem ISO | A que você baixou no passo 1 | É o «disco de instalação» |
| Tipo e versão | Linux, Ubuntu de 64 bits (**[Mac]** «Ubuntu (ARM 64-bit)») | O VirtualBox ajusta o resto conforme isso |
| Instalação autônoma (*Install OS Using Unattended Installation*) | **Desmarcada** (ou «Skip» marcado, conforme aparecer) | Você vai percorrer o instalador por conta própria; assim você o entende (**[Mac]** em Arm a autônoma não existe e a opção pode não aparecer) |
| Memória | **2048 MB** | Suficiente para o curso todo |
| Processadores | **2** | |
| EFI | **Ativado** | É a configuração medida no Mac e a que o curso usa |
| Disco rígido | **Novo, 20 GB** | Cresce conforme você o usa; não reserva os 20 GB desde o início |

Aperte **Finish**. Ainda não a inicie. Na configuração dela, *Network → Adapter 1* tem de dizer **NAT**
(é o que vem); não escolha *Bridged Adapter*, que a colocaria na rede da sua casa ou do escritório.

**Abra a segunda porta antes de precisar dela: o redirecionamento de porta para o SSH.** Sua máquina virtual vai
ficar em uma rede privada que o VirtualBox monta para ela (chama-se NAT). Do seu computador ela não se vê, a menos que você diga ao
VirtualBox: «o que chegar à porta 2222 do meu computador, mande para a porta 22 da máquina virtual». A 22 é
a porta do SSH.

Com a máquina virtual **desligada**, no terminal do seu computador (no **[Windows]**, PowerShell):

```bash
VBoxManage modifyvm servidor --natpf1 "guestssh,tcp,127.0.0.1,2222,,22"
```

> 📝 **Preveja.** Este comando muda a rede: escreva-o à mão. Antes de apertar Enter, escreva em uma linha a que
> endereço e a que porta você vai se conectar depois para entrar por SSH. A resposta está no passo 4.

`127.0.0.1` quer dizer «somente a partir deste mesmo computador». Assim, ninguém mais na sua rede pode bater à porta do seu
servidor de prática.

> **[Mac]** Se o terminal responder `command not found: VBoxManage`, o VirtualBox está instalado sim: use o caminho
> completo, `/Applications/VirtualBox.app/Contents/MacOS/VBoxManage`, no lugar de `VBoxManage` (medido em
> 21/nov/2026 no Mac do teste).

> **[Windows]** Se o `VBoxManage` «não é reconhecido como comando», ele está instalado, mas não no caminho. Procure-o na
> pasta onde o VirtualBox foi instalado (ainda sem medir no Windows).

---

## Passo 3 · Instale o Ubuntu Server

Selecione `servidor` e aperte **Start**. Abre-se uma janela: essa janela **é o console** da sua máquina
virtual. Em uns 20 segundos aparece o instalador. Aqui não há mouse: você se move com as setas, **Tab** para
trocar de campo, a **barra de espaço** para marcar e **Enter** para aceitar.

A maioria das telas se aceita como vem. Estas quatro, não:

**1. Idioma.** Escolha seu idioma, se ele aparecer na lista do instalador; se não, escolha English. Você vai notar que **várias telas continuam em
inglês** (rede, proxy, espelho, disco, Ubuntu Pro e *snaps*). Não é um erro seu: o instalador vem assim.

**2. Teclado: o do seu teclado físico, não o do seu idioma.** Se o seu teclado for o do México, escolha **Latin
American**. Se escolher outro, o instalador não reclama, mas os símbolos saem trocados: quando medimos, o
`;` saiu como `ñ` e o `-` saiu como `'`. Você vai digitar muitos símbolos neste curso.

**3. Seu usuário.** Coloque seu nome, um nome para o servidor (`servidor` está bom), seu usuário (em minúsculas e
sem acentos, por exemplo `alumna`) e uma senha de que você se lembre. É uma máquina de prática que só se vê a partir do
seu computador, mas a senha é sua do mesmo jeito: não a reutilize de outra conta.

**4. A que mais se esquece: «Install OpenSSH server».** Na tela do SSH, a caixinha vem **desligada**.
Desça até ela e marque-a com a **barra de espaço**; tem de aparecer `[X]`. Se você não a marcar, não há servidor de SSH
e o passo 4 não funciona.

Na tela de *snaps* em destaque, não marque nenhum.

A instalação leva **cerca de 4 minutos**. Quando disser *Reboot now*, aperte. Se reclamar de que não consegue ejetar o
disco de instalação, remova-o pelo menu da janela (Devices → Optical Drives) e aperte Enter.

Em **cerca de um minuto** aparece a tela de login:

```
servidor login:
```

Digite seu usuário e sua senha (a senha não aparece enquanto você a digita; é normal). Você já está dentro **através
do console**.

> **[Búlgaro]** O instalador não traz búlgaro na sua lista de idiomas. Escolha English; todo o resto é igual.

> **[Linux]** Se o seu computador tem **inicialização segura** (*Secure Boot*) ativada, pode acontecer de o VirtualBox
> se instalar mas nenhuma máquina virtual iniciar, porque o sistema não deixa carregar uma peça do VirtualBox que não
> reconhece. Como resolver isso está sendo medido; esta nota é completada antes de publicar o curso.

---

## Passo 4 · Entre por SSH

Agora entre do mesmo jeito que se entra em um servidor de verdade: a partir de outra máquina, pela rede. Deixe a janela do
console aberta e, no terminal do **seu computador**, digite:

```bash
ssh -p 2222 alumna@127.0.0.1
```

Troque `alumna` pelo seu usuário. `-p 2222` é a porta que você abriu no passo 2; o VirtualBox a manda para a 22 da
máquina virtual.

Na primeira vez ele pergunta se você confia na impressão digital do servidor. Digite `yes` somente se o comando disser `127.0.0.1`
e a porta `2222`, e você tiver acabado de criar esta máquina virtual. Depois, sua senha. Se um dia aparecer um aviso de
que a impressão digital **mudou**, digite `no` e vá a «Não funcionou?».

Já dentro, pergunte a ele quem ele é:

```bash
cat /etc/os-release
```

Tem de dizer `Ubuntu 26.04.1 LTS`. Compare com a sua previsão do passo 2: você entrou em `127.0.0.1`, porta `2222`.

Veja também a memória:

```bash
free -m
```

Você deu 2048 MB. No Mac do teste, o total disse **1498**; anote o seu, pode variar. Que o total seja
menor do que o que você deu é normal, e na lição 09 você vê como se lê esta tabela.

**Se não entrar:**

| O que você vê | O mais provável |
|---|---|
| `Connection refused` | Você não marcou o OpenSSH no passo 3, ou a máquina virtual ainda está iniciando |
| `Connection timed out` | Falta o redirecionamento do passo 2 (ele se coloca com a máquina virtual desligada) |
| `Permission denied` | Usuário ou senha; lembre-se de que o usuário vai em minúsculas |

Se você não marcou o OpenSSH: entre pelo console e digite à mão `sudo apt install openssh-server`.

> 📝 **Preveja.** Este comando muda o acesso por SSH. Escreva o que você acha que ele instala e de onde você vai poder
> entrar depois. (Ele instala o servidor de SSH dentro da sua máquina virtual; você continua entrando somente por
> `127.0.0.1`, porta `2222`.) Depois, volte a testar apenas `ssh -p 2222 seu-usuario@127.0.0.1`.

---

## Passo 5 · Corte a rede e entre pelo console

Agora você vai fazer, de propósito e sem risco, o que aconteceu com o Diego: deixar o servidor sem rede. Assim você vai saber,
com os seus próprios olhos, qual porta se fecha e qual não.

Antes de cortar, prepare o lugar: deixe aberta a sua sessão de SSH do passo 4 e abra **outro terminal no seu
computador** (outra janela ou aba). Nesse segundo terminal, não dentro do SSH, desconecte o cabo de rede virtual:

```bash
VBoxManage controlvm servidor setlinkstate1 off
```

> 📝 **Preveja.** Este comando muda a rede: escreva-o à mão. Escreva duas linhas: o que acontece com a sua sessão de
> SSH e o que acontece com a janela do console.

Agora teste as duas portas:

1. **SSH.** No segundo terminal tente uma sessão nova, com um limite de cinco segundos para não ficar
   esperando:
   ```bash
   ssh -o ConnectTimeout=5 -p 2222 alumna@127.0.0.1
   ```
   **Não conecta.** A primeira janela, a que você já tinha aberta, deixa de responder: não a feche ainda.
2. **Console.** Vá à janela da máquina virtual. Se você vir o seu prompt, já está dentro desde o passo 3; se vir
   `servidor login:`, digite seu usuário e sua senha. **Você entra sem problema.**

Do console, veja a rede:

```bash
ip a
```

Procure a sua interface de rede (a que não se chama `lo`). Vai dizer `NO-CARRIER` e `DOWN`: não há cabo. O servidor
continua vivo, você continua dentro, e a rede não existe. **Essa é a sua saída de emergência.**

Volte a conectar o cabo, a partir do segundo terminal do seu computador:

```bash
VBoxManage controlvm servidor setlinkstate1 on
```

> 📝 **Preveja.** Também muda a rede: escreva-o à mão. O que você acha que acontece com a sessão congelada e com uma
> nova?

Espere alguns segundos e confira que o SSH volta a entrar. Se a sessão congelada não se recuperar, feche-a com
**Enter**, depois `~` e depois `.` (nessa ordem), e abra uma nova.

> **[Mac]** O console da janela é o único que existe: em máquinas virtuais Arm, o VirtualBox não oferece porta
> serial. Para este curso não é necessária outra.

---

## Passo 6 · Tire uma foto e volte a ela

Um instantâneo guarda o disco, a memória e o estado completo da máquina virtual. O VirtualBox não limita
quantos você tira, mas cada um ocupa espaço em disco.

**Tire a foto** com a máquina virtual ligada (leva alguns segundos):

```bash
VBoxManage snapshot servidor take limpia --description "Recién instalado, antes de tocar nada"
```

**Quebre algo de propósito.** Entre por SSH e crie um arquivo de teste:

```bash
echo "esto no debería sobrevivir" > ~/prueba.txt
ls ~
```

O `prueba.txt` está lá.

**Volte à foto.** Restaurar descarta **tudo** o que mudou desde que você tirou `limpia`: não só o
`prueba.txt`. Se você quisesse conservar o estado de agora, tiraria antes outro instantâneo (por exemplo,
`antes-de-restaurar`). Aqui não é preciso: o que há é descartável.

> 📝 **Preveja.** Restaurar apaga mudanças: escreva os comandos à mão. Antes, escreva que arquivo vai se perder e
> confirme que `limpia` é a foto que você quer.

Este é o procedimento que foi medido: feche sua sessão de SSH (`exit`), desligue a máquina virtual, restaure e
volte a iniciar.

```bash
VBoxManage controlvm servidor poweroff
VBoxManage snapshot servidor restore limpia
VBoxManage startvm servidor --type gui
```

`poweroff` é como puxar a tomada: o que não tinha sido escrito no disco se perde. Nesta máquina de
prática, que você vai restaurar de qualquer jeito, não importa. Um servidor de verdade nunca se desliga assim: desliga-se por
dentro, e isso você vê na lição 05.

Como você tirou `limpia` com a máquina ligada, a foto guardou também a memória dela. Ao iniciar, a máquina virtual
**continua do momento da foto**, com a sessão que tinha aberta no console: pode ser que você não veja a tela
de login, e sim o seu prompt. Ali mesmo, ou entrando por SSH, procure o arquivo:

```bash
ls ~
```

O `prueba.txt` já não existe. Nunca aconteceu.

Você também pode fazer isso pela janela do VirtualBox, na aba **Snapshots**: **Take** e
**Restore**. Os comandos servem para fazê-lo igual de rápido quando você estiver com pressa.

**A regra para o resto do curso:** antes de mexer na rede, no SSH, no firewall ou nas permissões, **tire um
instantâneo com um nome que diga o que você vai fazer** (`antes-de-firewall`, `antes-de-netplan`). Se algo der errado,
você volta a uma foto conhecida em minutos, em vez de reconstruir o servidor.

---

## Passo 7 · SSH ou console?

Você já conhece as duas portas. Elas não são intercambiáveis:

| | SSH | Console |
|---|---|---|
| Depende da rede | Sim | Não |
| Para que serve | O trabalho de todos os dias | As emergências e o que corta a rede |
| Copiar e colar, várias janelas | Sim, a partir do seu terminal | Limitado |
| Funciona se você errar com o firewall | Não | Sim |
| Em um servidor de verdade | Sempre está | Quem dá é o provedor, às vezes tarde ou com custo |

**Você trabalha por SSH. O console é a porta que você mantém de reserva** para quando o SSH se fecha.

E um hábito que você vai usar na lição 07: quando mudar algo do SSH, **deixe aberta uma sessão que já
funciona** e teste a mudança a partir de uma segunda. Se a segunda não entrar, a primeira continua ali para desfazer.

---

## Como se comprova

| Objetivo | O que tem de acontecer |
|---|---|
| 0.1 Criar e entrar por SSH | `ssh -p 2222 seu-usuario@127.0.0.1` entra, e `cat /etc/os-release` diz Ubuntu 26.04 |
| 0.2 Console e instantâneo | Com a rede cortada você entra pelo console; o instantâneo `limpia` existe, e ao restaurá-lo o `prueba.txt` desaparece |
| 0.3 SSH ou console | A revisão abaixo: 4 de 5 |

**Confira com o `verifica`.** Ele revisa tudo isto a partir do computador, sem entrar no console. Fica na pasta do
curso: se ainda não estiver no computador, baixe-a com `git clone https://github.com/HabilMX/curso-sysadmin-linux.git`
ou, sem git, nessa mesma página, com **Code → Download ZIP** (ao descompactar, a pasta se chama
`curso-sysadmin-linux-main`). Entre na pasta com `cd` e, no terminal **do computador** (não
dentro da máquina virtual), rode:

```bash
bash verifica 00 nome-de-usuario
```

Troque `nome-de-usuario` pelo usuário criado no passo 3. O `verifica` só lê: não cria, não apaga e não muda nada.
Confere que o VirtualBox e a máquina virtual `servidor` existem, que o adaptador está em NAT com o redirecionamento de
`127.0.0.1:2222` para a 22, que a máquina está ligada e com o cabo de rede conectado, e que o instantâneo `limpia`
existe. No final, entra **uma vez** por SSH (pede a senha) para ver que é o Ubuntu 26.04 e que o `prueba.txt` já não
existe. Para não escrever nada no computador, só entra se o computador já conhece a impressão digital do servidor, a
que você aceitou com `yes` no passo 4. Cada linha diz o que mediu e, se algo sair em vermelho, qual passo repetir. As mensagens estão em espanhol,
como os nomes `servidor` e `limpia`.

> **[Windows]** Rode no *Git Bash*, que vem junto com o Git para Windows. Ainda sem medir no Windows.

O `verifica` confere os objetivos 0.1 e 0.2. A revisão (0.3) e as suas previsões, você confere com «Compare suas
respostas».

Há duas coisas que o `verifica` não consegue ver, porque já aconteceram: essas se marcam à mão.

- [ ] Com `setlinkstate1 off`, o SSH não conectou e o console sim (passo 5).
- [ ] O `prueba.txt` foi criado antes de restaurar `limpia`, e depois já não estava lá (passo 6).

**Deixe a máquina virtual como está.** A lição 01 começa daqui.

### Não funcionou?

| O que aparece | Causa provável | O que fazer |
|---|---|---|
| `VBoxManage: command not found` | **[Mac]** O instalador não o deixa no caminho dos comandos (medido) | Use o caminho completo: `/Applications/VirtualBox.app/Contents/MacOS/VBoxManage` |
| `Connection timed out` ou `Connection refused` ao entrar por SSH | A máquina virtual está desligada, falta o redirecionamento do passo 2, ou o OpenSSH não foi instalado | Olhe a janela da máquina virtual; repita o passo 2; se faltar o OpenSSH, o resgate do passo 4 |
| `REMOTE HOST IDENTIFICATION HAS CHANGED` | A impressão digital do servidor mudou: acontece se você recriou a máquina virtual | Digite `no`. Confirme no console que é a sua máquina recém-recriada e só então apague essa entrada com `ssh-keygen -R "[127.0.0.1]:2222"` |
| O console não pede usuário | A sessão do console já estava aberta (também depois de restaurar) | Você já está dentro: digite o seu comando |

---

## Seus exercícios

1. **Uma foto antes da mudança** (sem IA). Tire um instantâneo chamado `antes-del-ejercicio`. Crie três arquivos
   com os nomes que quiser. Volte a `antes-del-ejercicio` e confira que os três desapareceram. Escreva em
   uma linha o que se perde ao restaurar, além dos três arquivos.
2. **Preveja e confira** (sem IA). Com a rede cortada (`setlinkstate1 off`), escreva primeiro o que você acha que
   responde `ping -c 3 ubuntu.com` a partir do console. Rode-o e compare. Volte a conectar a rede.
3. **O que a sua máquina virtual sabe de si mesma.** Por SSH, rode `hostname`, `whoami`, `uptime` e `df -h /`. Escreva
   o que cada um respondeu, em uma linha, com suas palavras. Não adivinhe: se um dado você não entende, anote-o como
   pergunta; você o resolve nas lições 02 e 09.

**Revisão.** Para cada situação escreva **SSH ou console, e uma razão de uma frase**. Você passa se acertar 4 de 5
e, em cada acerto, a sua razão nomear o que decide: se há rede, se você precisa copiar e colar ou várias janelas, ou se
é a porta de emergência.

1. Você vai instalar um pacote e quer copiar o comando desta lição.
2. Você acabou de ativar o firewall e a sua sessão de SSH congelou.
3. Você mudou o endereço IP do servidor e já não sabe qual ficou.
4. Você precisa revisar dez arquivos de configuração, um por um, em duas janelas.
5. Você desativou a entrada com senha e a sua chave de SSH não funciona.

---

## Para fechar

O Diego não precisava escrever melhor os comandos; precisava de uma segunda porta e de uma foto de antes. Você já tem
as duas, e as construiu antes de precisar delas: a saída de emergência se prepara antes da mudança.

O que você leva daqui:

- Um servidor não tem tela: entra-se nele por **SSH**, que depende da rede.
- O **console** não depende da rede: neste curso é a sua porta de reserva. Em um servidor real, confira que
  console de emergência o provedor lhe dá.
- Antes de mudar a rede, o SSH, o firewall ou as permissões: **um instantâneo com nome**.
- Um comando que corta a rede **se escreve à mão e se prevê** antes de apertar Enter.

Na lição 01 você aprende a ler, cortar e reconfigurar com segurança a rede que a sua máquina virtual já traz. Você vai
cortar uma interface a partir do console, de propósito, e prever o que acontece com a sua sessão de SSH antes de fazê-lo.

---

## Compare as respostas

**Passo 2, previsão.** Você se conecta a `127.0.0.1`, porta `2222`. O VirtualBox a manda para a 22 da máquina virtual.

**Passo 5, previsão.** A sessão de SSH congela e uma nova não conecta, porque o SSH viaja pela rede. O console
continua funcionando, porque é a tela da máquina virtual e não usa a rede.

**Exercício 1.** Perde-se **tudo** o que mudou desde a foto: arquivos, pacotes, configuração e a sessão que
você tinha. Se quisesse conservar algo, tiraria antes outro instantâneo.

**Exercício 2.** O `ping` não chega: sem cabo não há saída. Conforme o momento, você verá que ele não encontra o nome ou que
a rede não é alcançada. As duas respostas dizem o mesmo: não há rede.

**Revisão.** 1, SSH: a rede funciona e você precisa copiar e colar. 2, console: o SSH viaja pela rede e o firewall
acaba de lhe fechar a passagem; o console não depende da rede. 3, console: sem saber o endereço não há aonde
se conectar pela rede. 4, SSH: é trabalho de todos os dias e você precisa de várias janelas. 5, console: a porta do
SSH já não deixa você passar, então você entra pela de emergência.

---

## Por que o VirtualBox e não outra ferramenta

Antes de escrever esta lição revisamos cinco formas de criar a máquina virtual contra o que o curso precisa:
que funcione igual em Mac, Linux e Windows, que tenha console sem rede, instantâneos e um segundo disco, que seja
mantida e que seja gratuita e livre.

| Ferramenta | Por que não |
|---|---|
| **Multipass** | Muito fácil de usar, mas não permite adicionar um segundo disco e não tem console: se você cortar a rede, não há forma normal de entrar |
| **Lima** | Sem console interativo, sem suporte real no Windows, e no Mac os instantâneos dele não funcionam com a opção que vem por padrão |
| **UTM** | Excelente, mas só existe para Mac |
| **QEMU direto** | Cumpre tudo, mas o comando é diferente em cada sistema e não tem interface: demais para começar |

O VirtualBox é a que escolhemos: cumpre os requisitos segundo a documentação dele e o caminho no Mac já foi medido; Linux
e Windows se medem antes de publicar. O detalhe está no research da lição.

---

## Fontes da lição

1. Canonical, «Canonical releases Ubuntu 26.04 LTS Resolute Raccoon», 23 de abril de 2026.
   https://ubuntu.com/blog/canonical-releases-ubuntu-26-04-lts-resolute-raccoon
2. Ubuntu, «Release cycle»: suporte padrão até maio de 2031. https://ubuntu.com/about/release-cycle
3. Ubuntu, imagens do Ubuntu Server 26.04 para PC (amd64): https://releases.ubuntu.com/26.04/ ; e para Arm
   (arm64): https://cdimage.ubuntu.com/ubuntu/releases/26.04/release/
4. Oracle, *Oracle VirtualBox User Manual* (versão 7.2): sistemas hospedeiros, máquinas virtuais Arm («Virtual
   machines must use an Arm-based guest operating system»), sem instalação autônoma nem porta serial em Arm,
   redirecionamento de portas NAT, instantâneos («imposes no limits on the number of snapshots») e `VBoxManage`.
   https://www.virtualbox.org/manual/UserManual.html
5. VirtualBox, «Changelog»: versão 7.2.22, 20 de outubro de 2026. https://www.virtualbox.org/wiki/Changelog
6. VirtualBox, «Licensing FAQ»: o pacote base é GPL versão 3. https://www.virtualbox.org/wiki/Licensing_FAQ
7. Multipass, documentação: o disco só cresce («The disk size can only be increased»), sem segundo disco.
   https://documentation.ubuntu.com/multipass/latest/
8. Lima, FAQ: «You have to use limactl shell <INSTANCE> (or lima) instead of the video console».
   https://lima-vm.io/docs/faq/

Medição própria: a lição foi seguida por completo em um Mac com Apple silicon em 21 de novembro de 2026, com
VirtualBox 7.2.22 e `ubuntu-26.04.1-live-server-arm64.iso`. Os tempos (instalador em ~20 s, instalação de ~4 min,
primeira inicialização em ~1 min), os tropeços do instalador e o resultado de cada passo saem dessa medição.

Regras do curso, sem fonte externa:

- «Todo comando que muda a rede, o acesso SSH ou as permissões, ou que apaga algo, se escreve à mão e se prevê»:
  existe porque um comando copiado sem ser entendido é o que derruba um servidor.
- «Antes de uma mudança arriscada, um instantâneo com nome»: existe para que errar custe minutos e não dias.

---

## O que a Hábil faz

Na Hábil operamos e modernizamos a infraestrutura onde rodam sistemas que não podem falhar: servidores,
redes, backups e deploys, com a mesma disciplina desta lição —uma saída de emergência antes de cada
mudança— aplicada à produção. Se a equipe da empresa tem servidores em que ninguém se atreve a mexer, vamos conversar: a primeira
conversa é sem custo. https://www.habil.mx/pt/
