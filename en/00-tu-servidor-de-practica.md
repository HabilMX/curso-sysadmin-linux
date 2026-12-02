# Lesson 00 — Your practice server

**By Dorian Chávez, founder of Hábil and integration architect.**

**Before you read, five words.** One line each; the rest come in the step where they are used.

- **Server:** a computer that exists to serve other computers. It almost never has a screen or a keyboard: you get
  into it from another machine.
- **Virtual machine:** a complete computer that lives inside a program on your computer. It has its own disk, its own
  memory and its own operating system, and if you break it, you throw it away and make another one.
- **SSH:** the normal way to get into a server from another computer. It travels over the network.
- **Console:** the screen of the virtual machine itself. It does not use the network; it is like sitting in front of
  the server.
- **Snapshot:** a photo of the whole virtual machine at a given moment. If something goes wrong later, you go back to
  the photo and it is as if nothing had happened.

**What you take away:** a virtual machine with Ubuntu Server 26.04 that is yours and nobody else's; you know how to get
into it by SSH and by the console, and you know how to take a snapshot and go back to it. With that you can make
mistakes in the thirteen lessons that follow without fear of losing anything.

**This lesson's new idea (the only one that is assessed):** a server has no screen: it is created, it is turned off, and
you get into it from another machine. In this course you have **two doors**: SSH, which depends on the network, and the
console, which does not.

**In what order it goes:** you download what you need (step 1), you create the virtual machine (step 2), you install
Ubuntu Server (step 3), you get in by SSH (step 4), you cut the network and get in by the console (step 5), you take a
snapshot and go back to it (step 6), and you decide when to use each door (step 7).

---

## The scene

*An invented scenario.*

Friday, 11:40 p.m. Diego has been in charge of an online store's server for three weeks. They ask him for something
simple: «close all the ports except the ones for the website». He gets in by SSH, types the firewall rule, turns it on
and presses Enter.

The terminal goes still. The cursor blinks. He types something else and nothing happens.

Diego has just closed all the ports. **Including 22, the one he himself was getting in through.** The server is still
alive, the website is still serving customers, and nobody can get in to fix it. The server is in a data center 400
kilometers away, and the provider's emergency console does not open until Monday.

Diego did not mistype the command: he did exactly what the command said. What he lacked was **a second door**, one that
did not depend on the network he was about to close, and a photo of the server from before the change to go back to.

In this lesson you build both before touching anything important. In lesson 08 you are going to close ports for real,
and if something does not work the first time, you will be able to go back in minutes to a known photo.

---

## Before you start

**What you need:**

- A computer with **8 GB of memory or more** and **about 30 GB free** on disk. It is a course estimate, not a measured
  minimum: the virtual machine uses 2 GB of memory and grows up to 20 GB of disk, the installation image weighs almost
  3 GB, and each snapshot takes up space of its own.
- An internet connection for the two downloads.
- Permission to install programs on your computer. If it is from your work or your school, ask first.

**What we are going to create it with: VirtualBox 7.2.** It is free, it is free software and it exists for Mac, Linux
and Windows with the same interface, so the lesson is a single one for all three (the differences are marked). It has
the three things this course needs: a console that does not depend on the network, snapshots and the possibility of
adding a second disk (you use it in lesson 09). We reviewed four other tools before choosing; at the end of the lesson
it says why we do not use them.

**Why a virtual machine and not a container:** what you learn in this course —the machine's network, the clock, the
disk, the services that start on their own, the firewall— is exactly what a container borrows from the computer where
it runs. In a container you could not practice it.

**How tested each path is.** Each step is followed on a real machine before the course is published. Today it stands
like this:

| Your computer | Status of this lesson |
|---|---|
| Mac with Apple silicon (M1 onwards) | ✅ **Tested** on Nov 21, 2026, one run, on a 32 GB Mac with VirtualBox 7.2.22 and the arm64 image: installation, SSH, console and snapshot. The virtual machine was created with commands (`VBoxManage`), not with the **New** window: the names of the fields in step 2 are checked before publishing |
| Linux on a normal PC (Ubuntu, Mint and similar) | ⏳ **Not tested yet**: it is tested before the course is published |
| Windows 11 | ⏳ **Not tested yet** |

