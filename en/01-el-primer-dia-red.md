# Lesson 01 — The first day: network

**By Dorian Chávez, founder of Hábil and integration architect.**

**Before you read, six words.** One line each; the rest come in the step where they are used.

- **Interface:** the server's «network card», as the system sees it. It has a name (`enp0s8`, `enp0s3`) and it can be
  up (`UP`) or down (`DOWN`).
- **IP address:** the number the network uses to find your server, for example `10.0.2.15`. The `/24` that goes with
  it says how big its network is.
- **Gateway:** the machine your server hands everything to that goes outside its network. In the routing table it
  shows up as `default via …`.
- **DNS:** the service that turns a name (`ubuntu.com`) into an IP address.
- **DHCP:** the automatic way of receiving an address, a gateway and DNS when you connect. The opposite is a
  **static** configuration: you write it yourself.
- **Netplan:** the place where Ubuntu keeps how the network should be set up. They are text files in
  `/etc/netplan/`.

**What you take away:** you know how to read a server's network in four commands, cut an interface from the console
knowing in advance what happens to your SSH session, and change the network's configuration with a test that undoes
itself if you make a mistake.

**This lesson's new idea (the only one that is assessed):** a server's network **is read before it is touched**, and
it is changed with `netplan try`, which normally puts it back by itself if you do not confirm. It is a safety net, not
a guarantee: the console and the snapshot are still there. And `try` puts back the network, **not the file**: you fix
the file yourself.

**In what order it goes:** you read your network and write it down (step 1), you take a snapshot (step 2), you bring
the interface down from the console (step 3), you change the network to a fixed address with `netplan try` (step 4),
you make a mistake on purpose and look at what comes back and what does not (step 5), and you decide when to use
`try`, when `apply` and when the console (step 6).

---

## The scene

*An invented scenario.*

Tuesday, 6:10 p.m. Sofía has to fix the address of a server that until today received it on its own. She writes the
change in the netplan file, runs `netplan try` and her SSH session freezes. She got a number wrong.

She does not panic: she knows `try` undoes itself. Two minutes later the terminal wakes up, the server says
*Reverting.* and everything works again. Sofía breathes out, thinks «it is back the way it was» and goes home.

Wednesday, 3:00 a.m. The server reboots to apply some updates. On startup, it reads the network configuration from
its files. **The file still has the wrong number.** Nobody fixed it: `try` put back the network that was working, but
the file stayed just as Sofía left it.

At 3:02 a.m. the server is alive, with an address nobody knows and unable to receive connections. At 7:00 a.m. the
first customers arrive.

In this lesson you are going to make Sofía's mistake on purpose, in your virtual machine, and see with your own eyes
what is undone and what is not.

---

## Before you start

**What you need:**

- Your `servidor` virtual machine from lesson 00, with `bash verifica 00 your-user` green.
- Both doors open: a terminal with SSH (`ssh -p 2222 your-user@127.0.0.1`) and the console window.

**How tested each path is:**

| Your computer | Status of this lesson |
|---|---|
| Mac with Apple silicon (M1 onwards) | ✅ **Tested** on Dec 2, 2026 on the same virtual machine as lesson 00 (VirtualBox 7.2.22, Ubuntu 26.04.1 arm64, netplan 1.2): every output you will see quoted comes from that measurement |
| Linux on a normal PC | ⏳ **Not tested yet** |
| Windows 11 | ⏳ **Not tested yet** |

**The name of your interface changes depending on your computer.** On the test Mac it is called **`enp0s8`**. On a PC
with Linux or Windows it is most likely called **`enp0s3`** (not tested). In this lesson we write `enp0s8`: **wherever
you see it, put the name your machine gives you in step 1.** If you type one that does not exist, the command answers
`Cannot find device` and changes nothing.

**The course rule still applies:** every command that changes the network is typed by hand and predicted before you
press Enter. In this lesson the four key moments carry the **Predict** sign, but the rule applies to all of them.

**How long it takes:** about 60 minutes (estimated; we adjust it with the first group of students).

---

## Step 1 · Read your network

Before touching a server's network, you read it. There are four questions and four commands. Run all of them **over
SSH**: reading changes nothing.

**What interfaces do I have, and what address does each one have?**

```bash
ip -br a
```

`-br` means «brief»: one line per interface. On the test Mac it answered:

