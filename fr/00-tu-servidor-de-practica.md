# Leçon 00 — Ton serveur d'entraînement

**Par Dorian Chávez, fondateur de Hábil et architecte d'intégration.**

**Avant de lire, cinq mots.** Une ligne chacun ; les autres arrivent à l'étape où ils servent.

- **Serveur :** un ordinateur qui existe pour rendre service à d'autres. Il n'a presque jamais d'écran ni de clavier :
  on y entre depuis une autre machine.
- **Machine virtuelle :** un ordinateur complet qui vit à l'intérieur d'un programme sur ton ordinateur. Elle a son
  propre disque, sa propre mémoire et son propre système d'exploitation, et si tu la casses, tu la jettes et tu en
  fais une autre.
- **SSH :** la façon normale d'entrer dans un serveur depuis un autre ordinateur. Il passe par le réseau.
- **Console :** l'écran de la machine virtuelle elle-même. Elle n'utilise pas le réseau ; c'est comme être assis
  devant le serveur.
- **Instantané :** une photo de toute la machine virtuelle à un moment donné. Si quelque chose tourne mal ensuite, tu
  reviens à la photo et c'est comme si rien ne s'était passé.

**Ce que tu en retires :** une machine virtuelle avec Ubuntu Server 26.04 qui est à toi et à personne d'autre ; tu
sais y entrer par SSH et par la console, et tu sais prendre un instantané et y revenir. Avec cela, tu peux te
tromper dans les treize leçons qui suivent sans craindre de rien perdre.

**Idée nouvelle de cette leçon (la seule qui est évaluée) :** un serveur n'a pas d'écran : on le crée, on l'éteint et
on y entre depuis une autre machine. Dans ce cours, tu as **deux portes** : SSH, qui dépend du réseau, et la
console, qui n'en dépend pas.

**Dans quel ordre :** tu télécharges le nécessaire (étape 1), tu crées la machine virtuelle (étape 2), tu installes
Ubuntu Server (étape 3), tu entres par SSH (étape 4), tu coupes le réseau et tu entres par la console (étape 5),
tu prends un instantané et tu y reviens (étape 6), et tu décides quand utiliser chaque porte (étape 7).

---

## La scène

*Scénario inventé.*

Vendredi, 23 h 40. Diego est responsable depuis trois semaines du serveur d'une boutique en ligne. On lui demande
quelque chose de simple : « ferme tous les ports sauf ceux du site web ». Il entre par SSH, écrit la règle du
pare-feu, l'active et appuie sur Entrée.

Le terminal se fige. Le curseur clignote. Il écrit autre chose et il ne se passe rien.

Diego vient de fermer tous les ports. **Y compris le 22, celui par lequel il entrait lui-même.** Le serveur est
toujours vivant, le site sert toujours des clients, et personne ne peut entrer pour réparer. Le serveur est dans un
centre de données à 400 kilomètres, et la console d'urgence de l'hébergeur n'ouvre que lundi.

Diego n'a pas mal écrit la commande : il a fait exactement ce que la commande disait. Ce qui lui a manqué, c'est
**une seconde porte**, une qui ne dépende pas du réseau qu'il allait fermer, et une photo du serveur d'avant le
changement pour y revenir.

Dans cette leçon, tu construis les deux avant de toucher à quoi que ce soit d'important. Dans la leçon 08, tu vas
fermer de vrais ports, et si quelque chose ne marche pas du premier coup, tu pourras revenir en quelques minutes à une
photo connue.

---

## Avant de commencer

**Ce dont tu as besoin :**

- Un ordinateur avec **8 Go de mémoire ou plus** et **environ 30 Go libres** sur le disque. C'est une estimation du
  cours, pas un minimum mesuré : la machine virtuelle utilise 2 Go de mémoire et grandit jusqu'à 20 Go de disque,
  l'image d'installation pèse presque 3 Go, et chaque instantané occupe de la place à part.
- Une connexion internet pour les deux téléchargements.
- L'autorisation d'installer des programmes sur ton ordinateur. S'il est à ton travail ou à ton école, demande avant.

**Avec quoi nous allons la créer : VirtualBox 7.2.** Il est gratuit, c'est un logiciel libre et il existe pour Mac,
Linux et Windows avec la même interface, donc la leçon est unique pour les trois (les différences sont signalées). Il
a les trois choses dont ce cours a besoin : une console qui ne dépend pas du réseau, des instantanés et la
possibilité d'ajouter un second disque (tu t'en sers dans la leçon 09). Nous avons examiné quatre autres outils avant
de choisir ; à la fin de la leçon, on explique pourquoi nous ne les utilisons pas.