Where a step changes depending on your computer, the lesson tells you with a label: **[Mac]**, **[Linux]** or
**[Windows]**.

**How AI comes in here.** First you predict, you do and you read the screen: the exact message is the first evidence.
If something does not match, you can ask an AI to help you **interpret** the message, but do not paste commands that
change the network or SSH: those are typed by hand and predicted. The exercises marked «without AI» are done without
it.

**Course rule, from today:** every command that changes the network, the SSH access or the permissions, or that deletes
something, **is typed by hand and predicted before you press Enter.** Predicting is writing, in one line, what you think
is going to happen. In this lesson there are five such actions (cutting the network, reconnecting it, installing the
SSH server if it turns out to be needed, restoring a snapshot and the port forwarding); you recognize them because they
carry the **Predict** sign.

**How long it takes:** about 75 minutes the first time, almost all of it waiting for downloads (estimated; we adjust it
with the first group of students).

---

## Step 1 · Download VirtualBox and Ubuntu Server

**VirtualBox.** Go to the downloads page, https://www.virtualbox.org/wiki/Downloads , and download the version 7.2
package for your system. You do not need the *Extension Pack*: it is another license and this course does not use it.

- **[Mac]** The package for «macOS / Apple Silicon hosts».
- **[Linux]** The package for your distribution, from the «Linux distributions» list.
- **[Windows]** The «Windows hosts» package.

Install it like any program.

**Ubuntu Server 26.04 LTS.** It is the long-term support version that came out on April 23, 2026; it has standard
security updates until May 2031. The installation image changes depending on your computer's type of processor:

| Your computer | Image | Where |
|---|---|---|
| **[Mac]** Apple silicon (arm64) | `ubuntu-26.04.1-live-server-arm64.iso` | https://cdimage.ubuntu.com/ubuntu/releases/26.04/release/ |
| **[Linux]** and **[Windows]** on a PC (x86_64) | `ubuntu-26.04.1-live-server-amd64.iso` | https://releases.ubuntu.com/26.04/ |

⚠️ The Mac one is **not** on `releases.ubuntu.com`; it is on `cdimage.ubuntu.com`. If you download the PC one on a Mac
with Apple silicon, the virtual machine does not start: on those Macs, VirtualBox only runs systems made for Arm
processors.

**Check that the download arrived complete.** On the same page there is the `SHA256SUMS` file, with the «fingerprint» of
each image. Get the fingerprint of yours and compare it:

```bash
shasum -a 256 ubuntu-26.04.1-live-server-arm64.iso     # [Mac]
sha256sum ubuntu-26.04.1-live-server-amd64.iso         # [Linux]
```

```powershell
Get-FileHash ubuntu-26.04.1-live-server-amd64.iso      # [Windows], en PowerShell
```

The two fingerprints have to be **identical, letter by letter**. If a single one differs, the download was cut off or
got corrupted: delete it and download it again. Installing from a damaged image gives strange errors halfway through
the installation, and an incomplete download is one of the first causes worth ruling out.

---

## Step 2 · Create the virtual machine

Open VirtualBox and press **New**. Fill it in like this. Careful: this screen was measured only on the Mac and by
commands; if on your system a name does not match, do not guess: look for the field that does the same thing and, when
in doubt, leave the value it brings.

| Field | What you put | Why |
|---|---|---|
| Name | `servidor` | You are going to type it in commands; short and without spaces |
| ISO Image | The one you downloaded in step 1 | It is the «installation disk» |
| Type and version | Linux, Ubuntu (64-bit) (**[Mac]** «Ubuntu (ARM 64-bit)») | VirtualBox adjusts the rest based on this |
| Unattended installation (*Install OS Using Unattended Installation*) | **Unchecked** (or «Skip» checked, depending on how it appears) | You are going to go through the installer yourself; that way you understand it (**[Mac]** on Arm the unattended one does not exist and the option may not appear) |
| Memory | **2048 MB** | Enough for the whole course |
| Processors | **2** | |
| EFI | **Enabled** | It is the configuration measured on the Mac and the one the course uses |
| Hard disk | **New, 20 GB** | It grows as you use it; it does not set aside the 20 GB from the start |

