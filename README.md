# ❄️ My NixOS Configuration

Welcome to my personal **NixOS** configuration repository. This setup manages my entire operating system, desktop environment, and user dotfiles in a fully declarative and reproducible way using **Nix Flakes**, **Home Manager**, and **SwayFX**.

## ✨ Features

- **Nix Flakes (NixOS 26.11)**: Reproducible dependency management with locked package versions (`flake.lock`). Inputs: `nixpkgs`, `home-manager`, `nix-wrapper-modules`, `nixpkgs-unstable` (only for Neovim 0.13 and its plugins), `noctalia-greeter`, plus the Sublime Text plugin sources (`sublime-fmt`, `sublime-nix`, `sublime-dracula`).
- **Single-Variable User & Host**: Parameterized `user` variable in `flake.nix` controlling system user, `hostname`, greeter defaults, and Home Manager paths from one place.
- **Shared Theme**: `theme.nix` defines the Catppuccin Mocha palette once. `flake.nix` passes it to every module as `theme`, and Sway, Fnott, Hyprlock, Waybar, Tmux and Fuzzel all read their colors from it.
- **Home Manager**: Declarative user environments including terminal (`foot` server + `footclient`, with `tmux`), editors (`neovim` wrapped with `nix-wrapper-modules`, the default `$EDITOR`, and `sublime-text`), shell (`fish` + `starship` + `eza`/`zoxide`/`fzf`/`fd`), and file manager (`pcmanfm` with custom archive extraction and an "Open in Foot" action).
- **SwayFX Window Manager**: Wayland tiling window management with rounded corners and `autotiling-rs`, paired with **Noctalia Greeter**, `waybar`, custom `fuzzel` scripts (`control-center.sh`, `wallpaper.sh`), `fnott` notifications, `hyprlock` and `wbg` wallpapers.
- **NH (Nix Helper)**: Streamlined system rebuilds and automated garbage collection (`--keep-since 4d --keep 3`).
- **Vietnamese Input**: Pre-configured `fcitx5` with `fcitx5-bamboo` for seamless Vietnamese typing on Wayland.
- **Thorium Browser**: Packaged from the AVX2 AppImage with Wayland + IME flags, updated by `scripts/update-thorium.sh`.
- **Development & Virtualization**: Ready-to-use `Rust` toolchain (`symlinkJoin` of the nixpkgs packages), `Bun`, `Node.js`, `Python (uv/ruff/ty)`, language servers and formatters (`vtsls`, `biome`, `taplo`, `shfmt`, `nixfmt`), `direnv`, `Docker` (on-demand socket activation), and `Virt-Manager` (QEMU/KVM + SPICE + VirtioFS) setups.

## 📂 Repository Layout

```text
.
├── configuration.nix          # Core system-level entry point
├── docs/
│   └── virt-manager.md        # Virtualization setup notes & guide
├── flake.nix                  # Main entry point defining inputs, user & outputs
├── flake.lock                 # Strict version lockfile for reproducible builds
├── hardware-configuration.nix # Machine-specific hardware configuration
├── theme.nix                  # Shared Catppuccin Mocha palette (passed to modules as `theme`)
├── home-manager/              # User-level configurations and dotfiles
│   ├── default.nix            # Home Manager module aggregator
│   ├── apps.nix               # GUI/multimedia applications, XDG userDirs & MIME defaults
│   ├── dev.nix                # Rust toolchain, runtimes, LSPs/formatters, direnv, global cargo & biome config
│   ├── foot.nix               # Foot terminal (default terminal, runs as a server)
│   ├── gtk.nix                # GTK, Qt, cursor & font theming (adw-gtk3-dark + Maple Mono NF)
│   ├── nvim/                  # Neovim (`nvim`) wrapped via nix-wrapper-modules (init.lua + lua/)
│   ├── pcmanfm.nix            # PCManFM settings, "Open in Foot" action & archive extract script
│   ├── shell.nix              # Fish shell, Starship prompt, Eza, fzf, fd & Git configuration
│   ├── sublime-text.nix       # Sublime Text configuration
│   ├── sway.nix               # SwayFX keybindings, outputs, Fnott & Hyprlock
│   ├── thorium.nix            # Thorium (AVX2 AppImage package + Wayland & IME flags)
│   ├── tmux.nix               # Tmux (Alt+Space prefix, menu, resurrect/continuum/yank)
│   ├── waybar.nix             # Status bar configuration
│   ├── fuzzel/                # Application launcher config & custom Wayland scripts
│   │   ├── default.nix
│   │   └── scripts/
│   │       ├── control-center.sh
│   │       └── wallpaper.sh
│   ├── alacritty.nix          # Alacritty terminal (not imported, optional)
│   ├── ghostty.nix            # Ghostty terminal (not imported, optional)
│   └── swaybar.nix            # Alternative Swaybar + i3status-rust (not imported)
├── modules/                   # Modular system-level configurations
│   ├── default.nix            # System module aggregator
│   ├── core.nix               # Bootloader, timezone, locales, user & NH setup
│   ├── hardware.nix           # AMD GPU, PipeWire audio, Bluetooth, network & Udisks2
│   ├── desktop.nix            # SwayFX, Noctalia Greeter, Fcitx5-Bamboo & system fonts
│   ├── packages.nix           # Nix Flakes settings, nix-ld & system packages
│   └── virtualization.nix     # Docker (socket-activated) & Virt-Manager (QEMU/KVM)
├── scripts/
│   └── update-thorium.sh      # Helper script to update Thorium version & hashes
└── README.md                  # Repository documentation
```