```
lo               UNKNOWN        127.0.0.1/8 ::1/128
enp0s8           UP             10.0.2.15/24 metric 100 fd17:625c:f037:2:a00:27ff:fef2:dd81/64 fe80::a00:27ff:fef2:dd81/64
```

Read it by columns: **name**, **state**, **addresses**. `lo` is the interface the machine uses to talk to itself; it
does not go out to any network. The one that matters is the other one: `enp0s8`, up (`UP`), with the address
`10.0.2.15/24`. `metric 100` is the preference of that address compared with other routes; we do not use it today.
What follows (`fd17:…`, `fe80::…`) are IPv6 addresses; today we work with IPv4.

`/24` says that the first three parts of the number (`10.0.2`) are the network, and the last one (`15`) is your
machine inside it. To reach another machine `10.0.2.something`, your server does not need the gateway: it looks for
it directly.

> 💡 `ip a`, without `-br`, gives the same with a lot more detail. Use it when you need to see something the brief
> version does not bring.

**Which way do I go out to the internet?**

```bash
ip route
```

```
default via 10.0.2.2 dev enp0s8 proto dhcp src 10.0.2.15 metric 100
10.0.2.0/24 dev enp0s8 proto kernel scope link src 10.0.2.15 metric 100
…
```

The line that matters is the one that starts with `default`: **whatever is not on my network, send it to `10.0.2.2`
through `enp0s8`**. `10.0.2.2` is your gateway. `proto` says where the route came from: `dhcp`, meaning someone gave
it to it by DHCP. In your virtual machine, that someone is VirtualBox: its manual says that, with the NAT it comes
with and a single adapter, the machine receives `10.0.2.15` and the gateway `10.0.2.2`. That is what we measured;
**write down yours**. You may see one or two more lines; do not worry about them now. (In this course your server has
a single `default` route; a server with several is another lesson.)

**Who translates names for me?**

```bash
resolvectl dns
```

It answers with a line like `Link 2 (enp0s8): …` and one or more addresses. VirtualBox's manual says its usual DNS
is `10.0.2.3`; on the test Mac a different one came out: the one of the network the Mac was connected to. **Do not copy ours: write down yours.** What
should happen is that your interface shows up with at least one address.

**Do I really get through?**

```bash
ping -c 3 ubuntu.com
curl -sI https://ubuntu.com | head -1
```

`ping` sends three test messages and waits for an answer. If it answers, the server found the address of
`ubuntu.com` and reached it. `curl -sI` asks only for a web page's header: it checks that you also get through over
HTTPS. In the test it answered `HTTP/2 200`, which means «here it is»; if you get another three-digit number, you
also got through: what matters is that it answers.

**Now write it down.** This lesson's `verifica` compares what you read against the machine. Create the file
`~/mi-red.txt` with three lines, **with your data** (these are the ones from the test Mac):

```bash
nano ~/mi-red.txt
```

```
interfaz enp0s8
ip 10.0.2.15/24
puerta 10.0.2.2
```

In `nano` you save with **Ctrl + O** and Enter, and you exit with **Ctrl + X**.

---

## Step 2 · Take the photo before touching anything

From here on you are going to change the network. First, as the rule from lesson 00 says: a named snapshot. In the
terminal of **your computer** (not inside SSH):

```bash
VBoxManage snapshot servidor take antes-de-red --description "Lección 01, antes de tocar la red"
```

If something goes wrong in the next steps and you do not know how to go back, you turn it off and restore
`antes-de-red`, as in step 6 of lesson 00. It is the third door.

---

## Step 3 · Bring the interface down from the console

You are going to turn off the server's network card from the inside. That is why it is done from the **console**: if
you did it over SSH, you would cut the very network you are connected through, and you could not type the command to
bring it back up.

Set up the place: in your SSH terminal, leave a clock running that prints the time every two seconds.

```bash
while true; do date +%T; sleep 2; done
```

Now go to the **console window**, log in with your user if it asks you to, and type:

```bash
sudo ip link set enp0s8 down
```

> 📝 **Predict.** This command changes the network: type it by hand and with the name of your interface. Before
> pressing Enter, write two lines: what happens to the clock in your SSH terminal, and what you think happens when you
> bring the interface up again.

Look at both windows:

- **SSH:** the clock stops. The window does not close or give an error: it simply stops receiving.
- **Console:** you are still in. Ask the machine:

```bash
ip -br a show enp0s8
ip route
ping -c 1 10.0.2.2
```

In the test, the interface said `DOWN` **and no longer had an address**; `ip route` answered nothing, and `ping` said
`connect: Network is unreachable`. With no interface up, the server does not know where to send anything.

Bring it up, also from the console:

```bash
sudo ip link set enp0s8 up
```

> 📝 **Predict.** This also changes the network. How long do you think it takes for the address to come back? Does
> your SSH session recover or do you have to open another one?

Wait a few seconds and run `ip -br a show enp0s8` again. In the test, after **6 seconds** the interface was already
`UP`, with the same `10.0.2.15/24` and its `default` route: the system applied the netplan configuration again on its
own.

Now look at your SSH terminal: **the clock is back**, and it hands you all at once the hours that were stuck. In the
test, with the interface down for 15 seconds, the session froze for those 15 seconds and went on as if nothing had
happened: the address was the same, so the connection held. Stop the clock with **Ctrl + C**.

> ⚠️ **The session coming back is not guaranteed.** It came back because the cut was short and the address did not
> change. If it takes long or the address changes, the session does not come back: you close it with Enter, `~` and
> `.`, and open another one.

---

## Step 4 · Change the network to a fixed address, with a safety net

So far your server receives its address by DHCP. A server needs a **stable, known address**: the others have to find
it always in the same place. In production that is achieved in several ways (a fixed address, a reservation in DHCP,
whatever the provider offers); in this course you write it as fixed. You are going to leave the same address you
already have, but written by you, and change the DNS to two public ones: `1.1.1.1` and `9.9.9.9`.

**First, look at which files there are, read yours and keep a copy.** Over SSH:

```bash
sudo ls -l /etc/netplan/ /run/netplan/ /lib/netplan/
sudo cat /etc/netplan/00-installer-config.yaml
sudo cp /etc/netplan/00-installer-config.yaml ~/netplan-original.yaml
```

Netplan reads the `.yaml` files from those three folders and combines them. On the test Mac there was only one:
`/etc/netplan/00-installer-config.yaml` (the other two folders had none). **If you see another name, use yours in all
the commands of this lesson. If you see more than one file, stop here**: your machine is not the one from lesson 00,
and changing just one might not change the network.

On the test Mac, the installer left this file, readable only by `root` (`-rw-------`):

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

It is a YAML file: text where the spaces at the start of each line say what goes inside what. Read it from top to
bottom: it is the network (`network`), its wired interfaces (`ethernets`), the interface `enp0s8`, and two orders: ask
for an address by DHCP in IPv4 and in IPv6. `match` and `set-name` tie the name to the card by its MAC, the card's
factory number. **Those two lines belong to your machine: do not copy ours.**

**Now edit it:**

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

Leave it like this, **with your interface and your MAC** (what changes is marked with `# ←`):

```yaml
network:
  version: 2
  ethernets:
    enp0s8:
      match:
        macaddress: 08:00:27:f2:dd:81
      set-name: enp0s8
      dhcp4: false                 # ← no longer asks for an address
      dhcp6: false                 # ←
      addresses: [10.0.2.15/24]    # ← the address, written by you
      routes:                      # ← the gateway
        - to: default
          via: 10.0.2.2
      nameservers:                 # ← the DNS
        addresses: [1.1.1.1, 9.9.9.9]
```

In YAML **spaces rule**: in this file each level goes two spaces further in than the previous one, always with spaces
and never with a tab. If one line ends up misaligned, netplan does not understand the file.

**Check the writing before applying:**

```bash
sudo netplan generate
```

If it says nothing, netplan was able to read the file. That still does not prove the network works: you check that
with `try` and with the readings from step 1. If it complains about a line, fix it before going on. One warning that
may show up: `Permissions for /etc/netplan/00-installer-config.yaml are too open`. It means the file ended up readable
by everyone; you put it back with `sudo chmod 600 /etc/netplan/00-installer-config.yaml`.

**Test it with a safety net:**

```bash
sudo netplan try
```

> 📝 **Predict.** This command changes the network. Write what you think happens if you press **nothing**, and what
> happens if you press Enter.

`netplan try` applies the new configuration and asks you whether you want to keep it. In the test it looked like
this:

```
Do you want to keep these settings?

Press ENTER before the timeout to accept the new configuration

Changes will revert in 120 seconds
```

You have **120 seconds** (that is how it comes, according to the documentation). If you do not press Enter, the
network goes back to how it was. That is the safety net: if the change left you without SSH, you could not press
Enter, and after two minutes the server would go back by itself. **Normally.** Netplan's documentation warns that there
are known failures and asks you to check that the network really came back. That is why the console and the snapshot
stay open: if it does not come back, you get in by the console or restore `antes-de-red`.

Since this time the address does not change, your SSH session stays alive. **Press Enter.** In the test it answered
`Configuration accepted.`

**Check that it stuck:**

```bash
ip route
resolvectl dns
ping -c 3 ubuntu.com
```

In the test: `default via 10.0.2.2 dev enp0s8 proto static` (it no longer says `dhcp`: now you wrote it),
`Link 2 (enp0s8): 1.1.1.1 9.9.9.9`, and `ping` answered.

**And `netplan apply`?** You do not need it: when you pressed Enter, `try` had already left the configuration applied.
`apply` reads the netplan files and puts them into effect **without asking and without putting anything back**: it
brings the network up again even if nothing changed. In the test it took one second and the SSH session carried on,
but that is not guaranteed. That is why, in this course, `apply` is run **from the console**, when you no longer have
SSH or when an already tested change needs to be applied again.

You may see an `fd17:…` address again in `ip -br a`, and also in `resolvectl dns`, even though you put
`dhcp6: false`. `dhcp6: false` turns off one of the ways of receiving IPv6, not all of them: the system also accepts
the router's announcements (they are called RA, *Router Advertisements*), which can bring an address and a DNS. In the
test they showed up after bringing the interface down and up. Today we work with IPv4 and we are not going to change
them.

---

## Step 5 · Make a mistake on purpose and see what comes back

Now Sofía's mistake, on your practice machine. You are going to write a wrong address and test it with `try`.

**Take another photo first** (on your computer):

```bash
VBoxManage snapshot servidor take antes-del-error
```

Over SSH, open the file and change **only** the address, from `10.0.2.15/24` to `10.0.2.99/24`:

```bash
sudo nano /etc/netplan/00-installer-config.yaml
```

Test it with a short deadline, so you do not wait two minutes:

```bash
sudo netplan try --timeout 30
```

> 📝 **Predict.** Write three lines: what happens to your SSH session, what happens at 30 seconds, and what number you
> think the file says afterwards.

**What happened in the test:** the session froze right after the question. Your SSH was reaching `10.0.2.15` and that
address no longer existed, so nobody could press Enter. After **28 seconds** the terminal woke up all at once with
everything together:

```
Changes will revert in  1 seconds
Reverting.
```

The network went back to `10.0.2.15` and the session carried on. Check the network and then the file:

```bash
ip -br a show enp0s8
sudo grep addresses /etc/netplan/00-installer-config.yaml
```

The network says `10.0.2.15`. **The file still says `10.0.2.99`.** That is Sofía's mistake: `try` put back the network
that was working, but it did not touch the file you wrote before running it. Netplan's documentation says the
configuration is read again at boot, and asks you to check the file before rebooting. On this machine, the next reboot
or the next `apply` would read the file with the `10.0.2.99` (we did not measure it by rebooting: it is what the
documentation and the file say).

**Fix it yourself:** open the file, put the address back to `10.0.2.15/24`, and test again:

```bash
sudo nano /etc/netplan/00-installer-config.yaml
sudo netplan try
```

This time the session stays alive: press Enter. Check with `ip -br a` that it ended up as `10.0.2.15`.

**The rule you take with you:** when `try` says *Reverting.*, check that the network really came back (`ip -br a`,
`ip route`) and remember that **the file did not come back**. Before doing anything else, fix the file or put your
copy back.

---

## Step 6 · `try`, `apply` or console?

| | `netplan try` | `netplan apply` |
|---|---|---|
| Applies the file | Yes | Yes |
| Asks whether you keep it | Yes, with a countdown (120 s if you do not say otherwise) | No |
| If you lose the connection | Normally puts the network back by itself; check it | You stay without a network until you get in by the console |
| Fixes the file if you made a mistake | **No** | No |
| When you use it | Every time you change the network **from SSH** | **From the console**, to apply an already tested change again or to rescue the network |