Press **Finish**. Do not start it yet. In its settings, **Network → Adapter 1** has to say **NAT** (it is what it
brings); do not choose *Bridged Adapter*, which would put it on your home or office network.

**Open the second door before you need it: the port forwarding for SSH.** Your virtual machine is going to be on a
private network that VirtualBox sets up for it (it is called NAT). From your computer it cannot be seen, unless you tell
VirtualBox: «whatever arrives at port 2222 of my computer, send it to port 22 of the virtual machine». 22 is the SSH
port.

With the virtual machine **turned off**, in your computer's terminal (on **[Windows]**, PowerShell):

```bash
VBoxManage modifyvm servidor --natpf1 "guestssh,tcp,127.0.0.1,2222,,22"
```

> 📝 **Predict.** This command changes the network: type it by hand. Before pressing Enter, write in one line which
> address and which port you are going to connect to afterwards to get in by SSH. The answer is in step 4.

`127.0.0.1` means «only from this same computer». That way, nobody else on your network can knock on your practice
server's door.

> **[Mac]** If the terminal answers `command not found: VBoxManage`, VirtualBox is installed after all: use the full
> path, `/Applications/VirtualBox.app/Contents/MacOS/VBoxManage`, instead of `VBoxManage` (measured on Nov 21, 2026 on
> the test Mac).

> **[Windows]** If `VBoxManage` is «not recognized as a command», it is installed but not on the path. Look for it in
> the folder where VirtualBox was installed (not tested yet on Windows).

---

## Step 3 · Install Ubuntu Server

Select `servidor` and press **Start**. A window opens: that window **is the console** of your virtual machine. In about
20 seconds the installer appears. There is no mouse here: you move with the arrow keys, **Tab** to change field, the
**space bar** to check and **Enter** to accept.

Most screens are accepted as they come. These four are not:

**1. Language.** Choose English. The installer then matches what you read in this lesson. (If you choose another
language, you will notice that **several screens stay in English** anyway: network, proxy, mirror, disk, Ubuntu Pro and
*snaps*. It is not a mistake of yours: that is how the installer comes.)

**2. Keyboard: the one of your physical keyboard, not the one of your language.** If your keyboard is the Mexican one,
choose **Latin American**. If you choose another one, the installer does not complain, but the symbols come out
swapped: when we measured it, the `;` came out as `ñ` and the `-` came out as `'`. You are going to type many symbols in
this course.

**3. Your user.** Put your name, a name for the server (`servidor` is fine), your username (lowercase and without
accents, for example `alumna`) and a password you will remember. It is a practice machine that can only be seen from
your computer, but the password is still yours: do not reuse it from another account.

**4. The one most often forgotten: «Install OpenSSH server».** On the SSH screen, the box comes **off**. Go down to it
and check it with the **space bar**; it has to show `[X]`. If you do not check it, there is no SSH server and step 4 does
not work.

On the featured *snaps* screen, do not check any.

The installation takes **about 4 minutes**. When it says *Reboot now*, press it. If it complains that it cannot eject
the installation disk, remove it from the window's menu (Devices → Optical Drives) and press Enter.

In **about a minute** the login screen appears:

```
servidor login:
```

Type your username and your password (the password is not shown while you type it; that is normal). You are now in **through
the console**.

> **[Bulgarian]** The installer does not have Bulgarian in its list of languages. Choose English; everything else is the
> same.

> **[Linux]** If your computer has **Secure Boot** turned on, it may happen that VirtualBox installs but no virtual
> machine starts, because the system does not let a VirtualBox piece it does not recognize be loaded. How to solve it is
> being measured; this note is completed before the course is published.

