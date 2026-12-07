# NovaDesk on NixOS & Nix

NovaDesk provides first-class support for NixOS and Nix via `flake.nix`.

---

## 🚀 Quick Run with Nix Flakes

You can run NovaDesk directly without installing it system-wide:

```sh
nix run github:hassan5542/NovaDesk
# Or from a local clone:
nix run .
```

To enter a development environment with all required C libraries, Node.js, Electron, and Python GStreamer typelibs:

```sh
nix develop
```

---

## ❄️ NixOS System Configuration

Add NovaDesk to your system flake inputs and enable the NixOS module:

### `flake.nix`
```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    novadesk.url = "github:hassan5542/NovaDesk"; # or local checkout
  };

  outputs = { self, nixpkgs, novadesk, ... }: {
    nixosConfigurations.myhostname = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        novadesk.nixosModules.default
        {
          # Enable NovaDesk
          programs.novadesk = {
            enable = true; # the helper alone gets input access (a setgid wrapper); no user joins a group
          };
        }
      ];
    };
  };
}
```

> **Note:** Both `programs.novadesk` and `services.novadesk` are accepted by the module (every option above exists under both).
>
> The flake also has `packages.<system>.novadesk-fullkvm`, the Full KVM variant of the package (`nix run .#novadesk-fullkvm`).

---

## ⚙️ Module Options

| Option | Type | Default | Description |
|---|---|---|---|
| `programs.novadesk.enable` | `bool` | `false` | Enable NovaDesk application and system integration. |
| `programs.novadesk.package` | `package` | `novadesk` | The NovaDesk package derivation to use. |
| `programs.novadesk.user` | `nullOr str` | `null` | Your username. Only used with `inputGroups`. |
| `programs.novadesk.inputGroups` | `bool` | `false` | Also add `user` to the `input` and `uinput` groups. **Not needed**, and it lets every program that user runs read the keyboard and inject input (see below). |
| `programs.novadesk.openFirewall` | `bool` | `true` | Automatically opens TCP port `47800` (peer traffic) and UDP ports `47801` (discovery) & `5353` (mDNS). |
| `programs.novadesk.uinput` | `bool` | `true` | Wayland mouse and keyboard sharing: loads uinput, gives `/dev/uinput` to the `input` group, and installs the helper as `/run/wrappers/bin/novadesk-linuxhelper` (setgid `input`). |
| `programs.novadesk.enableWifiDirect` | `bool` | `true` | Creates `/run/wrappers/bin/novadesk-wifiap` with `CAP_NET_ADMIN` so Wi-Fi Direct interface management works seamlessly without root password prompts. |
| `programs.novadesk.virtualCamera` | `bool` | `true` | Loads the `v4l2loopback` kernel module and adds a `NovaDesk Camera` device at boot, for Camera › Virtual camera. |
| `programs.novadesk.fullKvm` | `bool` | `false` | The Full KVM build (see below): uses the `novadesk-fullkvm` package (unless `package` is set) and declares the `novadesk-fullkvm` system service, which the Full KVM tab would otherwise install with `pkexec`. |
| `programs.novadesk.fullKvmMode` | `enum` `"simple"` `"system"` | `"simple"` | `"simple"`: the lock screen, polkit dialogs and windows run as administrator. `"system"`: also the login screen (adds the `novadesk` user and `/var/lib/novadesk`). Only with `fullKvm`. |

---

## 🛠️ Features & How They Work on NixOS

### 1. Wayland Mouse & Keyboard (KVM)
On Wayland no app may read or inject global input, so NovaDesk's helper works under the compositor: it
reads `/dev/input/event*` (to see the mouse cross to the other computer, and the switch hotkey; it grabs
the devices only while this computer drives the other one) and injects through `/dev/uinput`.

**What that access means.** Whoever can read `/dev/input` can read every key typed, and whoever can
write `/dev/uinput` can type and click as you. Membership of the `input` (or `uinput`) group grants
exactly that to *every* program the user runs, and it stays after NovaDesk is gone. So NovaDesk never
puts you in those groups:

- The module installs the helper as a setgid wrapper, `/run/wrappers/bin/novadesk-linuxhelper` (and
  `-multi`), owner `root`, group `input`. Only that helper gets the `input` group. NovaDesk runs it when
  it's there.
- `/dev/uinput` is given to the `input` group (mode `0660`), and `hardware.uinput.enable` loads the module.
- `programs.novadesk.user` no longer adds anyone to a group. Set `programs.novadesk.inputGroups = true;`
  only if you want the old behaviour.

**Undo it.** Set `programs.novadesk.uinput = false;` (or remove `programs.novadesk`) and rebuild. If an
older version of the module added you to `input`/`uinput`, rebuilding with this one takes you out (the
groups are declarative); log out and back in. Check with `id`.

**Other distributions.** Setup › Input access › Fix does the same through one password prompt: a
root-owned, setgid-`input` copy of the helper in `/usr/local/libexec/novadesk/`, a udev rule giving
`/dev/uinput` to `input` (`/etc/udev/rules.d/70-novadesk-uinput.rules`), and `uinput` loaded at boot
(`/etc/modules-load.d/novadesk-uinput.conf`). After an update NovaDesk asks once more, for the new helper.
General › Input access › **Remove** undoes all of it, and takes your account out of `input` if an older
NovaDesk (2.5.1 and earlier) put it there; **Leave the group** does only that. By hand:

```sh
sudo rm -rf /usr/local/libexec/novadesk
sudo rm -f /etc/udev/rules.d/70-novadesk-uinput.rules /etc/udev/rules.d/60-novadesk-uinput.rules /etc/modules-load.d/novadesk-uinput.conf
sudo udevadm control --reload-rules && sudo udevadm trigger --sysname-match=uinput
sudo gpasswd -d "$USER" input   # then log out and back in
```

(`60-novadesk-uinput.rules` is Remote › Real gamepad's: it lets the person at the computer write
`/dev/uinput`, so a game sees the phone as a gamepad. It's set up only when that's turned on.)

### 2. Wi-Fi Direct & Hotspot Links
Creating a secondary access point interface on supported Wi-Fi adapters requires `CAP_NET_ADMIN`.
- The NixOS module automatically configures a security capability wrapper:
  ```nix
  security.wrappers.novadesk-wifiap = {
    source = "${pkg}/libexec/novadesk-wifiap";
    capabilities = "cap_net_admin+ep";
    owner = "root";
    group = "root";
  };
  ```
- NovaDesk automatically detects `/run/wrappers/bin/novadesk-wifiap` and connects without needing `pkexec` prompts.

### 3. Extend (Virtual Displays)
- **GNOME on Wayland**: Uses Mutter's virtual monitor portal. The package wrapper automatically bundles and sets up Python 3 with `pygobject` and `gst-python` with all GStreamer PipeWire plugins and GI typelibs.
- **X11**: The module automatically installs the Polkit policy (`org.novadesk.linux.connector.policy`) and connector script (`novadesk-connector`) into `/run/current-system/sw` so output switching works out of the box.