**Pourquoi une machine virtuelle et pas un conteneur :** ce que tu apprends dans ce cours —le réseau de la machine,
l'horloge, le disque, les services qui démarrent tout seuls, le pare-feu— est justement ce qu'un conteneur emprunte à
l'ordinateur où il tourne. Dans un conteneur, tu ne pourrais pas le pratiquer.

**À quel point chaque chemin est testé.** Chaque étape est suivie sur une vraie machine avant la publication du cours.
Aujourd'hui, voici où l'on en est :

| Ton ordinateur | État de cette leçon |
|---|---|
| Mac avec Apple silicon (M1 et suivants) | ✅ **Mesuré** le 21 nov. 2026, une seule exécution, sur un Mac de 32 Go avec VirtualBox 7.2.22 et l'image arm64 : installation, SSH, console et instantané. La machine virtuelle a été créée avec des commandes (`VBoxManage`), pas avec la fenêtre **Nouvelle** (*New*) : les noms des champs de l'étape 2 sont vérifiés avant la publication |
| Linux sur un PC normal (Ubuntu, Mint et similaires) | ⏳ **Pas encore mesuré** : cela se mesure avant de publier le cours |
| Windows 11 | ⏳ **Pas encore mesuré** |

Là où une étape change selon ton ordinateur, la leçon te le dit avec une étiquette : **[Mac]**, **[Linux]** ou
**[Windows]**.

**Comment l'IA intervient ici.** D'abord tu prédis, tu fais et tu lis l'écran : le message exact est la première
preuve. Si quelque chose ne coïncide pas, tu peux demander à une IA de t'aider à **interpréter** le message, mais ne
colle pas de commandes qui changent le réseau ou SSH : celles-là s'écrivent à la main et se prédisent. Les exercices
marqués « sans IA » se font sans elle.

**Règle du cours, à partir d'aujourd'hui :** toute commande qui change le réseau, l'accès SSH ou les permissions, ou
qui supprime quelque chose, **s'écrit à la main et se prédit avant d'appuyer sur Entrée.** Prédire, c'est écrire,
en une ligne, ce que tu crois qui va se passer. Dans cette leçon, il y a cinq actions de ce genre (couper le réseau,
le reconnecter, installer le serveur SSH si besoin, restaurer un instantané et la redirection de port) ; tu les
reconnais parce qu'elles portent l'écriteau **Prédis**.

**Combien de temps :** environ 75 minutes la première fois, presque tout à attendre des téléchargements (estimé ; nous
l'ajusterons avec la première promotion d'élèves).

---

## Étape 1 · Télécharge VirtualBox et Ubuntu Server

**VirtualBox.** Va sur la page de téléchargements, https://www.virtualbox.org/wiki/Downloads , et télécharge le paquet
de la version 7.2 pour ton système. Tu n'as pas besoin de l'*Extension Pack* : c'est une autre licence et ce cours ne
l'utilise pas.

- **[Mac]** Le paquet pour « macOS / Apple Silicon hosts ».
- **[Linux]** Le paquet de ta distribution, dans la liste « Linux distributions ».
- **[Windows]** Le paquet « Windows hosts ».

Installe-le comme n'importe quel programme.

**Ubuntu Server 26.04 LTS.** C'est la version à support long sortie le 23 avril 2026 ; elle a des mises à jour de
sécurité standard jusqu'en mai 2031. L'image d'installation change selon le type de processeur de ton ordinateur :

| Ton ordinateur | Image | Où |
|---|---|---|
| **[Mac]** Apple silicon (arm64) | `ubuntu-26.04.1-live-server-arm64.iso` | https://cdimage.ubuntu.com/ubuntu/releases/26.04/release/ |
| **[Linux]** et **[Windows]** sur PC (x86_64) | `ubuntu-26.04.1-live-server-amd64.iso` | https://releases.ubuntu.com/26.04/ |

⚠️ Celle du Mac n'est **pas** sur `releases.ubuntu.com` ; elle est sur `cdimage.ubuntu.com`. Si tu télécharges celle du PC
sur un Mac avec Apple silicon, la machine virtuelle ne démarre pas : sur ces Mac, VirtualBox ne fait tourner que des
systèmes conçus pour les processeurs Arm.

**Vérifie que le téléchargement est arrivé complet.** Sur la même page, il y a le fichier `SHA256SUMS`, avec l'« empreinte »
de chaque image. Calcule l'empreinte de la tienne et compare-la :

```bash
shasum -a 256 ubuntu-26.04.1-live-server-arm64.iso     # [Mac]
sha256sum ubuntu-26.04.1-live-server-amd64.iso         # [Linux]
```

```powershell
Get-FileHash ubuntu-26.04.1-live-server-amd64.iso      # [Windows], en PowerShell
```