---

## Step 4 · Get in by SSH

Now get in the way you get into a real server: from another machine, over the network. Leave the console window open
and, in the terminal of **your computer**, type:

```bash
ssh -p 2222 alumna@127.0.0.1
```

Change `alumna` to your username. `-p 2222` is the port you opened in step 2; VirtualBox sends it to port 22 of the
virtual machine.

The first time it asks you whether you trust the server's fingerprint. Type `yes` only if the command says `127.0.0.1`
and port `2222`, and you have just created this virtual machine. Then, your password. If one day a warning appears that
the fingerprint **changed**, type `no` and go to «Not running?».

Once inside, ask it who it is:

```bash
cat /etc/os-release
```

It has to say `Ubuntu 26.04.1 LTS`. Compare with your prediction from step 2: you got in to `127.0.0.1`, port `2222`.

Look at the memory too:

```bash
free -m
```

You gave it 2048 MB. On the test Mac, the total said **1498**; write down yours, it may vary. It is normal for the total
to be less than what you gave it, and in lesson 09 you see how this table is read.

**If it does not let you in:**

| What you see | Most probable cause |
|---|---|
| `Connection refused` | You did not check OpenSSH in step 3, or the virtual machine is still starting |
| `Connection timed out` | The forwarding from step 2 is missing (it is set with the virtual machine turned off) |
| `Permission denied` | Username or password; remember that the username is lowercase |

If you did not check OpenSSH: get in by the console and type by hand `sudo apt install openssh-server`.

> 📝 **Predict.** This command changes the SSH access. Write what you think it installs and from where you will be able
> to get in afterwards. (It installs the SSH server inside your virtual machine; you keep getting in only through
> `127.0.0.1`, port `2222`.) Then, try only `ssh -p 2222 your-user@127.0.0.1` again.

---

## Step 5 · Cut the network and get in by the console

Now you are going to do, on purpose and without risk, what happened to Diego: leave the server without a network. That
way you will know, with your own eyes, which door closes and which does not.

Before cutting, set up the place: leave your SSH session from step 4 open and open **another terminal on your
computer** (another window or tab). In that second terminal, not inside SSH, unplug the virtual network cable:

```bash
VBoxManage controlvm servidor setlinkstate1 off
```

> 📝 **Predict.** This command changes the network: type it by hand. Write two lines: what happens to your SSH session,
> and what happens to the console window.

Now try both doors:

1. **SSH.** In the second terminal try a new session, with a limit of five seconds so you do not end up waiting:
   ```bash
   ssh -o ConnectTimeout=5 -p 2222 alumna@127.0.0.1
   ```
   **It does not connect.** The first window, the one you already had open, stops responding: do not close it yet.
2. **Console.** Go to the virtual machine's window. If you see your prompt, you are already in from step 3; if you see
   `servidor login:`, type your username and your password. **You get in with no problem.**

From the console, look at the network:

```bash
ip a
```

Look for your network interface (the one that is not called `lo`). It is going to say `NO-CARRIER` and `DOWN`: there is
no cable. The server is still alive, you are still in, and the network does not exist. **That is your emergency exit.**

Reconnect the cable, from the second terminal of your computer:

```bash
VBoxManage controlvm servidor setlinkstate1 on
```

> 📝 **Predict.** This also changes the network: type it by hand. What do you think happens with the frozen session, and
> with a new one?

Wait a few seconds and check that SSH gets in again. If the frozen session does not recover, close it with **Enter**,
then `~` and then `.` (in that order), and open a new one.

> **[Mac]** The window's console is the only one there is: on Arm virtual machines, VirtualBox does not offer a serial
> port. For this course you do not need another one.

---

## Step 6 · Take a photo and go back to it

A snapshot saves the disk, the memory and the complete state of the virtual machine. VirtualBox does not limit how many
you take, but each one takes up disk space.

**Take the photo** with the virtual machine on (it takes a few seconds):

```bash
VBoxManage snapshot servidor take limpia --description "Recién instalado, antes de tocar nada"
```