And one more trap: in the test, `netplan try` ended with the same exit code, `0`, when we accepted and when it went
back. That number does not tell you which of the two happened, so you ask **the machine** for the answer: `ip -br a`,
`ip route` and `resolvectl dns`.

---

## How it is checked

| Objective | What `verifica` can see today | What you check yourself |
|---|---|---|
| 1.1 Read the network | Your `~/mi-red.txt` matches the machine: interface, address and gateway | — |
| 1.2 Bring the interface down and up | The interface is `UP`, with its address | That you brought it down and up from the console, and your predictions from step 3 |
| 1.3 Netplan | The address is `10.0.2.15/24` and fixed (`proto static`), the gateway is `10.0.2.2`, the DNS includes `1.1.1.1` and `9.9.9.9`, and the server finds `ubuntu.com` | That the netplan file says the same (`verifica` cannot read it) and what you saw in step 5 |

`verifica` looks at **how the network is today**. It cannot know what you did before or whether the netplan file would
survive a reboot: that is what your boxes below are for.

**Run it with `verifica`.** In the course folder (if you downloaded it for lesson 00, update it with `git pull` or
download the ZIP again), in the terminal of **your computer**:

```bash
bash verifica 01 your-user
```

It does not change your configuration or your files, neither on your computer nor in the virtual machine. What it does
do is get in by SSH and look up a name in DNS, so that stays in your server's logs, like any other entry. It checks
that the machine is on, with its cable connected and with the `antes-de-red` snapshot. Then it gets in **once** by SSH
(it asks for your password) and reads the network without `sudo`: the state of your interface, its IPv4 address, the
`default` route, your interface's DNS, whether `ubuntu.com` resolves, and your `~/mi-red.txt`. Each line says what it
measured.

> **[Windows]** Run it in *Git Bash*, as in lesson 00. Not tested yet on Windows.

There are things `verifica` cannot see, because they already happened. You tick those yourself:

- [ ] With the interface down, the SSH clock stopped and the console kept working (step 3).
- [ ] You saw `Reverting.` with the wrong address, and afterwards the file still had `10.0.2.99` (step 5).
- [ ] You fixed the file and `netplan try` ended with `Configuration accepted.` (step 5).

**Leave the virtual machine as it is**, with the fixed address. Lesson 02 starts from here.

### Not running?

| You see | Probable cause | What you do |
|---|---|---|
| `Cannot find device "enp0s8"` | Your interface has another name | Look it up with `ip -br a` and use yours |
| `netplan generate` complains about a line | Misaligned spaces or a tab in the YAML | Align each level with spaces, as in the example in step 4 |
| `Permissions … are too open` | The file ended up readable by everyone | `sudo chmod 600 /etc/netplan/00-installer-config.yaml` |
| Your SSH session does not come back after `try` | The cut was long or the connection closed | Enter, `~` and `.`; open another session. If it does not get in, go to the console |
| SSH does not get in and the console says another address | A wrong address stayed in the file and was applied | **The safe way out is the photo:** turn it off and restore `antes-de-red` (or `antes-del-error`) as in step 6 of lesson 00. If you prefer to fix it by hand, from the console: fix the file, `sudo netplan generate` and `sudo netplan apply`, and check with `ip -br a` |
| You set `10.0.2.15` as fixed, the console says `10.0.2.15` and SSH does not get in | Lesson 00's port 2222 rule does not carry the machine's address. With DHCP it is not needed; VirtualBox's manual asks for it when the address is fixed (on the test Mac it worked without it) | With the machine turned off, on your computer: `VBoxManage modifyvm servidor --natpf1 delete guestssh` and then `VBoxManage modifyvm servidor --natpf1 "guestssh,tcp,127.0.0.1,2222,10.0.2.15,22"`. Predict it: it changes the network |
| None of the above | — | Restore `antes-de-red` as in step 6 of lesson 00 and start step 3 again |

---

## Your exercises

1. **Read a network that is not yours** (without AI). This is the output of `ip -br a` and `ip route` from an invented
   server. Write its interface, its address, its gateway and whether the address is fixed or by DHCP.
   ```
   lo               UNKNOWN        127.0.0.1/8 ::1/128
   ens18            UP             10.20.30.40/24
   default via 10.20.30.1 dev ens18 proto static
   10.20.30.0/24 dev ens18 proto kernel scope link src 10.20.30.40
   ```
