# ❄️ My NixOS Configuration

Personal NixOS configuration managing the system, desktop, and user dotfiles declaratively with **Nix Flakes**, **Home Manager**, and **SwayFX**.

## ✨ Features

- **Nix Flakes (NixOS 26.11)**: locked dependencies in `flake.lock`. Inputs: `nixpkgs`, `nixpkgs-unstable` (only for Neovim 0.13 and its plugins), `home-manager`, `nix-wrapper-modules`, plus the Sublime Text plugin sources (`sublime-fmt`, `sublime-nix`, `sublime-dracula`).
- **Single-variable user**: `user` in `flake.nix` sets the system user, hostname, greeter default user, and Home Manager paths.
- **Shared theme**: `theme.nix` defines the Catppuccin Mocha palette. Sway, Fnott, Hyprlock, Waybar, Tmux, and Fuzzel read their colors from it.
- **Home Manager**: `foot` (server + `footclient`) with `tmux`, Neovim (wrapped with `nix-wrapper-modules`, default `$EDITOR`), `sublime-text`, `fish` with `starship`, `eza`, `zoxide`, `fzf`, `fd`, `lazygit`, and `lazydocker`, and `thunar` with archive extraction, List view, and hidden files shown by default.
- **SwayFX**: Wayland tiling with rounded corners and `autotiling-rs`, plus `waybar`, `fuzzel` scripts (control center, wallpaper picker), `fnott` notifications, `hyprlock`, and `wbg`. Workspace 1 is assigned to `DP-1` and workspace 2 to `HDMI-A-1`.
- **Login**: Noctalia Greeter from nixpkgs (`services.displayManager.noctalia-greeter`).
- **NH (Nix Helper)**: rebuilds, plus automatic garbage collection that keeps at least the last 3 generations plus everything from the last 4 days.
- **Vietnamese input**: `fcitx5` with `fcitx5-bamboo` on Wayland.
- **Thorium Browser**: AVX2 AppImage packaged with Wayland and IME flags.
- **Development**: Rust toolchain, `Bun`, `Node.js`, `Python (uv/ruff/ty)`, language servers and formatters (`vtsls`, `biome`, `taplo`, `shfmt`, `nixfmt`), `direnv`, `Docker` (socket-activated), and `Virt-Manager` (QEMU/KVM + SPICE + VirtioFS).
- **Performance tuning**: zram swap with tuned sysctl values, ModemManager disabled, slim `gvfs`, `mpv` with VA-API hardware decoding, `mold` as the Rust linker, and a 1-second boot menu timeout.

## 📂 Repository Layout

```text
.
├── configuration.nix           # System entry point
├── docker-compose.yml          # Video Duplicate Finder web UI (for testing)
├── docs/
│   └── virt-manager.md         # Virtualization setup notes (VirtioFS, SPICE)
├── flake.nix                   # Inputs, user variable, and outputs
├── flake.lock                  # Locked input versions
├── hardware-configuration.nix  # Machine-specific hardware (replace with your own)
├── theme.nix                   # Shared Catppuccin Mocha palette
├── modules/                    # System-level configuration
│   ├── default.nix             # Module aggregator
│   ├── core.nix                # Bootloader, timezone, locales, user, NH
│   ├── desktop.nix             # SwayFX, greeter, fonts, fcitx5, Thunar
│   ├── hardware.nix            # AMD GPU, zram, PipeWire, Bluetooth, network, udisks
│   ├── packages.nix            # Nix settings, nix-ld, system packages
│   └── virtualization.nix      # Docker and libvirtd (QEMU/KVM)
├── home-manager/               # User-level configuration
│   ├── default.nix             # Home Manager aggregator
│   ├── apps.nix                # GUI and media apps, XDG dirs, MIME defaults, mpv
│   ├── dev.nix                 # Rust, runtimes, LSPs, formatters, direnv, cargo and biome config
│   ├── foot.nix                # Foot terminal (server mode)
│   ├── fuzzel/                 # Launcher config and scripts
│   │   ├── default.nix
│   │   └── scripts/
│   │       ├── control-center.sh
│   │       └── wallpaper.sh
│   ├── gtk.nix                 # GTK, Qt, cursor, and font theming
│   ├── misterdownloadmanager.nix  # Mister Download Manager package and browser host
│   ├── nvim/                   # Neovim wrapper (default.nix) and Lua config
│   │   ├── default.nix
│   │   ├── init.lua
│   │   └── lua/                # options, keymaps, autocmds, lsp, plugins/
│   ├── shell.nix               # Fish, Starship, Eza, fzf, fd, Git
│   ├── sublime-text.nix        # Sublime Text settings and formatters
│   ├── sway.nix                # Keybindings, outputs, workspaces, fnott, hyprlock
│   ├── thorium.nix             # Thorium browser package
│   ├── thunar.nix              # Thunar settings, "Extract here" action, archive extraction
│   ├── tmux.nix                # Tmux (Alt+Space prefix, menu, resurrect, continuum)
│   └── waybar.nix              # Status bar
├── scripts/
│   ├── update-misterdownloadmanager.sh  # Updates Mister Download Manager version and hash
│   └── update-thorium.sh       # Updates Thorium version and hashes
├── misterdownload/
│   └── mdm-settings.json       # Mister Download Manager settings (import in the app)
├── unused/                     # Kept for reference, not imported
│   ├── alacritty.nix           # Alacritty terminal
│   └── mitos.nix               # Mitos editor
└── README.md
```