**Break something on purpose.** Get in by SSH and create a test file:

```bash
echo "esto no debería sobrevivir" > ~/prueba.txt
ls ~
```

`prueba.txt` is there.

**Go back to the photo.** Restoring discards **everything** that changed since you took `limpia`: not just
`prueba.txt`. If you wanted to keep the current state, you would first take another snapshot (for example,
`antes-de-restaurar`). Here it is not needed: what is there is disposable.

> 📝 **Predict.** Restoring deletes changes: type the commands by hand. First, write which file is going to be lost and
> confirm that `limpia` is the photo you want.

This is the procedure that was measured: close your SSH session (`exit`), turn off the virtual machine, restore and
start it again.

```bash
VBoxManage controlvm servidor poweroff
VBoxManage snapshot servidor restore limpia
VBoxManage startvm servidor --type gui
```

`poweroff` is like pulling the plug: whatever had not been written to disk is lost. On this practice machine, which you
are going to restore anyway, it does not matter. A real server is never turned off this way: it is turned off from the
inside, and you see that in lesson 05.

Since you took `limpia` with the machine on, the photo also saved its memory. On starting, the virtual machine
**continues from the moment of the photo**, with the session it had open in the console: you may not see the login
screen, but your prompt. Right there, or by getting in by SSH, look for the file:

```bash
ls ~
```

`prueba.txt` no longer exists. It never happened.

You can also do it from the VirtualBox window, in the **Snapshots** tab: **Take** and **Restore**. The commands are
useful so you can do it just as fast when you are in a hurry.

**The rule for the rest of the course:** before touching the network, SSH, the firewall or the permissions, **take a
snapshot with a name that says what you are going to do** (`antes-de-firewall`, `antes-de-netplan`). If something goes
wrong, you go back to a known photo in minutes, instead of rebuilding the server.

---

## Step 7 · SSH or console?

You now know the two doors. They are not interchangeable:

| | SSH | Console |
|---|---|---|
| Depends on the network | Yes | No |
| What it is for | Everyday work | Emergencies and whatever cuts the network |
| Copy and paste, several windows | Yes, from your terminal | Limited |
| Works if you make a mistake with the firewall | No | Yes |
| On a real server | It is always there | The provider gives it, sometimes late or at a cost |

**You work through SSH. The console is the door you keep in reserve** for when SSH closes.

And a habit you are going to use in lesson 07: when you change something about SSH, **leave open a session that already
works** and test the change from a second one. If the second one does not get in, the first one is still there to undo
it.

---

## How it is checked

| Objective | What has to happen |
|---|---|
| 0.1 Create and get in by SSH | `ssh -p 2222 your-user@127.0.0.1` gets in, and `cat /etc/os-release` says Ubuntu 26.04 |
| 0.2 Console and snapshot | With the network cut you get in by the console; the `limpia` snapshot exists, and on restoring it `prueba.txt` disappears |
| 0.3 SSH or console | The review below: 4 out of 5 |

**Run it with `verifica`.** It checks all of this from your computer, without going into the console. It is in the
course folder: if you don't have it yet, get it with `git clone https://github.com/HabilMX/curso-sysadmin-linux.git`
or, without git, from that same page with **Code → Download ZIP** (once unzipped, the folder is called
`curso-sysadmin-linux-main`). Go into the folder with `cd` and, in the terminal of **your
computer** (not inside the virtual machine), run:

```bash
bash verifica 00 your-user
```

Replace `your-user` with the one you created in step 3. `verifica` only reads: it creates nothing, deletes nothing and
changes nothing. It checks that VirtualBox and the `servidor` virtual machine exist, that the adapter is on NAT with
the forwarding from `127.0.0.1:2222` to 22, that the machine is on with its network cable connected, and that the
`limpia` snapshot exists. At the end it gets in **once** by SSH (it asks for your password) to see that it is Ubuntu
26.04 and that `prueba.txt` no longer exists. So as not to write anything on your computer, it only gets in if your computer already knows the server's
fingerprint, the one you accepted with `yes` in step 4. Each line says what it measured and, if something comes out
red, which step to repeat. Its messages are in Spanish, like the names `servidor` and `limpia`.

