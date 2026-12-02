# Leçon 01 — Le premier jour : le réseau

**Par Dorian Chávez, fondateur de Hábil et architecte d'intégration.**

**Avant de lire, six mots.** Une ligne chacun ; les autres arrivent à l'étape où ils servent.

- **Interface :** la « carte réseau » du serveur, vue par le système. Elle a un nom (`enp0s8`, `enp0s3`) et peut être
  allumée (`UP`) ou éteinte (`DOWN`).
- **Adresse IP :** le numéro avec lequel le réseau trouve ton serveur, par exemple `10.0.2.15`. Le `/24` qui
  l'accompagne dit quelle est la taille de son réseau.
- **Passerelle :** la machine à qui ton serveur remet tout ce qui sort de son réseau. Dans la table de routage, elle
  apparaît comme `default via …`.
- **DNS :** le service qui transforme un nom (`ubuntu.com`) en adresse IP.
- **DHCP :** la façon automatique de recevoir une adresse, une passerelle et un DNS en te connectant. L'inverse est une
  configuration **statique** : c'est toi qui l'écris.
- **Netplan :** l'endroit où Ubuntu garde la façon dont le réseau doit être réglé. Ce sont des fichiers texte dans
  `/etc/netplan/`.

**Ce que tu en retires :** tu sais lire le réseau d'un serveur en quatre commandes, couper une interface depuis la
console en sachant d'avance ce qui arrive à ta session SSH, et changer la configuration du réseau avec un essai qui
s'annule tout seul si tu te trompes.

**Idée nouvelle de cette leçon (la seule qui est évaluée) :** le réseau d'un serveur **se lit avant d'y toucher**, et
se change avec `netplan try`, qui normalement le remet tout seul si tu ne confirmes pas. C'est un filet de sécurité,
pas une garantie : la console et l'instantané sont toujours là. Et `try` remet le réseau, **pas le fichier** : le
fichier, c'est toi qui le corriges.

**Dans quel ordre :** tu lis ton réseau et tu le notes (étape 1), tu prends un instantané (étape 2), tu éteins
l'interface depuis la console (étape 3), tu passes le réseau en adresse fixe avec `netplan try` (étape 4), tu te
trompes exprès et tu regardes ce qui revient et ce qui ne revient pas (étape 5), et tu décides quand utiliser `try`,
quand `apply` et quand la console (étape 6).

---

## La scène

*Scénario inventé.*

Mardi, 18 h 10. Sofía doit fixer l'adresse d'un serveur qui, jusqu'à aujourd'hui, la recevait tout seul. Elle écrit le
changement dans le fichier netplan, lance `netplan try` et sa session SSH se fige. Elle s'est trompée d'un chiffre.

Elle ne panique pas : elle sait que `try` s'annule tout seul. Deux minutes plus tard, le terminal se réveille, le
serveur dit *Reverting.* et tout refonctionne. Sofía respire, pense « c'est revenu comme avant » et rentre chez elle.

Mercredi, 3 h 00. Le serveur redémarre pour appliquer des mises à jour. Au démarrage, il lit la configuration du
réseau dans ses fichiers. **Le fichier a toujours le mauvais chiffre.** Personne ne l'a corrigé : `try` a remis le
réseau qui fonctionnait, mais le fichier est resté tel que Sofía l'avait laissé.

À 3 h 02, le serveur est vivant, avec une adresse que personne ne connaît et sans pouvoir recevoir de connexions. À
7 h 00, les premiers clients arrivent.

Dans cette leçon, tu vas commettre l'erreur de Sofía exprès, dans ta machine virtuelle, et voir de tes propres yeux ce
qui s'annule et ce qui ne s'annule pas.

---

## Avant de commencer

**Ce dont tu as besoin :**

- Ta machine virtuelle `servidor` de la leçon 00, avec `bash verifica 00 ton-utilisateur` au vert.
- Les deux portes ouvertes : un terminal avec SSH (`ssh -p 2222 ton-utilisateur@127.0.0.1`) et la fenêtre de la console.

**À quel point chaque chemin est testé :**

| Ton ordinateur | État de cette leçon |
|---|---|
| Mac avec Apple silicon (M1 et suivants) | ✅ **Mesuré** le 2 déc. 2026 sur la même machine virtuelle que la leçon 00 (VirtualBox 7.2.22, Ubuntu 26.04.1 arm64, netplan 1.2) : chaque sortie citée ici vient de cette mesure |
| Linux sur un PC normal | ⏳ **Pas encore mesuré** |
| Windows 11 | ⏳ **Pas encore mesuré** |

**Le nom de ton interface change selon ton ordinateur.** Sur le Mac du test, elle s'appelle **`enp0s8`**. Sur un PC
avec Linux ou Windows, elle s'appellera très probablement **`enp0s3`** (pas mesuré). Dans cette leçon, nous écrivons
`enp0s8` : **partout où tu le vois, mets le nom que ta machine te donne à l'étape 1.** Si tu en écris un qui
n'existe pas, la commande répond `Cannot find device` et ne change rien.