2. **Predict and check** (without AI). From the **console**, bring your interface down. Before running
   `resolvectl dns`, write what you think it answers. Run it, compare and bring the interface back up.
3. **The wrong gateway.** Take a snapshot `antes-de-la-puerta`. In the netplan file, change the gateway (`via`) from
   `10.0.2.2` to `10.0.2.9`, which does not exist. Before running `sudo netplan try --timeout 60`, write your
   prediction for four things: does your SSH session freeze? does `ping -c 1 10.0.2.2` answer? does
   `ping -c 1 1.1.1.1` answer? does `ping -c 1 ubuntu.com` answer? While the countdown runs, open **another** SSH
   session and try them. Do not press Enter: wait for the `Reverting.` and **put the file back to `10.0.2.2`** (you
   already know why).

**Review.** For each situation choose **one option and write a one-sentence reason**. You pass if you get 4 out of 5
right and, in each right answer, your reason names what decides it: whether you are on SSH, whether the change can cut
you off, whether you no longer have a network or whether the file ended up wrong.

1. Over SSH, you are going to change the server's IP address. a) `sudo netplan apply` b) `sudo netplan try` c) bring
   the interface down
2. `try` said *Reverting.* and tonight the server reboots. a) nothing: it already went back b) fix the file and test
   it with `try` c) `sudo netplan apply`
3. You already tested the change with `try` and accepted it. a) `sudo netplan apply` over SSH, to confirm b) read the
   network with `ip -br a`, `ip route` and `resolvectl dns` c) reboot to see if it holds
4. You made a mistake, the change was applied and you can no longer get in over SSH. a) wait 120 seconds b) get in by
   the console or restore the photo c) try SSH again every minute
5. You are going to change only the DNS and you are getting in over SSH. a) `sudo netplan try` b) `sudo netplan apply`,
   because the DNS does not cut SSH c) edit the file and apply nothing

---

## To wrap up

Sofía did well to use `try`: it saved her Tuesday night. What she lacked was a single question after the *Reverting.*:
«and the file?». You already asked it on your machine, and you saw the answer.

What you take away from here:

- The network is read with four questions: **`ip -br a`** (interfaces and addresses), **`ip route`** (which way I go
  out), **`resolvectl dns`** (who translates names) and **`ping`** or **`curl`** (whether I really get through).
- An interface is brought down and up **from the console**. Over SSH you cut yourself off.
- The network is changed **with `try` from SSH**: if you are left without a connection, it normally goes back by
  itself. The console and the snapshot are still your way out if it does not.
- `apply` neither asks nor puts anything back: **from the console**.
- **`try` puts back the network, not the file.** After a *Reverting.*, fix the file before anything else.
- Whether it worked or not, you ask **the machine** (`ip -br a`, `ip route`, `resolvectl dns`), not the command's exit
  code.

In lesson 02 you give your server its right name and time, and you see why a wrong clock breaks things that seem to
have nothing to do with time.

---

## Compare your answers

**Step 3, predictions.** When you bring the interface down, the SSH clock stops, because SSH travels over that
interface. When you bring it up, the address comes back in a few seconds (in the test, 6) and the session recovers,
because the cut was short and the address did not change.

**Step 4, prediction.** If you press nothing, after 120 seconds the network goes back to how it was. If you press
Enter, the new configuration stays.

**Step 5, predictions.** The session freezes, because the address your SSH reaches stopped existing. After 30 seconds
the network goes back to `10.0.2.15` and the session wakes up. The file **still says `10.0.2.99`**.

**Exercise 1.** Interface `ens18`, address `10.20.30.40/24`, gateway `10.20.30.1`, fixed (`proto static`).

**Exercise 2.** In the test, `resolvectl dns` **kept showing `1.1.1.1` and `9.9.9.9`**: they are written in your
configuration and were not erased because the interface was down. If yours comes out different, write it down and
explain it with what `ip -br a` says at that moment. But you cannot reach them: without an interface there is no
route. Knowing who your DNS is is not the same as being able to talk to it.