> **[Windows]** Run it in *Git Bash*, which is installed together with Git for Windows. Not measured on Windows yet.

`verifica` checks objectives 0.1 and 0.2. The review (0.3) and your predictions you check yourself, with «Compare
your answers».

There are two things `verifica` cannot see, because they already happened: you tick those yourself.

- [ ] With `setlinkstate1 off`, SSH did not connect and the console did (step 5).
- [ ] You created `prueba.txt` before restoring `limpia`, and afterwards it was gone (step 6).

**Leave the virtual machine as it is.** Lesson 01 starts from here.

### Not running?

| You see | Probable cause | What you do |
|---|---|---|
| `VBoxManage: command not found` | **[Mac]** The installer does not leave it on the command path (measured) | Use the full path: `/Applications/VirtualBox.app/Contents/MacOS/VBoxManage` |
| `Connection timed out` or `Connection refused` when getting in by SSH | The virtual machine is turned off, the forwarding from step 2 is missing, or OpenSSH was not installed | Look at the virtual machine's window; repeat step 2; if OpenSSH is missing, the rescue in step 4 |
| `REMOTE HOST IDENTIFICATION HAS CHANGED` | The server's fingerprint changed: it happens if you recreated the virtual machine | Type `no`. Confirm on the console that it is your freshly recreated machine, and only then delete that entry with `ssh-keygen -R "[127.0.0.1]:2222"` |
| The console does not ask for a username | The console session was already open (also after restoring) | You are already in: type your command |

---

## Your exercises

1. **A photo before the change** (without AI). Take a snapshot called `antes-del-ejercicio`. Create three files with
   whatever names you like. Go back to `antes-del-ejercicio` and check that all three disappeared. Write in one line
   what is lost when restoring, besides the three files.
2. **Predict and check** (without AI). With the network cut (`setlinkstate1 off`), first write what you think
   `ping -c 3 ubuntu.com` answers from the console. Run it and compare. Reconnect the network.
3. **What your virtual machine knows about itself.** Through SSH, run `hostname`, `whoami`, `uptime` and `df -h /`. Write
   what each one answered, in one line, in your own words. Do not guess: if you do not understand a piece of data, write
   it down as a question; you solve it in lessons 02 and 09.

**Review.** For each situation write **SSH or console, and a one-sentence reason**. You pass if you get 4 out of 5 right
and, in each right answer, your reason names what decides it: whether there is a network, whether you need to copy and
paste or several windows, or whether it is the emergency door.

1. You are going to install a package and you want to copy the command from this lesson.
2. You have just turned on the firewall and your SSH session froze.
3. You changed the server's IP address and you no longer know which one it ended up with.
4. You need to review ten configuration files, one by one, in two windows.
5. You disabled password login and your SSH key does not work.

---

## To wrap up

Diego did not need to type the commands better; he needed a second door and a photo from before. You already have both,
and you built them before you needed them: the emergency exit is prepared before the change.

What you take away from here:

- A server has no screen: you get into it by **SSH**, which depends on the network.
- The **console** does not depend on the network: in this course it is your reserve door. On a real server, check which
  emergency console the provider gives you.
- Before changing the network, SSH, the firewall or the permissions: **a named snapshot**.
- A command that cuts the network **is typed by hand and predicted** before you press Enter.

In lesson 01 you learn to read, cut and reconfigure safely the network your virtual machine already comes with. You are
going to cut an interface from the console, on purpose, and predict what happens to your SSH session before doing it.

---

## Compare your answers

**Step 2, prediction.** You connect to `127.0.0.1`, port `2222`. VirtualBox sends it to port 22 of the virtual machine.

**Step 5, prediction.** The SSH session freezes and a new one does not connect, because SSH travels over the network. The
console keeps working, because it is the virtual machine's screen and does not use the network.