**La règle du cours continue :** toute commande qui change le réseau s'écrit à la main et se prédit avant d'appuyer sur
Entrée. Dans cette leçon, les quatre moments clés portent l'écriteau **Prédis**, mais la règle vaut pour toutes.

**Combien de temps :** environ 60 minutes (estimé ; nous l'ajusterons avec la première promotion d'élèves).

---

## Étape 1 · Lis ton réseau

Avant de toucher au réseau d'un serveur, on le lit. Ce sont quatre questions et quatre commandes. Lance-les toutes
**par SSH** : lire ne change rien.

**Quelles interfaces ai-je, et quelle adresse a chacune ?**

```bash
ip -br a
```

`-br` veut dire « bref » : une ligne par interface. Sur le Mac du test, la réponse a été :

```
lo               UNKNOWN        127.0.0.1/8 ::1/128
enp0s8           UP             10.0.2.15/24 metric 100 fd17:625c:f037:2:a00:27ff:fef2:dd81/64 fe80::a00:27ff:fef2:dd81/64
```

Lis-la par colonnes : **nom**, **état**, **adresses**. `lo` est l'interface que la machine utilise pour se parler à
elle-même ; elle ne sort vers aucun réseau. Celle qui compte est l'autre : `enp0s8`, allumée (`UP`), avec l'adresse
`10.0.2.15/24`. `metric 100` est la préférence de cette adresse face à d'autres routes ; aujourd'hui, nous ne
l'utilisons pas. Ce qui suit (`fd17:…`, `fe80::…`) sont des adresses IPv6 ; aujourd'hui, nous travaillons en IPv4.

`/24` dit que les trois premières parties du numéro (`10.0.2`) sont le réseau, et la dernière (`15`) est ta machine
à l'intérieur. Pour joindre une autre machine `10.0.2.quelque-chose`, ton serveur n'a pas besoin de la passerelle : il
la cherche directement.

> 💡 `ip a`, sans `-br`, donne la même chose avec beaucoup plus de détails. Sers-t'en quand tu as besoin de voir
> quelque chose que la version brève n'apporte pas.

**Par où sors-je vers internet ?**

```bash
ip route
```

```
default via 10.0.2.2 dev enp0s8 proto dhcp src 10.0.2.15 metric 100
10.0.2.0/24 dev enp0s8 proto kernel scope link src 10.0.2.15 metric 100
…
```

La ligne qui compte est celle qui commence par `default` : **tout ce qui n'est pas de mon réseau, envoie-le à
`10.0.2.2` par `enp0s8`**. `10.0.2.2` est ta passerelle. `proto` dit d'où vient la route : `dhcp`, c'est-à-dire que
quelqu'un la lui a donnée par DHCP. Dans ta machine virtuelle, ce quelqu'un est VirtualBox : son manuel dit
qu'avec le NAT qu'il apporte et un seul adaptateur, la machine reçoit `10.0.2.15` et la passerelle `10.0.2.2`. C'est ce
que nous avons mesuré ; **note les tiennes**. Tu verras peut-être une ou deux lignes de plus ; pour l'instant, elles ne
t'inquiètent pas. (Dans ce cours, ton serveur n'a qu'une seule route `default` ; un serveur qui en a plusieurs, c'est
une autre leçon.)

**Qui me traduit les noms ?**

```bash
resolvectl dns
```

Il répond par une ligne comme `Link 2 (enp0s8): …` et une ou plusieurs adresses. Le manuel de VirtualBox dit que son
DNS habituel est `10.0.2.3` ; sur le Mac du test, un autre est sorti : celui du réseau auquel le Mac était connecté. **Ne copie pas le nôtre : note le tien.** Ce qui
doit arriver, c'est que ton interface apparaisse avec au moins une adresse.

**Est-ce que j'arrive vraiment ?**

```bash
ping -c 3 ubuntu.com
curl -sI https://ubuntu.com | head -1
```

`ping` envoie trois messages d'essai et attend une réponse. S'il répond, le serveur a trouvé l'adresse de
`ubuntu.com` et l'a atteinte. `curl -sI` ne demande que l'en-tête d'une page web : il vérifie que tu arrives aussi en
HTTPS. Dans le test, il a répondu `HTTP/2 200`, ce qui veut dire « la voici » ; si tu obtiens un autre nombre à trois
chiffres, tu es arrivé aussi : l'important, c'est qu'il réponde.

**Maintenant, note-le.** Le `verifica` de cette leçon compare ce que tu as lu à la machine. Crée le fichier
`~/mi-red.txt` avec trois lignes, **avec tes données** (voici celles du Mac du test) :

```bash
nano ~/mi-red.txt
```

```
interfaz enp0s8
ip 10.0.2.15/24
puerta 10.0.2.2
```

Dans `nano`, tu enregistres avec **Ctrl + O** et Entrée, et tu sors avec **Ctrl + X**.

---

## Étape 2 · Prends la photo avant de toucher à quoi que ce soit