Files in `unused/` are kept for reference. To enable one, move it to `home-manager/` and add it to `home-manager/default.nix`. `mitos.nix` also needs a `mitos` input in `flake.nix`.

## ✍️ Editor: Neovim

Neovim is wrapped with `nix-wrapper-modules` and set as `$EDITOR` and `$VISUAL`. It is also available as `vi` and `vim`. Plugins are lazy-loaded with `:packadd`. Language servers and formatters come from `home-manager/dev.nix`, and `stylua` is bundled in the wrapper. The leader key is `,`.

- The config is copied into the Nix store, so changes under `home-manager/nvim/` need a rebuild (`nh os switch`). To iterate faster, point `settings.config_directory` at the checked-out directory temporarily.
- Search (`fff.nvim`): `,ff` finds files, `,fg` greps the project, `,fw` searches the word under the cursor or selection, `,ft` lists `TODO`/`FIXME`/`HACK`/`NOTE`.
- File manager (`yazi.nvim`): `,e` opens Yazi in the working directory, `,E` opens it at the current file.
- Neovim 0.13 and its plugins come from `nixpkgs-unstable`.

## 🎨 Theme

Colors live in `theme.nix`. A module reads them by taking `theme` as an argument:

```nix
{ theme, ... }:
let
  c = theme.colors;
in
{
  # c.base = "#1e1e2e"; "${c.base}ff" adds alpha; "${theme.bare c.base}dd" drops the "#"
}
```

To change the palette, edit `theme.nix`. Foot, GTK, Neovim, and Sublime Text use their own colors.

Because this is a flake, a **new file must be `git add`ed** before rebuilding, or Nix will not see it.

## 🚀 Installation & Deployment

> ⚠️ **Warning:** Replace `hardware-configuration.nix` with your own hardware configuration before applying, or the system may fail to boot.

### 1. Clone the repository

```bash
git clone https://github.com/minhz721/nixos ~/nixos
cd ~/nixos
```

### 2. Generate your hardware configuration

```bash
sudo cp /etc/nixos/hardware-configuration.nix .
```

*(Optional)* Change `user = "leomin";` in `flake.nix` for a different user.

### 3. Apply the configuration

```bash
# Recommended: test first, then switch
nh os test
nh os switch

# Or with nixos-rebuild (replace leomin with the user in flake.nix)
sudo nixos-rebuild switch --flake .#leomin
```

## 🛠️ Useful Commands

- **Update inputs and rebuild:** `nh os switch --update` (alias `nhup`)
- **Update inputs only:** `nix flake update`
- **Rebuild and switch:** `nh os switch` (alias `nhos`)
- **Clean old generations:** `nh clean all --keep 3` (the `nhca` alias runs `nh clean all`)
- **Optimize the Nix store:** `nix-store --optimise`
- **Update Thorium:** `./scripts/update-thorium.sh`
- **Update Mister Download Manager:** `./scripts/update-misterdownloadmanager.sh`, then `nh os switch`

## 🔍 Troubleshooting & Utilities

### SwayFX window inspection

```bash
swaymsg -t get_tree | grep -E '"app_id"|"name"'
```

For XWayland applications: `xprop WM_CLASS`

### Checking VA-API hardware decoding

```bash
nix shell nixpkgs#libva-utils -c vainfo
```

### Checking Thunar settings

```bash
xfconf-query -c thunar -l -v
```

### Bootable USB with Ventoy

```bash
NIXPKGS_ALLOW_UNFREE=1 nix shell nixpkgs#ventoy --impure
lsblk
sudo ventoy -i /dev/sdX
```

## 👤 Author

- **GitHub:** [@minhz721](https://github.com/minhz721)

Feel free to fork this repository or borrow snippets for your own NixOS journey!