**Exercise 1.** **Everything** that changed since the photo is lost: files, packages, configuration and the session you
had. If you wanted to keep something, you would first take another snapshot.

**Exercise 2.** `ping` does not get through: without a cable there is no way out. Depending on the moment, you will see
that it does not find the name or that the network cannot be reached. Both answers say the same thing: there is no
network.

**Review.** 1, SSH: the network works and you need to copy and paste. 2, console: SSH travels over the network and the
firewall has just blocked its way; the console does not depend on the network. 3, console: without knowing the address
there is nowhere to connect to over the network. 4, SSH: it is everyday work and you need several windows. 5, console:
the SSH door no longer lets you through, so you get in by the emergency one.

---

## Why VirtualBox and not another tool

Before writing this lesson we reviewed five ways of creating the virtual machine against what the course needs: that it
works the same on Mac, Linux and Windows, that it has a console without network, snapshots and a second disk, that it is
maintained and that it is free and open.

| Tool | Why not |
|---|---|
| **Multipass** | Very easy to use, but it does not let you add a second disk and it has no console: if you cut the network, there is no normal way in |
| **Lima** | No interactive console, no real support on Windows, and on Mac its snapshots do not work with the option it brings by default |
| **UTM** | Excellent, but it only exists for Mac |
| **QEMU directly** | It meets everything, but the command is different on each system and it has no interface: too much to start with |

VirtualBox is the one we chose: it meets the requirements according to its documentation and the Mac path has already
been measured; Linux and Windows are measured before publishing. The detail is in the lesson's research.

---

## Lesson sources

1. Canonical, «Canonical releases Ubuntu 26.04 LTS Resolute Raccoon», April 23, 2026.
   https://ubuntu.com/blog/canonical-releases-ubuntu-26-04-lts-resolute-raccoon
2. Ubuntu, «Release cycle»: standard support until May 2031. https://ubuntu.com/about/release-cycle
3. Ubuntu, Ubuntu Server 26.04 images for PC (amd64): https://releases.ubuntu.com/26.04/ ; and for Arm
   (arm64): https://cdimage.ubuntu.com/ubuntu/releases/26.04/release/
4. Oracle, *Oracle VirtualBox User Manual* (version 7.2): host systems, Arm virtual machines («Virtual
   machines must use an Arm-based guest operating system»), no unattended installation or serial port on Arm,
   NAT port forwarding, snapshots («imposes no limits on the number of snapshots») and `VBoxManage`.
   https://www.virtualbox.org/manual/UserManual.html
5. VirtualBox, «Changelog»: version 7.2.22, October 20, 2026. https://www.virtualbox.org/wiki/Changelog
6. VirtualBox, «Licensing FAQ»: the base package is GPL version 3. https://www.virtualbox.org/wiki/Licensing_FAQ
7. Multipass, documentation: the disk can only grow («The disk size can only be increased»), no second disk.
   https://documentation.ubuntu.com/multipass/latest/
8. Lima, FAQ: «You have to use limactl shell <INSTANCE> (or lima) instead of the video console».
   https://lima-vm.io/docs/faq/

Our own measurement: the lesson was followed in full on a Mac with Apple silicon on November 21, 2026, with
VirtualBox 7.2.22 and `ubuntu-26.04.1-live-server-arm64.iso`. The times (installer in ~20 s, installation of ~4 min,
first start in ~1 min), the installer's stumbling blocks and the result of each step come from that measurement.

Course rules, with no external source:

- «Every command that changes the network, the SSH access or the permissions, or that deletes something, is typed by
  hand and predicted»: it exists because a command copied without understanding it is the one that takes a server down.
- «Before a risky change, a named snapshot»: it exists so that making a mistake costs minutes and not days.

---

## What Hábil does

At Hábil we operate and modernize the infrastructure where systems that cannot fail run: servers, networks, backups and
deployments, with the same discipline as this lesson —an emergency exit before every change— applied to production. If
your team has servers that nobody dares to touch, let's talk: the first conversation is at no cost.
https://www.habil.mx/en/