À partir d'ici, tu vas changer le réseau. D'abord, comme le dit la règle de la leçon 00 : un instantané avec un nom.
Dans le terminal de **ton ordinateur** (pas dans SSH) :

```bash
VBoxManage snapshot servidor take antes-de-red --description "Lección 01, antes de tocar la red"
```

Si quelque chose tourne mal dans les étapes suivantes et que tu ne sais pas comment revenir, tu éteins et tu restaures
`antes-de-red`, comme à l'étape 6 de la leçon 00. C'est la troisième porte.

---

## Étape 3 · Éteins l'interface depuis la console

Tu vas éteindre la carte réseau du serveur de l'intérieur. C'est pourquoi on le fait depuis la **console** : si tu le
faisais par SSH, tu couperais le réseau même par lequel tu es connecté, et tu ne pourrais pas écrire la commande pour
le rallumer.

Prépare le terrain : dans ton terminal SSH, laisse tourner une horloge qui affiche l'heure toutes les deux secondes.

```bash
while true; do date +%T; sleep 2; done
```

Maintenant, va à la **fenêtre de la console**, connecte-toi avec ton utilisateur si elle te le demande, et écris :

```bash
sudo ip link set enp0s8 down
```

> 📝 **Prédis.** Cette commande change le réseau : écris-la à la main et avec le nom de ton interface. Avant
> d'appuyer sur Entrée, écris deux lignes : ce qui arrive à l'horloge de ton terminal SSH, et ce que tu crois qu'il
> se passe quand tu rallumeras l'interface.

Regarde les deux fenêtres :

- **SSH :** l'horloge s'arrête. La fenêtre ne se ferme pas et ne donne pas d'erreur : simplement, plus rien n'arrive.
- **Console :** tu es toujours dedans. Interroge la machine :

```bash
ip -br a show enp0s8
ip route
ping -c 1 10.0.2.2
```

Dans le test, l'interface a dit `DOWN` **et n'avait plus d'adresse** ; `ip route` n'a rien répondu, et `ping` a dit
`connect: Network is unreachable`. Sans interface allumée, le serveur ne sait pas par où envoyer quoi que ce soit.

Rallume-la, toujours depuis la console :

```bash
sudo ip link set enp0s8 up
```

> 📝 **Prédis.** Cela change aussi le réseau. En combien de temps crois-tu que l'adresse revient ? Ta session SSH
> se rétablit-elle ou dois-tu en ouvrir une autre ?

Attends quelques secondes et relance `ip -br a show enp0s8`. Dans le test, au bout de **6 secondes**, l'interface était
déjà `UP`, avec la même `10.0.2.15/24` et sa route `default` : le système a réappliqué tout seul la configuration de
netplan.

Maintenant, regarde ton terminal SSH : **l'horloge est revenue**, et elle te livre d'un coup les heures qui étaient
restées bloquées. Dans le test, avec l'interface éteinte pendant 15 secondes, la session s'est figée ces 15 secondes
et a repris comme si de rien n'était : l'adresse était la même, donc la connexion a tenu. Arrête l'horloge avec
**Ctrl + C**.

> ⚠️ **Que la session revienne n'est pas garanti.** Elle est revenue parce que la coupure était courte et que
> l'adresse n'a pas changé. Si elle dure longtemps ou si l'adresse change, la session ne revient pas : tu la fermes
> avec Entrée, `~` et `.`, et tu en ouvres une autre.

---

## Étape 4 · Passe le réseau en adresse fixe, avec un filet de sécurité

Jusqu'ici, ton serveur reçoit son adresse par DHCP. Un serveur a besoin d'une **adresse stable et connue** : les autres
doivent toujours le trouver au même endroit. En production, cela s'obtient de plusieurs façons (une adresse fixe, une
réservation dans le DHCP, ce qu'offre l'hébergeur) ; dans ce cours, tu l'écris en fixe. Tu vas laisser la même adresse
que tu as déjà, mais écrite par toi, et changer le DNS pour deux DNS publics : `1.1.1.1` et `9.9.9.9`.

**D'abord, regarde quels fichiers il y a, lis le tien et garde une copie.** Par SSH :

```bash
sudo ls -l /etc/netplan/ /run/netplan/ /lib/netplan/
sudo cat /etc/netplan/00-installer-config.yaml
sudo cp /etc/netplan/00-installer-config.yaml ~/netplan-original.yaml
```