Les deux empreintes doivent être **identiques, lettre par lettre**. Si une seule change, le téléchargement s'est
interrompu ou s'est corrompu : supprime-le et télécharge-le de nouveau. Installer depuis une image abîmée donne des
erreurs étranges en pleine installation, et un téléchargement incomplet fait partie des premières causes à écarter.

---

## Étape 2 · Crée la machine virtuelle

Ouvre VirtualBox et appuie sur **Nouvelle** (*New*). Remplis-la ainsi. Attention : cet écran n'a été mesuré que sur le
Mac et par des commandes ; si, sur ton système, un nom ne coïncide pas, ne devine pas : cherche le champ qui fait la même
chose et, dans le doute, laisse la valeur proposée.

| Champ | Ce que tu mets | Pourquoi |
|---|---|---|
| Nom | `servidor` | Tu vas l'écrire dans les commandes ; court et sans espaces |
| Image ISO | Celle que tu as téléchargée à l'étape 1 | C'est le « disque d'installation » |
| Type et version | Linux, Ubuntu 64 bits (**[Mac]** « Ubuntu (ARM 64-bit) ») | VirtualBox règle le reste selon cela |
| Installation sans surveillance (*Install OS Using Unattended Installation*) | **Décochée** (ou « Skip » coché, selon la façon dont elle apparaît) | Tu vas parcourir l'installateur toi-même ; ainsi tu le comprends (**[Mac]** sur Arm, l'installation sans surveillance n'existe pas et l'option peut ne pas apparaître) |
| Mémoire | **2048 Mo** | Suffisant pour tout le cours |
| Processeurs | **2** | |
| EFI | **Activé** | C'est la configuration mesurée sur le Mac et celle qu'utilise le cours |
| Disque dur | **Nouveau, 20 Go** | Il grandit à mesure que tu l'utilises ; il ne réserve pas les 20 Go dès le début |

Appuie sur **Terminer**. Ne la démarre pas encore. Dans sa configuration, **Réseau → Adaptateur 1** (*Network → Adapter 1*)
doit indiquer **NAT** (c'est ce qu'elle propose) ; ne choisis pas *Accès par pont* (*Bridged Adapter*), qui la
placerait sur le réseau de ta maison ou de ton bureau.

