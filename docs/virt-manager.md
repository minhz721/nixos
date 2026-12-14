# 1. NixOS Host Configuration

This is what the repo already has (`modules/virtualization.nix` + `modules/core.nix`):

```nix
# modules/virtualization.nix
{ pkgs, ... }:

{
  # Virt-Manager (QEMU/KVM + SPICE)
  programs.virt-manager.enable = true;
  virtualisation.spiceUSBRedirection.enable = true;

  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      vhostUserPackages = with pkgs; [ virtiofsd ];
    };
  };
}
```

```nix
# modules/core.nix
users.users.${user}.extraGroups = [ "libvirtd" ];
```

### Notes

- Log out and back in (or reboot) after the user is added to `libvirtd`.
- `virtiofsd` **must** be in `virtualisation.libvirtd.qemu.vhostUserPackages`, not in
  `environment.systemPackages`. libvirt finds it through that option, so `which virtiofsd`
  returning nothing is normal.
- `services.qemuGuest` and `services.spice-vdagentd` are **guest-side** services (only for a
  NixOS guest). Do not enable them on the host.
- `dnsmasq` does not need to be installed by hand, the libvirtd module already provides it.
- Shared folders do not work when the source folder is a symlink.

Check libvirt status:

```bash
systemctl status libvirtd
```

Make sure the default NAT network is running and starts on boot:

```bash
virsh -c qemu:///system net-list --all
virsh -c qemu:///system net-start default       # only if it is inactive
virsh -c qemu:///system net-autostart default
```

---

# 2. Create the Shared Folder

Example shared folder path:

```text
/home/leomin/Share
```

Create the directory:

```bash
mkdir -p ~/Share
```

Test file creation:

```bash
echo "Hello from NixOS" > ~/Share/test.txt
```

---

# 3. Configure VirtioFS in virt-manager

Launch `virt-manager`:

```bash
virt-manager
```

## 3.1. Enable shared memory (required)

VirtioFS needs the guest RAM to be shared with `virtiofsd`. Without this the VM fails to start
with a memory backing / vhost-user error.

```text
Arch VM
→ Open
→ Show virtual hardware details
→ Memory
→ Enable shared memory   (tick it)
→ Apply
```

## 3.2. Add the Filesystem

```text
Add Hardware
→ Filesystem
```

Configuration:

```text
Driver:       virtiofs
Source path:  /home/leomin/Share
Target path:  hostshare
```

### Note

The `Target path` is the **VirtioFS mount tag**, not a directory path like `/mnt/...` inside Arch.

After adding the Filesystem hardware, shut down the VM and boot it back up.

---

### Mount VirtioFS in Arch Linux

Inside the Arch guest:

```bash
sudo mkdir -p /mnt/hostshare
```

Test mounting:

```bash
sudo mount -t virtiofs hostshare /mnt/hostshare
```

Verify the share:

```bash
ls -la /mnt/hostshare
```

If you see `test.txt`, VirtioFS is working properly.

Test writing from Arch:

```bash
echo "Hello from Arch" | sudo tee /mnt/hostshare/arch.txt
```

Check on the NixOS host:

```bash
ls ~/Share
```

You should see both files:

```text
arch.txt
test.txt
```

### Mount automatically at boot (optional)

Add this line to `/etc/fstab` inside Arch:

```text
hostshare  /mnt/hostshare  virtiofs  defaults,nofail  0  0
```

Then test it without rebooting:

```bash
sudo umount /mnt/hostshare
sudo mount -a
```

---

# 4. Bidirectional Clipboard with SPICE

VirtioFS is only used for sharing files and folders.

To copy and paste text between:

```text
NixOS Host ↔ Arch Guest
```

you must use **SPICE + spice-vdagent**.

> `spice-vdagent` mainly targets X11 sessions. If the Arch guest runs a pure Wayland compositor
> (Sway, Hyprland...), clipboard sync may not work. Use an X11 session, or a desktop that
> supports it, if you need the clipboard.

## 4.1. Check Display

In `virt-manager`:

```text
Arch VM
→ Show virtual hardware
→ Display
```

The Display type should be set to:

```text
Type: SPICE
```

---

# 5. Add SPICE Channel

In `virt-manager`:

```text
Add Hardware
→ Channel
```

Configuration:

```text
Type: spicevmc
Name: com.redhat.spice.0
```

The result should look like:

```text
Channel
    Type: spicevmc
    Name: com.redhat.spice.0
```

This channel allows the SPICE agent inside Arch to communicate with the host. virt-manager
usually adds it by itself when the display is SPICE, so only add it if it is missing.

---

# 6. Install spice-vdagent in Arch

Inside Arch Linux:

```bash
sudo pacman -S spice-vdagent
```

Enable and start the service:

```bash
sudo systemctl enable --now spice-vdagentd
```

Check status:

```bash
systemctl status spice-vdagentd
```

If the service state is:

```text
Active: active (running)
```

then the agent is active and running.