Netplan lit les fichiers `.yaml` de ces trois dossiers et les combine. Sur le Mac du test, il n'y en avait qu'un :
`/etc/netplan/00-installer-config.yaml` (les deux autres dossiers n'en avaient aucun). **Si tu vois un autre nom,
utilise le tien dans toutes les commandes de cette leçon. Si tu vois plus d'un fichier, arrête-toi ici** : ta machine
n'est pas celle de la leçon 00, et en changer un seul pourrait ne pas changer le réseau.

Sur le Mac du test, l'installateur a laissé ce fichier, lisible seulement par `root` (`-rw-------`) :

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

C'est un fichier YAML : du texte où les espaces au début de chaque ligne disent ce qui va dans quoi. Lis-le de haut
en bas : c'est le réseau (`network`), ses interfaces filaires (`ethernets`), l'interface `enp0s8`, et deux ordres :
demander une adresse par DHCP en IPv4 et en IPv6. `match` et `set-name` attachent le nom à la carte par sa MAC, le
numéro d'usine de la carte. **Ces deux lignes sont celles de ta machine : ne copie pas les nôtres.**

**Maintenant, modifie-le :**

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

Laisse-le ainsi, **avec ton interface et ta MAC** (ce qui change est marqué par `# ←`) :

```yaml
network:
  version: 2
  ethernets:
    enp0s8:
      match:
        macaddress: 08:00:27:f2:dd:81
      set-name: enp0s8
      dhcp4: false                 # ← ne demande plus d'adresse
      dhcp6: false                 # ←
      addresses: [10.0.2.15/24]    # ← l'adresse, écrite par toi
      routes:                      # ← la passerelle
        - to: default
          via: 10.0.2.2
      nameservers:                 # ← le DNS
        addresses: [1.1.1.1, 9.9.9.9]
```

En YAML, **les espaces commandent** : dans ce fichier, chaque niveau est décalé de deux espaces de plus que le
précédent, toujours avec des espaces et jamais avec une tabulation. Si une ligne est mal alignée, netplan ne comprend
pas le fichier.

**Vérifie l'écriture avant d'appliquer :**

```bash
sudo netplan generate
```

S'il ne dit rien, netplan a pu lire le fichier. Cela ne prouve pas encore que le réseau fonctionne : cela, tu le
vérifies avec `try` et avec les lectures de l'étape 1. S'il se plaint d'une ligne, corrige-la avant de continuer. Un
avertissement qui peut sortir : `Permissions for /etc/netplan/00-installer-config.yaml are too open`. Cela veut dire
que le fichier est devenu lisible par tout le monde ; tu le remets avec
`sudo chmod 600 /etc/netplan/00-installer-config.yaml`.

**Essaie-le avec un filet de sécurité :**

```bash
sudo netplan try
```

> 📝 **Prédis.** Cette commande change le réseau. Écris ce que tu crois qu'il se passe si tu n'appuies sur **rien**, et
> ce qu'il se passe si tu appuies sur Entrée.

`netplan try` applique la nouvelle configuration et te demande si tu veux la garder. Dans le test, cela s'est vu ainsi :

```
Do you want to keep these settings?

Press ENTER before the timeout to accept the new configuration

Changes will revert in 120 seconds
```

Tu as **120 secondes** (c'est ainsi, d'après la documentation). Si tu n'appuies pas sur Entrée, le réseau revient comme
il était. C'est cela, le filet de sécurité : si le changement te laissait sans SSH, tu ne pourrais pas appuyer sur
Entrée, et au bout de deux minutes le serveur reviendrait tout seul. **Normalement.** La documentation de netplan
avertit qu'il existe des défaillances connues et demande de vérifier que le réseau est vraiment revenu. C'est pourquoi
la console et l'instantané restent ouverts : si cela ne revient pas, tu entres par la console ou tu restaures
`antes-de-red`.

Comme cette fois l'adresse ne change pas, ta session SSH reste vivante. **Appuie sur Entrée.** Dans le test, il a
répondu `Configuration accepted.`

**Vérifie que c'est en place :**

```bash
ip route
resolvectl dns
ping -c 3 ubuntu.com
```

Dans le test : `default via 10.0.2.2 dev enp0s8 proto static` (il ne dit plus `dhcp` : maintenant, c'est toi qui
l'as écrite), `Link 2 (enp0s8): 1.1.1.1 9.9.9.9`, et `ping` a répondu.

**Et `netplan apply` ?** Tu n'en as pas besoin : en appuyant sur Entrée, `try` a déjà laissé la configuration
appliquée. `apply` lit les fichiers de netplan et les met en marche **sans demander et sans rien remettre** : il
relève le réseau même si rien n'a changé. Dans le test, il a pris une seconde et la session SSH a continué, mais ce
n'est pas garanti. C'est pourquoi, dans ce cours, `apply` se lance **depuis la console**, quand tu n'as plus SSH ou
quand un changement déjà testé doit être réappliqué.

Il se peut que tu revoies une adresse `fd17:…` dans `ip -br a`, et aussi dans `resolvectl dns`, bien que tu aies mis
`dhcp6: false`. `dhcp6: false` éteint l'une des façons de recevoir de l'IPv6, pas toutes : le système accepte aussi
les annonces du routeur (elles s'appellent RA, *Router Advertisements*), qui peuvent apporter une adresse et un DNS.
Dans le test, elles sont apparues après avoir éteint puis rallumé l'interface. Aujourd'hui, nous travaillons en IPv4
et nous n'allons pas les changer.

---

## Étape 5 · Trompe-toi exprès et regarde ce qui revient

Maintenant, l'erreur de Sofía, dans ta machine d'entraînement. Tu vas écrire une adresse erronée et l'essayer avec
`try`.

**Prends d'abord une autre photo** (sur ton ordinateur) :

```bash
VBoxManage snapshot servidor take antes-del-error
```

Par SSH, ouvre le fichier et change **seulement** l'adresse, de `10.0.2.15/24` à `10.0.2.99/24` :

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

Essaie-le avec un délai court, pour ne pas attendre deux minutes :

```bash
sudo netplan try --timeout 30
```

> 📝 **Prédis.** Écris trois lignes : ce qui arrive à ta session SSH, ce qui arrive au bout de 30 secondes, et quel
> chiffre tu crois que le fichier indique ensuite.

**Ce qui s'est passé dans le test :** la session s'est figée juste après la question. Ton SSH arrivait à `10.0.2.15` et
cette adresse n'existait plus, donc personne ne pouvait appuyer sur Entrée. Au bout de **28 secondes**, le terminal
s'est réveillé d'un coup avec tout ensemble :

```
Changes will revert in  1 seconds
Reverting.
```

Le réseau est revenu à `10.0.2.15` et la session a continué. Vérifie le réseau, puis le fichier :

```bash
ip -br a show enp0s8
sudo grep addresses /etc/netplan/00-installer-config.yaml
```

Le réseau dit `10.0.2.15`. **Le fichier dit toujours `10.0.2.99`.** C'est l'erreur de Sofía : `try` a remis le réseau
qui fonctionnait, mais n'a pas touché au fichier que tu avais écrit avant de le lancer. La documentation de netplan
dit que la configuration est relue au démarrage, et demande de vérifier le fichier avant de redémarrer. Sur cette
machine, le prochain redémarrage ou le prochain `apply` lirait le fichier avec la `10.0.2.99` (nous ne l'avons pas
mesuré en redémarrant : c'est ce que disent la documentation et le fichier).

**Corrige-le toi-même :** ouvre le fichier, remets l'adresse à `10.0.2.15/24`, et réessaie :

```bash
sudo nano /etc/netplan/00-installer-config.yaml
sudo netplan try
```

Cette fois, la session reste vivante : appuie sur Entrée. Vérifie avec `ip -br a` que c'est bien `10.0.2.15`.

**La règle que tu retiens :** quand `try` dit *Reverting.*, vérifie que le réseau est vraiment revenu (`ip -br a`,
`ip route`) et rappelle-toi que **le fichier, lui, n'est pas revenu**. Avant de faire quoi que ce soit d'autre, corrige
le fichier ou remets ta copie.

---

## Étape 6 · `try`, `apply` ou console ?

| | `netplan try` | `netplan apply` |
|---|---|---|
| Applique le fichier | Oui | Oui |
| Demande si tu le gardes | Oui, avec un compte à rebours (120 s si tu n'en dis pas d'autre) | Non |
| Si tu perds la connexion | Remet normalement le réseau tout seul ; vérifie-le | Tu restes sans réseau jusqu'à ce que tu entres par la console |
| Corrige le fichier si tu t'es trompé | **Non** | Non |
| Quand l'utiliser | Chaque fois que tu changes le réseau **depuis SSH** | **Depuis la console**, pour réappliquer un changement déjà testé ou sauver le réseau |

Et un piège de plus : dans le test, `netplan try` s'est terminé avec le même code de sortie, `0`, quand nous avons
accepté et quand il est revenu en arrière. Ce numéro ne te dit pas lequel des deux s'est produit, donc tu poses la
question **à la machine** : `ip -br a`, `ip route` et `resolvectl dns`.

---

## Comment on vérifie

| Objectif | Ce que `verifica` peut voir aujourd'hui | Ce que tu vérifies toi-même |
|---|---|---|
| 1.1 Lire le réseau | Ton `~/mi-red.txt` coïncide avec la machine : interface, adresse et passerelle | — |
| 1.2 Éteindre et rallumer l'interface | L'interface est `UP`, avec son adresse | Que tu l'as éteinte et rallumée depuis la console, et tes prédictions de l'étape 3 |
| 1.3 Netplan | L'adresse est `10.0.2.15/24` et fixe (`proto static`), la passerelle est `10.0.2.2`, le DNS inclut `1.1.1.1` et `9.9.9.9`, et le serveur trouve `ubuntu.com` | Que le fichier netplan dit la même chose (`verifica` ne peut pas le lire) et ce que tu as vu à l'étape 5 |

`verifica` regarde **comment est le réseau aujourd'hui**. Il ne peut pas savoir ce que tu as fait avant ni si le
fichier netplan résisterait à un redémarrage : cela, ce sont tes cases ci-dessous qui le disent.

**Lance-le avec `verifica`.** Dans le dossier du cours (si tu l'as récupéré pour la leçon 00, mets-le à jour avec
`git pull` ou télécharge de nouveau le ZIP), dans le terminal de **ton ordinateur** :

```bash
bash verifica 01 ton-utilisateur
```

Il ne change ni ta configuration ni tes fichiers, ni sur ton ordinateur ni dans la machine virtuelle. Ce qu'il fait,
c'est entrer par SSH et chercher un nom dans le DNS, donc cela reste dans les journaux de ton serveur, comme n'importe
quelle entrée. Il vérifie que la machine est allumée, avec son câble branché et avec l'instantané `antes-de-red`.
Ensuite, il entre **une fois** par SSH (il te demande ton mot de passe) et lit le réseau sans `sudo` : l'état de ton
interface, son adresse IPv4, la route `default`, le DNS de ton interface, si `ubuntu.com` se résout, et ton
`~/mi-red.txt`. Chaque ligne dit ce qu'il a mesuré.

> **[Windows]** Lance-le dans *Git Bash*, comme dans la leçon 00. Pas encore mesuré sous Windows.

Il y a des choses que `verifica` ne peut pas voir, parce qu'elles ont déjà eu lieu. Celles-là, tu les coches toi-même :

- [ ] Avec l'interface éteinte, l'horloge SSH s'est arrêtée et la console a continué de fonctionner (étape 3).
- [ ] Tu as vu `Reverting.` avec l'adresse erronée, et ensuite le fichier disait toujours `10.0.2.99` (étape 5).
- [ ] Tu as corrigé le fichier et `netplan try` s'est terminé par `Configuration accepted.` (étape 5).

**Laisse la machine virtuelle telle quelle**, avec l'adresse fixe. La leçon 02 part d'ici.

### Ça ne marche pas ?

| Tu vois | Cause probable | Ce que tu fais |
|---|---|---|
| `Cannot find device "enp0s8"` | Ton interface a un autre nom | Regarde-le avec `ip -br a` et utilise le tien |
| `netplan generate` se plaint d'une ligne | Espaces mal alignés ou une tabulation dans le YAML | Aligne chaque niveau avec des espaces, comme dans l'exemple de l'étape 4 |
| `Permissions … are too open` | Le fichier est devenu lisible par tout le monde | `sudo chmod 600 /etc/netplan/00-installer-config.yaml` |
| Ta session SSH ne revient pas après `try` | La coupure a été longue ou la connexion s'est fermée | Entrée, `~` et `.` ; ouvre une autre session. Si elle n'entre pas, va à la console |
| SSH n'entre pas et la console dit une autre adresse | Une mauvaise adresse est restée dans le fichier et s'est appliquée | **La sortie sûre, c'est la photo :** éteins et restaure `antes-de-red` (ou `antes-del-error`) comme à l'étape 6 de la leçon 00. Si tu préfères corriger à la main, depuis la console : corrige le fichier, `sudo netplan generate` et `sudo netplan apply`, et vérifie avec `ip -br a` |
| Tu as mis `10.0.2.15` en fixe, la console dit `10.0.2.15` et SSH n'entre pas | La règle du port 2222 de la leçon 00 ne porte pas l'adresse de la machine. Avec DHCP, ce n'est pas nécessaire ; le manuel de VirtualBox demande de la mettre quand l'adresse est fixe (sur le Mac du test, cela a marché sans elle) | Avec la machine éteinte, sur ton ordinateur : `VBoxManage modifyvm servidor --natpf1 delete guestssh` puis `VBoxManage modifyvm servidor --natpf1 "guestssh,tcp,127.0.0.1,2222,10.0.2.15,22"`. Prédis-le : cela change le réseau |
| Rien de ce qui précède | — | Restaure `antes-de-red` comme à l'étape 6 de la leçon 00 et recommence l'étape 3 |

---

## Tes exercices

1. **Lis un réseau qui n'est pas le tien** (sans IA). Voici la sortie de `ip -br a` et `ip route` d'un serveur
   inventé. Écris son interface, son adresse, sa passerelle et si l'adresse est fixe ou par DHCP.
   ```
   lo               UNKNOWN        127.0.0.1/8 ::1/128
   ens18            UP             10.20.30.40/24
   default via 10.20.30.1 dev ens18 proto static
   10.20.30.0/24 dev ens18 proto kernel scope link src 10.20.30.40
   ```
2. **Prédis et vérifie** (sans IA). Depuis la **console**, éteins ton interface. Avant de lancer `resolvectl dns`,
   écris ce que tu crois qu'il répond. Lance-le, compare et rallume l'interface.
3. **La mauvaise passerelle.** Prends un instantané `antes-de-la-puerta`. Dans le fichier netplan, change la
   passerelle (`via`) de `10.0.2.2` à `10.0.2.9`, qui n'existe pas. Avant de lancer
   `sudo netplan try --timeout 60`, écris ta prédiction pour quatre choses : ta session SSH se fige-t-elle ?
   `ping -c 1 10.0.2.2` répond-il ? `ping -c 1 1.1.1.1` répond-il ? `ping -c 1 ubuntu.com` répond-il ? Pendant que le
   compte à rebours tourne, ouvre **une autre** session SSH et essaie-les. N'appuie pas sur Entrée : attends le
   `Reverting.` et **remets le fichier à `10.0.2.2`** (tu sais déjà pourquoi).

**Révision.** Pour chaque situation, choisis **une option et écris une raison en une phrase**. Tu réussis si tu as juste
à 4 sur 5 et que, dans chaque bonne réponse, ta raison nomme ce qui décide : si tu es par SSH, si le changement peut te
couper, si tu n'as plus de réseau ou si le fichier est resté erroné.

1. Par SSH, tu vas changer l'adresse IP du serveur. a) `sudo netplan apply` b) `sudo netplan try` c) éteindre
   l'interface
2. `try` a dit *Reverting.* et cette nuit le serveur redémarre. a) rien : c'est déjà revenu b) corriger le fichier et
   l'essayer avec `try` c) `sudo netplan apply`
3. Tu as déjà essayé le changement avec `try` et tu l'as accepté. a) `sudo netplan apply` par SSH, pour confirmer
   b) lire le réseau avec `ip -br a`, `ip route` et `resolvectl dns` c) redémarrer pour voir si cela tient
4. Tu t'es trompé, le changement s'est appliqué et tu ne peux plus entrer par SSH. a) attendre 120 secondes b) entrer
   par la console ou restaurer la photo c) réessayer SSH toutes les minutes