### 4. Virtual Camera
- The package builds and ships `novadesk-vcam`, the writer behind Camera › Virtual camera.
- NovaDesk's own installer for the `v4l2loopback` module uses `apt`, `dnf` or `pacman`, so on NixOS the module sets it up instead (`virtualCamera`, on by default): it adds `v4l2loopback` to `boot.extraModulePackages` and `boot.kernelModules`, and a `novadesk-vcam` systemd service adds a `NovaDesk Camera` device with `v4l2loopback-ctl`. Reboot (or load the module and `sudo systemctl start novadesk-vcam`) after the first rebuild.
- It sets no `options v4l2loopback` line, so it works beside other users of the module (OBS's virtual camera, say), whose own options stay as they are.
- `v4l2loopback` in `boot.kernelModules` is incompatible with `services.howdy`; if you use Howdy, set `programs.novadesk.virtualCamera = false;`.
- The Camera tab is in the normal window; Multi-device mode has no Camera tab in NovaDesk.
- Virtual Camera currently only works when installed using `programs.twindes`, `nix run` doesn't work because it doesn't create and run the `systemd service`.

### 5. File Sharing & Remote Terminal
- **OpenSSH (Terminal)**: Enable `services.openssh.enable = true;` in your NixOS configuration.
- **Samba (Folder Sharing)**: Enable `services.samba.enable = true;` in your NixOS configuration.

### 6. Full KVM (lock screen, polkit dialogs, login screen)

Full KVM ([docs/full-kvm.md](full-kvm.md)) carries the mesh's mouse and keyboard to everything on the
computer, not only the signed-in desktop: the lock screen, polkit dialogs, windows run as administrator
and, System-wide, the login screen. It needs a system service, and a build of NovaDesk that has the
service's files. The normal Nix package leaves them out (as the normal `.deb` does), so with it the Full
KVM tab is shown but unusable.

```nix
programs.novadesk = {
  enable = true;
  fullKvm = true;
  fullKvmMode = "simple"; # or "system": the login screen too
};
```

`fullKvm = true` does what `linux/fullkvm/install.sh` does on other distributions, declared:

- **Package**: `programs.novadesk.package` becomes `packages.<system>.novadesk-fullkvm`: the normal
  package plus `linux/fullkvm` and `shared/fullkvm`. (For your own package, make it with
  `nix/fullkvm.nix`'s `package pkgs yourPackage`; the module checks its `passthru.fullKvm`.)
- **Service**: `systemd.services.novadesk-fullkvm`, wanted by `graphical.target`, `Restart=always`. It
  runs `linux/fullkvm/service.js` as root with Electron as Node (`ELECTRON_RUN_AS_NODE=1`), through a boot
  file in the store like the one `install.sh` writes to `/usr/local/lib/novadesk`. Its helper is the
  `uinput` backend (`MACSHARE_HELPER_BACKEND=uinput`: evdev capture and uinput injection, below every
  display server), which is why a root service is the one that reads `/dev/input` and writes `/dev/uinput`
  here: no group and no setgid wrapper. It hands them to the person signed in on seat0 over
  `/run/novadesk/kvm.sock` (mode `0600`, theirs). `hardware.uinput.enable` is turned on for it.
- **Config**: `/etc/novadesk/fullkvm.json` is `{"mode": "<fullKvmMode>", "declarative": true}`. Changing
  `fullKvmMode` and rebuilding restarts the service.
- **System-wide** (`fullKvmMode = "system"`): the `novadesk` system user and group (the login screen's
  machine node runs as it, never as root) and `/var/lib/novadesk` (`0700`).

**The Full KVM tab** shows what the configuration says (choosing another mode there only says so: change
`fullKvmMode`, or remove `fullKvm`, and rebuild) and changes nothing: the usual `pkexec` install can't work on NixOS (`/etc/systemd` and `/usr/local` are
read-only), so `install.sh` refuses `install`, `mode` and `remove` there, and the tab says to use the
configuration.

**System-wide's pairings.** The machine node is the same device as your NovaDesk to the others, so it needs
a copy of your identity and pairings (`~/.config/MacShare`) in `/var/lib/novadesk`. That is yours to give,
not the configuration's: run

```sh
novadesk-fullkvm-sync          # asks for your password once (pkexec); then the service reloads
```

once after turning System-wide on, and again after you pair or forget a device. (`novadesk-fullkvm-sync
<folder>` for a settings folder elsewhere.) Until then the log (`journalctl -u novadesk-fullkvm`) says
`System-wide: no machine node (nothing copied to /var/lib/novadesk)`.

**Undo it.** Set `fullKvm = false;` and rebuild: the service, `/etc/novadesk`, the account and
`hardware.uinput` (if nothing else wants it) go. `/var/lib/novadesk` stays (it holds a copy of your pairings):
`sudo rm -rf /var/lib/novadesk`.

**Wiring from another flake**: `nix/fullkvm.nix` is `{ self, lib }: { package, module, … }`; the
flake's `nixosModules.novadesk` imports `module`, so nothing else is needed.