Files marked "not imported" are kept for reference. To enable one, add it to `home-manager/default.nix`.
Switching terminal also means changing `terminal` in `home-manager/fuzzel/default.nix` and `home-manager/sway.nix`
(and the `terminalHere` script plus the "Open in ..." action in `home-manager/pcmanfm.nix`).

## ✍️ Editor: Neovim

Neovim is wrapped with `nix-wrapper-modules` (`home-manager/nvim/`), set as `$EDITOR` / `$VISUAL`, and also available as `vi` and `vim`. Plugins come from nixpkgs and are lazy-loaded with `:packadd`; language servers and formatters come from `home-manager/dev.nix` (plus `stylua`, bundled in the wrapper). The leader key is `,`.

- The config directory is copied into the Nix store, so changes under `home-manager/nvim/` need a rebuild (`nh os switch`). To iterate quickly, temporarily point `settings.config_directory` at the checked-out directory.
- Search (`fff.nvim`): `,ff` finds files, `,fg` greps the project (`Shift+Tab` cycles plain / regex / fuzzy), `,fw` searches the word under the cursor or the selection, `,ft` lists `TODO` / `FIXME` / `HACK` / `NOTE` comments.
- Neovim 0.13 and its plugins come from `nixpkgs-unstable`. Built-in multiple cursors: `Q` adds a cursor, `zq` adds many, `]C` jumps between them, `Ctrl+L` clears, `gQ` restores. `al` / `il` select the whole buffer / current line.

## 🎨 Theme

Colors live in `theme.nix`. A module reads them by taking `theme` as an argument:

```nix
{ theme, ... }:
let
  c = theme.colors;
in
{
  # c.base = "#1e1e2e", "${c.base}ff" adds alpha, "${theme.bare c.base}dd" drops the "#"
}
```

To change the palette, edit `theme.nix` only. Foot, GTK, Neovim and Sublime Text use their own Dark+ / Dracula colors and are not driven by `theme.nix`.
Because this is a flake, a **new file must be `git add`ed** before rebuilding, otherwise Nix does not see it.

## 🚀 Installation & Deployment

> ⚠️ **Warning:** Do not apply this configuration directly without updating `hardware-configuration.nix` to match your own machine's hardware, or your system may fail to boot.

### 1. Clone the repository

```bash
git clone https://github.com/minhz721/<your-repo> ~/nixos
cd ~/nixos
```

### 2. Generate your hardware configuration & set username

Overwrite the repository's hardware file with your local hardware setup:

```bash
sudo cp /etc/nixos/hardware-configuration.nix .
```

*(Optional)* Change `user = "leomin";` in `flake.nix` if deploying for a different user/hostname.

### 3. Apply the configuration

Rebuild and switch to the system configuration using `nh` (recommended) or standard `nixos-rebuild`:

```bash
# Using nh (Nix Helper)
nh os switch

# Or using standard nixos-rebuild (replace <user> with the value set in flake.nix)
sudo nixos-rebuild switch --flake .#leomin
```

## 🛠️ Useful Commands

- **Update all flake inputs:**
  ```bash
  nix flake update
  ```
- **Update custom Thorium package:**
  ```bash
  ./scripts/update-thorium.sh
  ```
- **Rebuild and switch using NH:**
  ```bash
  nh os switch
  ```
- **Clean up old generations manually:**
  ```bash
  nh clean all --keep 3
  ```
- **Optimize the Nix store:**
  ```bash
  nix-store --optimise
  ```

## 🔍 Troubleshooting & Utilities

### SwayFX Window Inspection

Get `app_id` or window `name` for configuring floating rules:

```bash
swaymsg -t get_tree | grep -E '"app_id"|"name"'
```

For XWayland applications:

```bash
xprop WM_CLASS
```

### Creating a Bootable USB with Ventoy

Run Ventoy temporarily without installing it permanently:

```bash
NIXPKGS_ALLOW_UNFREE=1 nix shell nixpkgs#ventoy --impure
```

Check your target drive using `lsblk`, then install:

```bash
sudo ventoy -i /dev/sdX
```

## 👤 Author

- **GitHub:** [@minhz721](https://github.com/minhz721)

Feel free to fork this repository or borrow snippets for your own NixOS journey!