5. Tu vas changer seulement le DNS et tu entres par SSH. a) `sudo netplan try` b) `sudo netplan apply`, parce que le
   DNS ne coupe pas SSH c) modifier le fichier et ne rien appliquer

---

## Pour conclure

Sofía a bien fait d'utiliser `try` : cela lui a sauvé la nuit du mardi. Ce qui lui a manqué, c'est une seule question
après le *Reverting.* : « et le fichier ? ». Toi, tu l'as déjà posée dans ta machine, et tu as vu la réponse.

Ce que tu en retires :

- Le réseau se lit avec quatre questions : **`ip -br a`** (interfaces et adresses), **`ip route`** (par où je sors),
  **`resolvectl dns`** (qui traduit les noms) et **`ping`** ou **`curl`** (si j'arrive vraiment).
- Une interface s'éteint et se rallume **depuis la console**. Par SSH, c'est toi qui te coupes.
- Le réseau se change **avec `try` depuis SSH** : si tu te retrouves sans connexion, il revient normalement tout seul.
  La console et l'instantané restent ta sortie s'il ne revient pas.
- `apply` ne demande rien et ne remet rien : **depuis la console**.
- **`try` remet le réseau, pas le fichier.** Après un *Reverting.*, corrige le fichier avant toute autre chose.
- Que cela ait marché ou non, tu le demandes **à la machine** (`ip -br a`, `ip route`, `resolvectl dns`), pas au code
  de sortie de la commande.

Dans la leçon 02, tu donnes à ton serveur son nom et son heure corrects, et tu vois pourquoi une horloge fausse casse
des choses qui n'ont, en apparence, rien à voir avec l'heure.

---

## Compare tes réponses

**Étape 3, prédictions.** Quand tu éteins l'interface, l'horloge SSH s'arrête, parce que SSH passe par cette interface.
Quand tu la rallumes, l'adresse revient en quelques secondes (dans le test, 6) et la session se rétablit, parce que la
coupure était courte et que l'adresse n'a pas changé.

**Étape 4, prédiction.** Si tu n'appuies sur rien, au bout de 120 secondes le réseau revient comme il était. Si tu
appuies sur Entrée, la nouvelle configuration reste.

**Étape 5, prédictions.** La session se fige, parce que l'adresse à laquelle arrive ton SSH a cessé d'exister. Au bout
de 30 secondes, le réseau revient à `10.0.2.15` et la session se réveille. Le fichier **dit toujours `10.0.2.99`**.

**Exercice 1.** Interface `ens18`, adresse `10.20.30.40/24`, passerelle `10.20.30.1`, fixe (`proto static`).

**Exercice 2.** Dans le test, `resolvectl dns` **a continué d'afficher `1.1.1.1` et `9.9.9.9`** : ils sont écrits dans
ta configuration et n'ont pas été effacés parce que l'interface était éteinte. Si chez toi c'est différent, note-le et
explique-le avec ce que dit `ip -br a` à ce moment-là. Mais tu ne peux pas les joindre : sans interface, il n'y a pas
de route. Savoir qui est ton DNS, ce n'est pas pouvoir lui parler.

**Exercice 3.** Voici comment cela s'est passé dans le test (cela peut varier sur une autre machine ; ce qui compte,
c'est que tu aies écrit ta prédiction avant). La session **ne** se fige **pas** : ton SSH arrive depuis VirtualBox, qui
est à l'intérieur du même réseau `10.0.2.0/24`, et pour cela la passerelle n'est pas nécessaire. `ping -c 1 10.0.2.2`
répond, pour la même raison. `ping -c 1 1.1.1.1` ne répond pas (`100% packet loss`) : il est hors de ton réseau et la
passerelle n'existe pas. Et `ping -c 1 ubuntu.com` échoue avant d'envoyer quoi que ce soit
(`Temporary failure in name resolution`) : tes DNS sont eux aussi hors du réseau. **Que SSH marche ne prouve pas que le
serveur ait une sortie.**

**Révision.** 1, b : tu es par SSH et le changement peut te couper ; `try` revient en arrière si tu ne confirmes pas.
2, b : *Reverting.* a remis le réseau mais pas le fichier, et le redémarrage lira le fichier. 3, b : `try` a déjà laissé
la configuration appliquée ; ce qui reste, c'est interroger la machine, pas relever le réseau par SSH. 4, b : tu n'as
plus de réseau, donc tu entres par la porte qui n'en dépend pas ; `try` ne tourne pas, donc attendre ne remet rien.
5, a : même si c'est seulement le DNS, tu es par SSH, et un changement de réseau s'essaie avec le filet de sécurité en
place.

---

## Sources de la leçon

1. Netplan, « netplan-try » : applique la configuration et la remet toute seule si tu ne la confirmes pas ; délai de
   120 secondes. Dans « Known issues », il demande de vérifier que le réseau est vraiment revenu et de revoir le
   fichier avant de redémarrer.
   https://netplan.readthedocs.io/en/stable/netplan-try/
2. Netplan, « netplan-apply » : applique la configuration actuelle au système en marche.
   https://netplan.readthedocs.io/en/stable/netplan-apply/
3. Netplan, « netplan-generate » : convertit le YAML en configuration du système, se lance « at boot » et lit
   `/lib/netplan`, `/etc/netplan` et `/run/netplan`.
   https://netplan.readthedocs.io/en/stable/netplan-generate/
4. Netplan, « YAML configuration » (`addresses`, `routes`, `nameservers`, `dhcp4`, `match`, `set-name`).
   https://netplan.readthedocs.io/en/stable/netplan-yaml/
5. Netplan, guides d'utilisation : adresse statique et DNS. https://netplan.readthedocs.io/en/stable/examples/
6. Ubuntu Server, « Configuring networks » : identifier les interfaces avec `ip`, adresses, passerelle et DNS.
   https://documentation.ubuntu.com/server/explanation/networking/configuring-networks/
7. Ubuntu, page de manuel de `ip(8)` en 26.04 (option `-br`, « Print only basic information in a tabular format »).
   https://manpages.ubuntu.com/manpages/resolute/en/man8/ip.8.html
8. Ubuntu, page de manuel de `ip-link(8)` en 26.04 (`ip link set DEVICE up|down`).
   https://manpages.ubuntu.com/manpages/resolute/en/man8/ip-link.8.html
9. Ubuntu, page de manuel de `resolvectl(1)` en 26.04 (« Shows the global and per-link DNS settings currently in
   effect »). https://manpages.ubuntu.com/manpages/resolute/en/man1/resolvectl.1.html
10. Oracle, *VirtualBox User Manual*, « Networking details » : avec NAT et un seul adaptateur, la machine reçoit
    `10.0.2.15`, la passerelle `10.0.2.2` et le DNS `10.0.2.3` ; avec une adresse fixe, la règle de redirection doit
    porter l'adresse de la machine. https://www.virtualbox.org/manual/topics/networkingdetails.html

Mesure propre : chaque sortie citée a été mesurée le 2 décembre 2026 sur la machine virtuelle de la leçon 00 (Mac avec
Apple silicon, VirtualBox 7.2.22, Ubuntu 26.04.1 arm64, netplan.io 1.2, systemd 259). Parmi ce qui a été mesuré :
l'interface éteinte sans adresse et la session figée pendant 15 secondes qui s'est rétablie ; l'interface revenue au
bout de 6 secondes ; `netplan try` avec une mauvaise adresse qui est revenu en arrière au bout de 28 secondes et a
laissé le fichier avec la mauvaise adresse ; le code de sortie `0` de `try` aussi bien en acceptant qu'en revenant en
arrière ; et le DNS du Mac du test (celui du réseau où se trouvait le Mac) différent de celui que dit le manuel.

Règles du cours, sans source externe :

- « Une interface s'éteint depuis la console » : elle existe parce que, par SSH, tu coupes la connexion par laquelle tu
  allais la rallumer.
- « Après un *Reverting.*, corrige le fichier avant toute autre chose » : elle vient de la mesure de l'étape 5 ; la
  documentation de `try` dit qu'il remet la configuration, et ce que nous avons mesuré, c'est que le fichier que tu
  avais déjà écrit ne change pas.

---

## Ce que fait Hábil

Chez Hábil, nous exploitons et modernisons l'infrastructure où tournent des systèmes qui ne peuvent pas tomber en
panne : serveurs, réseaux, sauvegardes et déploiements. Chaque changement de réseau en production, nous le faisons
comme dans cette leçon : lu avant, essayé avec un filet de sécurité et vérifié sur la machine, pas dans le message de
la commande. Si ton équipe a des serveurs que personne n'ose toucher, parlons-en : la première conversation est sans
frais. https://www.habil.mx/fr/