**Exercise 3.** This is how it came out in the test (it may vary on another machine; what counts is that you wrote
your prediction beforehand). The session does **not** freeze: your SSH arrives from VirtualBox, which is inside the
same `10.0.2.0/24` network, and for that the gateway is not needed. `ping -c 1 10.0.2.2` answers, for the same
reason. `ping -c 1 1.1.1.1` does not answer (`100% packet loss`): it is outside your network and the gateway does not
exist. And `ping -c 1 ubuntu.com` fails before sending anything (`Temporary failure in name resolution`): your DNS
servers are outside too. **That SSH works does not prove the server has a way out.**

**Review.** 1, b: you are on SSH and the change can cut you off; `try` goes back if you do not confirm. 2, b:
*Reverting.* put back the network but not the file, and the reboot will read the file. 3, b: `try` already left the
configuration applied; what is left is to ask the machine, not to bring the network up again over SSH. 4, b: you no
longer have a network, so you get in by the door that does not depend on it; `try` is not running, so waiting puts
nothing back. 5, a: even if it is only the DNS, you are on SSH, and a network change is tested with the safety net on.

---

## Lesson sources

1. Netplan, «netplan-try»: applies the configuration and puts it back by itself if you do not confirm it; 120-second
   deadline. Under «Known issues» it asks you to check that the network really came back and to review the file
   before rebooting.
   https://netplan.readthedocs.io/en/stable/netplan-try/
2. Netplan, «netplan-apply»: applies the current configuration to the running system.
   https://netplan.readthedocs.io/en/stable/netplan-apply/
3. Netplan, «netplan-generate»: converts the YAML into the system's configuration, is run «at boot» and reads
   `/lib/netplan`, `/etc/netplan` and `/run/netplan`.
   https://netplan.readthedocs.io/en/stable/netplan-generate/
4. Netplan, «YAML configuration» (`addresses`, `routes`, `nameservers`, `dhcp4`, `match`, `set-name`).
   https://netplan.readthedocs.io/en/stable/netplan-yaml/
5. Netplan, usage guides: static address and DNS. https://netplan.readthedocs.io/en/stable/examples/
6. Ubuntu Server, «Configuring networks»: identifying interfaces with `ip`, addresses, gateway and DNS.
   https://documentation.ubuntu.com/server/explanation/networking/configuring-networks/
7. Ubuntu, manual page for `ip(8)` in 26.04 (the `-br` option, «Print only basic information in a tabular format»).
   https://manpages.ubuntu.com/manpages/resolute/en/man8/ip.8.html
8. Ubuntu, manual page for `ip-link(8)` in 26.04 (`ip link set DEVICE up|down`).
   https://manpages.ubuntu.com/manpages/resolute/en/man8/ip-link.8.html
9. Ubuntu, manual page for `resolvectl(1)` in 26.04 («Shows the global and per-link DNS settings currently in
   effect»). https://manpages.ubuntu.com/manpages/resolute/en/man1/resolvectl.1.html
10. Oracle, *VirtualBox User Manual*, «Networking details»: with NAT and a single adapter, the machine receives
    `10.0.2.15`, the gateway `10.0.2.2` and the DNS `10.0.2.3`; with a fixed address, the forwarding rule must carry
    the machine's address. https://www.virtualbox.org/manual/topics/networkingdetails.html

Our own measurement: every output quoted was measured on December 2, 2026 on the lesson 00 virtual machine (Mac with
Apple silicon, VirtualBox 7.2.22, Ubuntu 26.04.1 arm64, netplan.io 1.2, systemd 259). Among what was measured: the
interface down with no address and the session frozen for 15 seconds that recovered; the interface back after 6
seconds; `netplan try` with a wrong address that went back after 28 seconds and left the file with the wrong address;
the exit code `0` of `try` both when accepting and when going back; and the test Mac's DNS (the one of the network the
Mac was on) different from the one the manual says.

Course rules, with no external source:

- «An interface is brought down from the console»: it exists because over SSH you cut the connection you were going to
  bring it back up through.
- «After a *Reverting.*, fix the file before anything else»: it comes from the step 5 measurement; the documentation
  for `try` says it puts the configuration back, and what we measured is that the file you had already written does not
  change.

---

## What Hábil does

At Hábil we operate and modernize the infrastructure where systems that cannot fail run: servers, networks, backups and
deployments. Every network change in production we do as in this lesson: read beforehand, tested with a safety net and
checked on the machine, not in the command's message. If your team has servers that nobody dares to touch, let's talk:
the first conversation is at no cost. https://www.habil.mx/en/