**Ouvre la seconde porte avant d'en avoir besoin : la redirection de port pour SSH.** Ta machine virtuelle va se trouver
sur un réseau privé que VirtualBox monte pour elle (cela s'appelle NAT). Depuis ton ordinateur, on ne la voit pas, sauf
si tu dis à VirtualBox : « ce qui arrive au port 2222 de mon ordinateur, envoie-le au port 22 de la machine
virtuelle ». Le 22 est le port de SSH.

Avec la machine virtuelle **éteinte**, dans le terminal de ton ordinateur (sous **[Windows]**, PowerShell) :

```bash
VBoxManage modifyvm servidor --natpf1 "guestssh,tcp,127.0.0.1,2222,,22"
```

> 📝 **Prédis.** Cette commande change le réseau : écris-la à la main. Avant d'appuyer sur Entrée, écris en une ligne à
> quelle adresse et à quel port tu vas te connecter ensuite pour entrer par SSH. La réponse est à l'étape 4.

`127.0.0.1` veut dire « seulement depuis cet ordinateur-ci ». Ainsi, personne d'autre sur ton réseau ne peut frapper à
la porte de ton serveur d'entraînement.

> **[Mac]** Si le terminal répond `command not found: VBoxManage`, VirtualBox est bel et bien installé : utilise le
> chemin complet, `/Applications/VirtualBox.app/Contents/MacOS/VBoxManage`, à la place de `VBoxManage` (mesuré le
> 21 nov. 2026 sur le Mac du test).

> **[Windows]** Si `VBoxManage` « n'est pas reconnu comme une commande », il est installé mais pas dans le chemin.
> Cherche-le dans le dossier où VirtualBox a été installé (pas encore mesuré sous Windows).

---

## Étape 3 · Installe Ubuntu Server

Sélectionne `servidor` et appuie sur **Démarrer**. Une fenêtre s'ouvre : cette fenêtre **est la console** de ta machine
virtuelle. En 20 secondes environ, l'installateur apparaît. Ici, pas de souris : tu te déplaces avec les flèches, **Tab**
pour changer de champ, la **barre d'espace** pour cocher et **Entrée** pour accepter.

La plupart des écrans s'acceptent tels quels. Ces quatre-là, non :

**1. Langue.** Choisis ta langue si elle apparaît dans la liste de l'installateur ; sinon, choisis English. Tu
remarqueras que **plusieurs écrans restent en anglais** (réseau, proxy, miroir, disque, Ubuntu Pro et *snaps*). Ce
n'est pas une erreur de ta part : l'installateur est ainsi.

**2. Clavier : celui de ton clavier physique, pas celui de ta langue.** Si ton clavier est le mexicain, choisis **Latin
American**. Si tu en choisis un autre, l'installateur ne se plaint pas, mais les symboles sortent changés : quand nous
l'avons mesuré, le `;` est sorti comme `ñ` et le `-` est sorti comme `'`. Tu vas écrire beaucoup de symboles dans ce
cours.

**3. Ton utilisateur.** Mets ton nom, un nom pour le serveur (`servidor` convient), ton nom d'utilisateur (en minuscules
et sans accents, par exemple `alumna`) et un mot de passe dont tu te souviendras. C'est une machine d'entraînement qui
ne se voit que depuis ton ordinateur, mais le mot de passe reste le tien : ne le réutilise pas d'un autre compte.

**4. Celle qu'on oublie le plus : « Install OpenSSH server ».** Sur l'écran de SSH, la case est **décochée**. Descends
jusqu'à elle et coche-la avec la **barre d'espace** ; on doit voir `[X]`. Si tu ne la coches pas, il n'y a pas de
serveur SSH et l'étape 4 ne marche pas.

Sur l'écran des *snaps* proposés, n'en coche aucun.

L'installation dure **environ 4 minutes**. Quand elle affiche *Reboot now*, appuie dessus. Si elle se plaint de ne pas
pouvoir éjecter le disque d'installation, retire-le depuis le menu de la fenêtre (Devices → Optical Drives) et
appuie sur Entrée.

En **environ une minute**, l'écran de connexion apparaît :

```
servidor login:
```

Écris ton nom d'utilisateur et ton mot de passe (le mot de passe ne s'affiche pas pendant que tu l'écris ; c'est
normal). Tu es maintenant dedans **à travers la console**.

> **[Bulgare]** L'installateur n'a pas le bulgare dans sa liste de langues. Choisis English ; tout le reste est
> pareil.

> **[Linux]** Si ton ordinateur a le **démarrage sécurisé** (*Secure Boot*) activé, il peut arriver que VirtualBox
> s'installe mais qu'aucune machine virtuelle ne démarre, parce que le système ne laisse pas charger un composant de
> VirtualBox qu'il ne reconnaît pas. La façon de le résoudre est en cours de mesure ; cette note sera complétée avant
> la publication du cours.

---

## Étape 4 · Entre par SSH

Maintenant, entre comme on entre dans un vrai serveur : depuis une autre machine, par le réseau. Laisse la fenêtre de
la console ouverte et, dans le terminal de **ton ordinateur**, écris :

```bash
ssh -p 2222 alumna@127.0.0.1
```

Remplace `alumna` par ton nom d'utilisateur. `-p 2222` est le port que tu as ouvert à l'étape 2 ; VirtualBox l'envoie
au 22 de la machine virtuelle.

La première fois, il te demande si tu fais confiance à l'empreinte du serveur. Écris `yes` seulement si la commande
dit `127.0.0.1` et le port `2222`, et que tu viens de créer cette machine virtuelle. Ensuite, ton mot de passe. Si un
jour un avertissement apparaît disant que l'empreinte a **changé**, écris `no` et va à « Ça ne marche pas ? ».

Une fois dedans, demande-lui qui il est :

```bash
cat /etc/os-release
```

Il doit dire `Ubuntu 26.04.1 LTS`. Compare avec ta prédiction de l'étape 2 : tu es entré à `127.0.0.1`, port `2222`.

Regarde aussi la mémoire :

```bash
free -m
```

Tu lui as donné 2048 Mo. Sur le Mac du test, le total a indiqué **1498** ; note le tien, il peut varier. Il est normal
que le total soit inférieur à ce que tu lui as donné, et dans la leçon 09 tu verras comment on lit ce tableau.

**S'il ne te laisse pas entrer :**

| Ce que tu vois | Le plus probable |
|---|---|
| `Connection refused` | Tu n'as pas coché OpenSSH à l'étape 3, ou la machine virtuelle est encore en train de démarrer |
| `Connection timed out` | La redirection de l'étape 2 manque (elle se met avec la machine virtuelle éteinte) |
| `Permission denied` | Nom d'utilisateur ou mot de passe ; rappelle-toi que le nom d'utilisateur est en minuscules |

Si tu n'as pas coché OpenSSH : entre par la console et écris à la main `sudo apt install openssh-server`.

> 📝 **Prédis.** Cette commande change l'accès par SSH. Écris ce que tu crois qu'elle installe et d'où tu pourras
> entrer ensuite. (Elle installe le serveur SSH à l'intérieur de ta machine virtuelle ; toi, tu continues d'entrer
> seulement par `127.0.0.1`, port `2222`.) Ensuite, reteste seulement `ssh -p 2222 ton-utilisateur@127.0.0.1`.

---

## Étape 5 · Coupe le réseau et entre par la console

Maintenant, tu vas faire, exprès et sans risque, ce qui est arrivé à Diego : laisser le serveur sans réseau. Ainsi tu
sauras, de tes propres yeux, quelle porte se ferme et laquelle non.

Avant de couper, prépare le terrain : laisse ouverte ta session SSH de l'étape 4 et ouvre **un autre terminal sur ton
ordinateur** (une autre fenêtre ou un autre onglet). Dans ce second terminal, pas dans SSH, débranche le câble réseau
virtuel :

```bash
VBoxManage controlvm servidor setlinkstate1 off
```

> 📝 **Prédis.** Cette commande change le réseau : écris-la à la main. Écris deux lignes : ce qui arrive à ta session
> SSH, et ce qui arrive à la fenêtre de la console.

Maintenant, essaie les deux portes :

1. **SSH.** Dans le second terminal, essaie une nouvelle session, avec une limite de cinq secondes pour ne pas rester
   à attendre :
   ```bash
   ssh -o ConnectTimeout=5 -p 2222 alumna@127.0.0.1
   ```
   **Elle ne se connecte pas.** La première fenêtre, celle que tu avais déjà ouverte, cesse de répondre : ne la
   ferme pas encore.
2. **Console.** Va à la fenêtre de la machine virtuelle. Si tu vois ton invite, tu es déjà dedans depuis l'étape 3 ;
   si tu vois `servidor login:`, écris ton nom d'utilisateur et ton mot de passe. **Tu entres sans problème.**

Depuis la console, regarde le réseau :

```bash
ip a
```

Cherche ton interface réseau (celle qui ne s'appelle pas `lo`). Elle va indiquer `NO-CARRIER` et `DOWN` : il n'y a
pas de câble. Le serveur est toujours vivant, tu es toujours dedans, et le réseau n'existe pas. **C'est ta sortie de
secours.**

Reconnecte le câble, depuis le second terminal de ton ordinateur :

```bash
VBoxManage controlvm servidor setlinkstate1 on
```

> 📝 **Prédis.** Cela change aussi le réseau : écris-le à la main. Que crois-tu qu'il arrive à la session figée, et à
> une nouvelle ?

Attends quelques secondes et vérifie que SSH entre de nouveau. Si la session figée ne se rétablit pas, ferme-la avec
**Entrée**, puis `~` puis `.` (dans cet ordre), et ouvres-en une nouvelle.

> **[Mac]** La console de la fenêtre est la seule qui existe : sur les machines virtuelles Arm, VirtualBox n'offre pas
> de port série. Pour ce cours, tu n'en as pas besoin d'autre.

---

## Étape 6 · Prends une photo et reviens-y

Un instantané enregistre le disque, la mémoire et l'état complet de la machine virtuelle. VirtualBox ne limite pas le
nombre que tu en prends, mais chacun occupe de l'espace disque.

**Prends la photo** avec la machine virtuelle allumée (cela prend quelques secondes) :

```bash
VBoxManage snapshot servidor take limpia --description "Recién instalado, antes de tocar nada"
```

**Casse quelque chose exprès.** Entre par SSH et crée un fichier de test :

```bash
echo "esto no debería sobrevivir" > ~/prueba.txt
ls ~
```

`prueba.txt` est là.

**Reviens à la photo.** Restaurer annule **tout** ce qui a changé depuis que tu as pris `limpia` : pas seulement
`prueba.txt`. Si tu voulais conserver l'état actuel, tu prendrais d'abord un autre instantané (par exemple,
`antes-de-restaurar`). Ici, ce n'est pas nécessaire : ce qui s'y trouve est jetable.

> 📝 **Prédis.** Restaurer supprime des changements : écris les commandes à la main. Avant, écris quel fichier va être
> perdu et confirme que `limpia` est bien la photo que tu veux.

Voici la procédure qui a été mesurée : ferme ta session SSH (`exit`), éteins la machine virtuelle, restaure et
redémarre-la.

```bash
VBoxManage controlvm servidor poweroff
VBoxManage snapshot servidor restore limpia
VBoxManage startvm servidor --type gui
```

`poweroff` revient à débrancher le courant : ce qui n'avait pas été écrit sur le disque est perdu. Sur cette machine
d'entraînement, que tu vas de toute façon restaurer, cela n'a pas d'importance. Un vrai serveur ne s'éteint jamais ainsi :
il s'éteint de l'intérieur, et tu le vois dans la leçon 05.

Comme tu as pris `limpia` avec la machine allumée, la photo a aussi enregistré sa mémoire. Au démarrage, la machine
virtuelle **reprend depuis le moment de la photo**, avec la session qu'elle avait ouverte dans la console : il se
peut que tu ne voies pas l'écran de connexion, mais ton invite. Là même, ou en entrant par SSH, cherche le fichier :

```bash
ls ~
```

`prueba.txt` n'existe plus. Cela n'est jamais arrivé.

Tu peux aussi le faire depuis la fenêtre de VirtualBox, dans l'onglet **Instantanés** (*Snapshots*) : *Take* et
*Restore*. Les commandes te servent à le faire tout aussi vite quand tu es pressé.

**La règle pour le reste du cours :** avant de toucher au réseau, à SSH, au pare-feu ou aux permissions, **prends un
instantané avec un nom qui dit ce que tu vas faire** (`antes-de-firewall`, `antes-de-netplan`). Si quelque chose tourne
mal, tu reviens à une photo connue en quelques minutes, au lieu de reconstruire le serveur.

---

## Étape 7 · SSH ou console ?

Tu connais maintenant les deux portes. Elles ne sont pas interchangeables :

| | SSH | Console |
|---|---|---|
| Dépend du réseau | Oui | Non |
| À quoi elle sert | Le travail de tous les jours | Les urgences et ce qui coupe le réseau |
| Copier-coller, plusieurs fenêtres | Oui, depuis ton terminal | Limité |
| Marche si tu te trompes avec le pare-feu | Non | Oui |
| Sur un vrai serveur | Elle est toujours là | C'est l'hébergeur qui la donne, parfois en retard ou avec un coût |

**Tu travailles par SSH. La console est la porte que tu gardes en réserve** pour quand SSH se ferme.

Et une habitude que tu vas utiliser dans la leçon 07 : quand tu changes quelque chose dans SSH, **laisse ouverte une
session qui marche déjà** et teste le changement depuis une seconde. Si la seconde n'entre pas, la première est
toujours là pour l'annuler.

---

## Comment on vérifie

| Objectif | Ce qui doit se passer |
|---|---|
| 0.1 Créer et entrer par SSH | `ssh -p 2222 ton-utilisateur@127.0.0.1` entre, et `cat /etc/os-release` dit Ubuntu 26.04 |
| 0.2 Console et instantané | Avec le réseau coupé, tu entres par la console ; l'instantané `limpia` existe, et en le restaurant `prueba.txt` disparaît |
| 0.3 SSH ou console | La révision ci-dessous : 4 sur 5 |

**Vérifie avec `verifica`.** Il contrôle tout cela depuis ton ordinateur, sans passer par la console. Il se trouve
dans le dossier du cours : si tu ne l'as pas encore, récupère-le avec
`git clone https://github.com/HabilMX/curso-sysadmin-linux.git` ou, sans git, depuis cette même page avec
**Code → Download ZIP** (une fois décompressé, le dossier s'appelle `curso-sysadmin-linux-main`). Entre dans le
dossier avec `cd` et, dans le terminal de **ton ordinateur** (pas dans la machine
virtuelle), lance :

```bash
bash verifica 00 ton-utilisateur
```

Remplace `ton-utilisateur` par celui que tu as créé à l'étape 3. `verifica` ne fait que lire : il ne crée rien, ne
supprime rien et ne modifie rien. Il vérifie que VirtualBox et la machine virtuelle `servidor` existent, que
l'adaptateur est en NAT avec la redirection de `127.0.0.1:2222` vers le 22, que la machine est allumée avec son câble
réseau branché, et que l'instantané `limpia` existe. À la fin, il entre **une fois** par SSH (il te demande ton mot de
passe) pour voir que c'est bien Ubuntu 26.04 et que `prueba.txt` n'existe plus. Pour ne rien écrire sur ton ordinateur, il n'entre que si ton ordinateur connaît déjà l'empreinte du
serveur, celle que tu as acceptée avec `yes` à l'étape 4. Chaque ligne dit ce qu'il a mesuré et, si quelque chose
sort en rouge, quelle étape refaire. Ses messages sont en espagnol, comme les noms `servidor` et
`limpia`.

> **[Windows]** Lance-le dans *Git Bash*, qui s'installe avec Git pour Windows. Pas encore mesuré sous Windows.

`verifica` vérifie les objectifs 0.1 et 0.2. La révision (0.3) et tes prédictions, tu les vérifies toi-même avec
« Compare tes réponses ».

Il y a deux choses que `verifica` ne peut pas voir, parce qu'elles ont déjà eu lieu : celles-là, tu les coches toi-même.

- [ ] Avec `setlinkstate1 off`, SSH ne s'est pas connecté et la console, si (étape 5).
- [ ] Tu as créé `prueba.txt` avant de restaurer `limpia`, et ensuite il n'était plus là (étape 6).

**Laisse la machine virtuelle telle quelle.** La leçon 01 part d'ici.

### Ça ne marche pas ?

| Tu vois | Cause probable | Ce que tu fais |
|---|---|---|
| `VBoxManage: command not found` | **[Mac]** L'installateur ne le met pas dans le chemin des commandes (mesuré) | Utilise le chemin complet : `/Applications/VirtualBox.app/Contents/MacOS/VBoxManage` |
| `Connection timed out` ou `Connection refused` en entrant par SSH | La machine virtuelle est éteinte, la redirection de l'étape 2 manque, ou OpenSSH n'a pas été installé | Regarde la fenêtre de la machine virtuelle ; répète l'étape 2 ; si OpenSSH manque, le dépannage de l'étape 4 |
| `REMOTE HOST IDENTIFICATION HAS CHANGED` | L'empreinte du serveur a changé : cela arrive si tu as recréé la machine virtuelle | Écris `no`. Confirme sur la console que c'est bien ta machine fraîchement recréée, et seulement alors supprime cette entrée avec `ssh-keygen -R "[127.0.0.1]:2222"` |
| La console ne demande pas de nom d'utilisateur | La session de la console était déjà ouverte (aussi après une restauration) | Tu es déjà dedans : écris ta commande |

---

## Tes exercices

1. **Une photo avant le changement** (sans IA). Prends un instantané appelé `antes-del-ejercicio`. Crée trois
   fichiers avec les noms que tu veux. Reviens à `antes-del-ejercicio` et vérifie que les trois ont disparu. Écris en
   une ligne ce qui se perd en restaurant, en plus des trois fichiers.
2. **Prédis et vérifie** (sans IA). Avec le réseau coupé (`setlinkstate1 off`), écris d'abord ce que tu crois que
   `ping -c 3 ubuntu.com` répond depuis la console. Lance-le et compare. Reconnecte le réseau.
3. **Ce que ta machine virtuelle sait d'elle-même.** Par SSH, lance `hostname`, `whoami`, `uptime` et `df -h /`. Écris
   ce que chacun a répondu, en une ligne, avec tes mots. Ne devine pas : si une donnée t'échappe, note-la comme une
   question ; tu la résoudras dans les leçons 02 et 09.

**Révision.** Pour chaque situation, écris **SSH ou console, et une raison en une phrase**. Tu réussis si tu as juste à
4 sur 5 et que, dans chaque bonne réponse, ta raison nomme ce qui décide : s'il y a du réseau, si tu as besoin de
copier-coller ou de plusieurs fenêtres, ou si c'est la porte de secours.

1. Tu vas installer un paquet et tu veux copier la commande de cette leçon.
2. Tu viens d'activer le pare-feu et ta session SSH s'est figée.
3. Tu as changé l'adresse IP du serveur et tu ne sais plus laquelle est restée.
4. Tu dois examiner dix fichiers de configuration, un par un, dans deux fenêtres.
5. Tu as désactivé l'entrée par mot de passe et ta clé SSH ne marche pas.

---

## Pour conclure

Diego n'avait pas besoin de mieux écrire les commandes ; il lui fallait une seconde porte et une photo d'avant. Tu as
déjà les deux, et tu les as construites avant d'en avoir besoin : la sortie de secours se prépare avant le changement.

Ce que tu en retires :

- Un serveur n'a pas d'écran : on y entre par **SSH**, qui dépend du réseau.
- La **console** ne dépend pas du réseau : dans ce cours, c'est ta porte de réserve. Sur un vrai serveur, vérifie quelle
  console d'urgence te donne l'hébergeur.
- Avant de changer le réseau, SSH, le pare-feu ou les permissions : **un instantané nommé**.
- Une commande qui coupe le réseau **s'écrit à la main et se prédit** avant d'appuyer sur Entrée.

Dans la leçon 01, tu apprends à lire, couper et reconfigurer en sécurité le réseau que ta machine virtuelle a déjà. Tu
vas couper une interface depuis la console, exprès, et prédire ce qui arrive à ta session SSH avant de le faire.

---

## Compare tes réponses

**Étape 2, prédiction.** Tu te connectes à `127.0.0.1`, port `2222`. VirtualBox l'envoie au 22 de la machine virtuelle.

**Étape 5, prédiction.** La session SSH se fige et une nouvelle ne se connecte pas, parce que SSH passe par le réseau.
La console continue de marcher, parce que c'est l'écran de la machine virtuelle et qu'elle n'utilise pas le réseau.

**Exercice 1.** On perd **tout** ce qui a changé depuis la photo : fichiers, paquets, configuration et la session que
tu avais. Si tu voulais conserver quelque chose, tu prendrais d'abord un autre instantané.

**Exercice 2.** `ping` n'arrive pas : sans câble, il n'y a pas de sortie. Selon le moment, tu verras qu'il ne trouve pas
le nom ou que le réseau est inaccessible. Les deux réponses disent la même chose : il n'y a pas de réseau.

**Révision.** 1, SSH : le réseau marche et tu as besoin de copier-coller. 2, console : SSH passe par le réseau et le
pare-feu vient de lui fermer le passage ; la console ne dépend pas du réseau. 3, console : sans connaître l'adresse, il
n'y a nulle part où se connecter par le réseau. 4, SSH : c'est du travail de tous les jours et tu as besoin de
plusieurs fenêtres. 5, console : la porte SSH ne te laisse plus passer, donc tu entres par celle de secours.

---

## Pourquoi VirtualBox et pas un autre outil

Avant d'écrire cette leçon, nous avons examiné cinq façons de créer la machine virtuelle au regard de ce dont le cours a
besoin : qu'elle fonctionne pareil sur Mac, Linux et Windows, qu'elle ait une console sans réseau, des instantanés et
un second disque, qu'elle soit maintenue et qu'elle soit gratuite et libre.

| Outil | Pourquoi pas |
|---|---|
| **Multipass** | Très facile à utiliser, mais il ne permet pas d'ajouter un second disque et il n'a pas de console : si tu coupes le réseau, il n'y a pas de moyen normal d'entrer |
| **Lima** | Pas de console interactive, pas de vrai support sous Windows, et sur Mac ses instantanés ne marchent pas avec l'option qu'il propose par défaut |
| **UTM** | Excellent, mais il n'existe que pour Mac |
| **QEMU directement** | Il remplit tout, mais la commande est différente sur chaque système et il n'a pas d'interface : trop pour commencer |

VirtualBox est celui que nous avons choisi : il remplit les exigences selon sa documentation et le chemin sur Mac a déjà
été mesuré ; Linux et Windows se mesurent avant la publication. Le détail est dans le research de la leçon.

---

## Sources de la leçon

1. Canonical, « Canonical releases Ubuntu 26.04 LTS Resolute Raccoon », 23 avril 2026.
   https://ubuntu.com/blog/canonical-releases-ubuntu-26-04-lts-resolute-raccoon
2. Ubuntu, « Release cycle » : support standard jusqu'en mai 2031. https://ubuntu.com/about/release-cycle
3. Ubuntu, images d'Ubuntu Server 26.04 pour PC (amd64) : https://releases.ubuntu.com/26.04/ ; et pour Arm
   (arm64) : https://cdimage.ubuntu.com/ubuntu/releases/26.04/release/
4. Oracle, *Oracle VirtualBox User Manual* (version 7.2) : systèmes hôtes, machines virtuelles Arm (« Virtual
   machines must use an Arm-based guest operating system »), pas d'installation sans surveillance ni de port série sur
   Arm, redirection de ports NAT, instantanés (« imposes no limits on the number of snapshots ») et `VBoxManage`.
   https://www.virtualbox.org/manual/UserManual.html
5. VirtualBox, « Changelog » : version 7.2.22, 20 octobre 2026. https://www.virtualbox.org/wiki/Changelog
6. VirtualBox, « Licensing FAQ » : le paquet de base est sous GPL version 3. https://www.virtualbox.org/wiki/Licensing_FAQ
7. Multipass, documentation : le disque ne peut que grandir (« The disk size can only be increased »), pas de second
   disque. https://documentation.ubuntu.com/multipass/latest/
8. Lima, FAQ : « You have to use limactl shell <INSTANCE> (or lima) instead of the video console ».
   https://lima-vm.io/docs/faq/

Mesure propre : la leçon a été suivie en entier sur un Mac avec Apple silicon le 21 novembre 2026, avec
VirtualBox 7.2.22 et `ubuntu-26.04.1-live-server-arm64.iso`. Les durées (installateur en ~20 s, installation de
~4 min, premier démarrage en ~1 min), les accrocs de l'installateur et le résultat de chaque étape viennent de cette
mesure.

Règles du cours, sans source externe :

- « Toute commande qui change le réseau, l'accès SSH ou les permissions, ou qui supprime quelque chose, s'écrit à la
  main et se prédit » : elle existe parce qu'une commande copiée sans être comprise est celle qui fait tomber un
  serveur.
- « Avant un changement risqué, un instantané nommé » : elle existe pour que se tromper coûte des minutes et non des
  jours.

---

## Ce que fait Hábil

Chez Hábil, nous exploitons et modernisons l'infrastructure où tournent des systèmes qui ne peuvent pas tomber en
panne : serveurs, réseaux, sauvegardes et déploiements, avec la même discipline que cette leçon —une sortie de secours
avant chaque changement— appliquée à la production. Si ton équipe a des serveurs que personne n'ose toucher,
parlons-en : la première conversation est sans frais. https://www.habil.mx/fr/
