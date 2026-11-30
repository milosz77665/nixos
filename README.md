# Nix Configuration

## Overview and Contract

This repository supports NixOS, standalone Home Manager on Linux and macOS, and
nix-on-droid. Hosts select modules through project options; profiles group modules
into reusable sets. On NixOS and Droid, the host's `modules.nix` is shared by the
system and Home Manager trees, so project options are set once.

The project follows these rules:

- Multi-platform support does not mean every application runs on every target.
- A module owns its application's options, settings and required integration within
  the scope it provides on that target.
- Modules can be shared between users of this project. Hosts choose settings through
  module options rather than moving application configuration into a host `home.nix`.
- Target-specific files are optional. A system-only integration can intentionally
  have no effect in standalone Home Manager.
- Profiles compose modules; a host can override their defaults without changing the
  profile itself.

For example, the desktop modules have different scopes on Linux:

| Module | NixOS | Standalone Home Manager |
| ------ | ----- | ----------------------- |
| Qtile | Qtile, Python extensions, X server integration and user configuration | User configuration and helper tools; install Qtile and its Python extensions separately |
| Niri | Niri system integration and user configuration | Niri, helper tools and user configuration; system/session integration belongs to the underlying distribution |

These desktop integrations are inactive on macOS and Droid. Their absence there is
intentional, not a failure of multi-platform support.

`flake.nix` defines inputs and outputs and merges hosts from `hosts/production.nix`
and `hosts/test/default.nix`. Library helpers handle construction and validation.

### Repository at a Glance

```
modules/       core, program, hardware, theme, desktop and profile modules
hosts/         production.nix, test/default.nix and machine-specific configuration
lib/           builders, importers, utils, checks, flake helpers and unit tests
templates/     starting point for a new program module
flake.nix      thin entry point: inputs, outputs and helper calls
```

`hosts/test/**` contains fixtures used by CI.

## Quick Start

You need Nix with flakes enabled and Git. Run NixOS commands on NixOS, Home Manager
commands on the target Linux/macOS machine, and Droid commands inside nix-on-droid.
Create a separate host for each machine.

| Target | Builder | Native host files | `system` |
| ------ | ------- | ----------------- | -------- |
| NixOS | `mkSystem` | `configuration.nix`, hardware configuration | `x86_64-linux` by default |
| Home Manager Linux | `mkHome` | None | `x86_64-linux` by default |
| Home Manager macOS | `mkHome` | None | Set `aarch64-darwin` or `x86_64-darwin` |
| nix-on-droid | `mkNixOnDroid` | `nix-on-droid.nix` | `aarch64-linux` by default |

### 1. Clone the repository

```bash
git clone https://github.com/milosz77665/nixos.git ~/.config/nixos
cd ~/.config/nixos
```

### 2. Create the host directory

```bash
host="my-host"
mkdir -p "hosts/$host"
cp hosts/vars.example.nix "hosts/$host/vars.nix"
```

Use your own name instead of `my-host`. The commands below use this shell variable;
the registration examples use the same name literally. It becomes the output name
and, on NixOS, the default hostname.

### 3. Fill in vars.nix

Open `hosts/my-host/vars.nix` and fill in the fields described in
[Hosts and vars](#hosts-and-vars). This file contains personal data and is ignored by Git.

### 4. Choose what the host enables

Create `hosts/my-host/modules.nix`. A minimal CLI-oriented configuration can use the
development profile on Linux, macOS or Droid:

```nix
{
  profiles.dev.enable = true;
}
```

For a Linux desktop, this alternative example adds a session and appearance modules:

```nix
{
  profiles.niri.enable = true;
  profiles.dev.enable = true;

  desktop.xdg.enable = true;
  programs.terminals.ghostty.enable = true;

  theme = {
    palette.variant = "espresso"; # palette and fonts are on by default
    cursors.enable = true;
    gtk.enable = true;
    wallpapers.enable = true;
  };
}
```

This file sets project options declared under `modules/`, including shared `core`
options. Native NixOS settings belong in `configuration.nix`; native Droid settings
belong in `nix-on-droid.nix`.

### 5. Copy the hardware configuration (NixOS only)

The installer writes the file to `/etc/nixos/hardware-configuration.nix`. Copy it into
the host:

```bash
sudo cp /etc/nixos/hardware-configuration.nix "hosts/$host/"
sudo chown "$USER" "hosts/$host/hardware-configuration.nix"
```

Standalone Home Manager and nix-on-droid do not use this file.

### 6. Create configuration.nix (NixOS only)

Create `hosts/my-host/configuration.nix` with the bootloader. The NixOS state version is
set globally from `vars.systemStateVersion` in `modules/core/nixos/state-version.nix`:

```nix
{
  imports = [ ./hardware-configuration.nix ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # On a BIOS machine use GRUB instead:
  # boot.loader.grub.enable = true;
  # boot.loader.grub.device = "/dev/sda";
}
```

On nix-on-droid, create `hosts/my-host/nix-on-droid.nix` instead:

```nix
{ vars, ... }:
{
  environment.etcBackupExtension = ".bak";
  android-integration.termux-setup-storage.enable = true;
  system.stateVersion = vars.systemStateVersion;
}
```

Standalone Home Manager does not need either file.

### 7. Register the host in hosts/production.nix

Production hosts are declared in `hosts/production.nix`. Merge the appropriate
expression below into the matching output attribute with `//`, keeping existing
hosts:

```nix
# NixOS: nixosConfigurations
mkHostIfVars "my-host" localLib.builders.mkSystem { }
```

```nix
# Home Manager Linux: homeConfigurations
mkHostIfVars "my-host" localLib.builders.mkHome { }
```

```nix
# Home Manager macOS: homeConfigurations
mkHostIfVars "my-host" localLib.builders.mkHome {
  system = "aarch64-darwin"; # Use x86_64-darwin on an Intel Mac.
}
```

```nix
# nix-on-droid: nixOnDroidConfigurations
mkHostIfVars "my-host" localLib.builders.mkNixOnDroid { }
```

`mkHostIfVars` only creates the output when the host's `vars.nix` exists. Test hosts
live in `hosts/test/default.nix` and pass explicit `custom*Path` arguments.

### 8. Build and switch

Use `path:$PWD` so Nix sees the untracked `vars.nix`:

```bash
# NixOS
sudo nixos-rebuild switch --flake "path:$PWD#$host"

# Standalone Home Manager on Linux or macOS
home-manager switch --flake "path:$PWD#$host"

# nix-on-droid
nix-on-droid switch --flake "path:$PWD#$host"
```

If `home-manager` is not installed yet, run its CLI from the project's input instead:

```bash
nix run --inputs-from . home-manager -- switch --flake "path:$PWD#$host"
```

A plain `.#my-host` uses the Git-tracked source and does not see the ignored
`vars.nix`. Keep using `path:$PWD` for local hosts; never commit their vars files.

## Hosts and Vars

A host directory contains everything specific to a machine:

| File                         | Purpose                                   |
| ---------------------------- | ----------------------------------------- |
| `vars.nix`                   | personal data, local and ignored by Git   |
| `modules.nix`                | project options enabled for this host     |
| `configuration.nix`          | native NixOS settings (NixOS only)        |
| `hardware-configuration.nix` | filesystems and hardware (NixOS only)     |
| `nix-on-droid.nix`           | native nix-on-droid settings (droid only) |

The only host-specific thing outside `hosts/<name>/` is the registration entry in
`hosts/production.nix` (or `hosts/test/default.nix` for CI fixtures). Shared defaults,
such as timezone and locale, live in `modules/core` and can be overridden in the host's
`configuration.nix`:

```nix
{
  time.timeZone = "Europe/Warsaw";
  i18n.defaultLocale = "pl_PL.UTF-8";
  services.xserver.xkb.layout = "pl";
  console.keyMap = "pl2";
}
```

`modules.nix` sets project options from `programs`, `hardware`, `theme`, `desktop`,
`core` and `profiles`. These are the options declared by this repository, not arbitrary
upstream options with the same root. For example, use `programs.dev.git.enable`, not
Home Manager's native `programs.git.enable`.

Application-specific choices stay behind the module's public options. For example,
the host can select its wallpaper without owning the wallpaper deployment code:

```nix
{
  theme.wallpapers = {
    enable = true;
    active = "mountains.jpg";
  };
}
```

There is no host `home.nix`: a new configurable application setting belongs in its
module's options and implementation. Native NixOS and Droid settings remain in their
respective host files.

### vars.nix Fields

| Field                 | Meaning                                                                       |
| --------------------- | ----------------------------------------------------------------------------- |
| `user.name`           | target username, also used for Home Manager                                   |
| `user.fullName`       | user description on NixOS                                                     |
| `homeStateVersion`    | Home Manager state version (`home.stateVersion`)                              |
| `systemStateVersion`  | NixOS or nix-on-droid state version (`system.stateVersion`); system hosts only |
| `homeDirectory`       | home directory for the target platform                                        |
| `repoPath`            | absolute path to this repository checkout; required only for live dotfiles    |
| `git.username`        | Git author name, used when the git module is enabled                          |
| `git.email`           | Git author email, used when the git module is enabled                         |

`homeDirectory` depends on the platform:

| Platform     | Example                                |
| ------------ | -------------------------------------- |
| Linux        | `/home/<user>`                         |
| macOS        | `/Users/<user>`                        |
| nix-on-droid | `/data/data/com.termux.nix/files/home` |

Rules for vars:

- `hosts/<name>/vars.nix` is local and must never be committed,
- there is no fallback to test data: `mkHostIfVars` omits a host whose vars file is
  missing; a builder called directly with a missing vars file reports an error,
- `homeStateVersion` is required for every host,
- `user.fullName` is required for NixOS hosts only,
- `repoPath` is required only for live dotfiles and must be an absolute path,
- `git.username` and `git.email` are required only when the git module is enabled,
- `systemStateVersion` is required for NixOS and nix-on-droid hosts; standalone Home
  Manager hosts may omit it,
- fields are validated at the point of use: builders and modules fail the build with a
  clear message when a required field is missing or invalid,
- on NixOS, `system.stateVersion` is set by `modules/core/nixos/state-version.nix`; on
  nix-on-droid it is set in `nix-on-droid.nix`,
- `hosts/test/**/vars.nix` are repository fixtures used by CI,
- vars are not a secret store. Ignoring them in Git does not keep their evaluated
  contents out of the Nix store. Tokens, keys and passwords do not belong there,
- to keep several var sets outside the repository, copy the selected one into the
  ignored host file:

  ```bash
  cp ~/.config/nixos-vars/personal.nix "hosts/$host/vars.nix"
  ```

An external symlink is not equivalent to this copy: pure evaluation can reject access
outside the flake source even with `path:$PWD`. Using one requires an impure workflow;
the commands in this guide assume a regular vars file inside the host directory.

### nix-on-droid Differences

- The host uses `modules.nix`, `vars.nix` and `nix-on-droid.nix`.
- There is no `configuration.nix` and no `hardware-configuration.nix`.
- Native droid settings, such as `environment.etcBackupExtension` and
  `android-integration`, go in `nix-on-droid.nix`.
- `nix-on-droid.nix` sets `system.stateVersion` from `systemStateVersion`; Home Manager
  uses `homeStateVersion`. The droid state version can differ from the Home Manager one
  (the CI fixture `hosts/test/droid/vars.nix` uses `systemStateVersion = "24.05"` and
  `homeStateVersion = "26.05"`).
- The droid username comes from `vars.user.name`; the builder asserts that
  `vars.homeDirectory` matches nix-on-droid's fixed `user.home`.
- The checks can evaluate selected parts, including the Home Manager activation
  derivation, without forcing the full Droid activation package. This is not a full
  evaluation of every system component.
- Full activation-package evaluation requires the pinned `proot-static` store path
  from the nix-on-droid cache and impure evaluation. The `nix-on-droid` CLI adds
  `--impure`; use it explicitly with direct `nix eval` or `nix build` commands.
- Modules and profiles use the same project options as other targets, but their
  target-specific scope still applies.

## Modules and Profiles

Every module lives in its own directory and declares options whose path matches the
directory relative to `modules/`:

| Directory                     | Option                |
| ----------------------------- | --------------------- |
| `modules/programs/dev/neovim` | `programs.dev.neovim` |
| `modules/hardware/audio`      | `hardware.audio`      |
| `modules/theme/gtk`           | `theme.gtk`           |
| `modules/desktop/xdg`         | `desktop.xdg`         |

### Module roots

The first path segment of an option is its root and tells you where a module belongs.
Five roots are auto-discovered by the importer (`lib/flake/moduleRoots.nix`); `core` is
imported explicitly by every builder.

| Root        | Holds                                                                 | Available on                      |
| ----------- | --------------------------------------------------------------------- | --------------------------------- |
| `programs`  | user-facing apps and tools (editors, terminals, browsers, media)      | NixOS, Home Manager, nix-on-droid |
| `hardware`  | system services and drivers (PipeWire, TLP, Bluetooth, NetworkManager) | NixOS only                        |
| `desktop`   | desktop-wide defaults and integrations                                | NixOS, Home Manager, nix-on-droid |
| `theme`     | visual appearance (palette, fonts, icons, cursors, GTK, wallpapers)   | NixOS, Home Manager, nix-on-droid |
| `profiles`  | bundles that enable several program modules at once                   | NixOS, Home Manager, nix-on-droid |
| `core`      | shared defaults and cross-cutting options imported by every host      | NixOS, Home Manager, nix-on-droid |

`programs` vs `hardware`: a program is something the user launches, a hardware module
manages the machine underneath it. For example `programs/audio/pavucontrol` is the
volume control while `hardware/audio` is the PipeWire server. `hardware/*` modules are
imported only by `mkSystem`, so they are NixOS-only; standalone Home Manager and
nix-on-droid hosts use `programs/*` instead.

`desktop` vs `programs`: `desktop/*` holds desktop-level defaults that apply across
programs (today that is `desktop/xdg`, the default application per MIME type), while
`programs/*` holds one module per application.

`core` differs from the other roots: builders import it explicitly. It holds shared
defaults — `essentials` (base CLI tools), `c-toolchain`
(native build tools), `host` (target kind, display server and `core.host.isWayland`),
`theme` (default theme enables), `dotfiles` (store vs live deployment) and
`core/nixos/*` (NixOS-only defaults such as locale, networking and the user account).
Some defaults can be overridden through project options such as
`core.c-toolchain.enable`, `core.host.display` and `core.dotfiles.mode`.

Module files:

- `default.nix` — required, declares options and may set defaults within its own namespace,
- `home.nix` — Home Manager configuration, optional,
- `system.nix` — NixOS configuration, optional,
- `droid.nix` — nix-on-droid configuration, optional,
- `dotfiles/` — static files that work without Nix.

`system.nix` only applies on NixOS; on standalone Home Manager and nix-on-droid it is a
no-op.

The importer and checks share `lib/utils/getModuleDirectories.nix`. It walks the roots
recursively, skips `dotfiles`, and treats a directory containing `default.nix` as a
module without descending further inside it.

The importer loads `default.nix` plus the existing file for the selected layer. NixOS
uses system and Home Manager layers; Droid uses Droid and Home Manager layers. The
same option declarations and host selections are therefore available in both trees:

```
hosts/<host>/modules.nix
        |
        +-- mkSystem ------> NixOS + Home Manager
        +-- mkHome --------> Home Manager
        +-- mkNixOnDroid --> nix-on-droid + Home Manager
```

### Builders

| Builder        | Target                  | Optional path overrides                                          |
| -------------- | ----------------------- | ---------------------------------------------------------------- |
| `mkSystem`     | NixOS + Home Manager    | `customVarsPath`, `customModulesPath`, `customConfigurationPath` |
| `mkHome`       | standalone Home Manager | `customVarsPath`, `customModulesPath`                            |
| `mkNixOnDroid` | nix-on-droid            | `customVarsPath`, `customModulesPath`, `customNixOnDroidPath`    |

Every builder takes `hostName` and `system`. With the normal registration,
`hostName` matches the output name; it is also the default NixOS hostname.
`system` defaults to `x86_64-linux`, except `mkNixOnDroid`,
which defaults to `aarch64-linux`. The path overrides let test hosts use fixture files
instead of the conventional `hosts/<hostName>/...` layout.

Production hosts are wrapped with `localLib.flake.mkHostIfVars`, which takes the hosts
directory and only emits an output when the host has `vars.nix`. `mkSystem` and
`mkNixOnDroid` require `systemStateVersion` in vars; `mkHome` requires only
`homeStateVersion`.

`core.c-toolchain` is enabled by default on Linux and nix-on-droid so native builds
(for example tree-sitter parsers) work; macOS leaves it off.

Configuration inside a module is wrapped in `lib.mkIf cfg.enable`. Linux-only code in
`home.nix` uses `pkgs.stdenv.isLinux`. Inactive modules must not break a host on another
platform; enabling an application is only supported where its integration provides it.

`core.host.kind` is set by the builder (`nixos`, `home`, or `droid`).
`core.host.display` defaults to `none`; desktop profiles set it with
`lib.mkDefault` (`wayland` or `x11`), and a host can override it explicitly.
`core.host.isWayland` is derived from `core.host.display`.

Some modules use `assertions` to enforce hard dependencies, for example a Wayland
compositor that requires `core.host.display = "wayland"`. Packages needed at runtime
are installed by the module itself. Never hardcode user paths; use
`config.home.homeDirectory` or `$HOME`.

### Profiles

Profiles group commonly used modules and are enabled from `modules.nix`:

| Profile   | Contents                                                                                                       |
| --------- | -------------------------------------------------------------------------------------------------------------- |
| `niri`    | Niri session with Waybar, Fuzzel, Swaybg, Swaylock, Swaync, SDDM, Flameshot and Wayland tools |
| `qtile`   | Qtile session with Rofi, Picom, Feh, Dunst, SDDM, Flameshot and X11 tools                                      |
| `dev`     | Atuin, Lazygit, Yazi, Git, Neovim and Bash                                                                     |
| `gaming`  | Heroic, Lutris, Steam and Wine — software only, no GPU drivers                                                  |

`profiles.niri` and `profiles.qtile` set `core.host.display` with `lib.mkDefault`.
They must not be enabled together because the display setting would conflict.

Profiles do not enable theme modules. The host chooses `theme.wallpapers`,
putting desktop-specific wallpaper choices in `hosts/<name>/modules.nix`.

Profiles do not replace explicit modules. A host can enable a profile and then add or
remove individual programs. Profile module enables use `lib.mkDefault`, so a host can
disable an individual program without `lib.mkForce`.

Program directories `modules/programs/wayland` and `modules/programs/x11` group
protocol-specific leaf modules. Universal programs stay in functional categories such
as `programs/terminals`, `programs/notifications`, or `programs/launchers`. A protocol
category describes compatibility, not a session dependency: `programs.wayland.waybar`
can be used with any Wayland compositor.

Leaf modules may configure native upstream options, but must not set another module's
project options. The isolation check covers definitions in `default.nix`, target files
and imported files inside the module directory. Profiles are exempt because composing
project options is their purpose.

## Dotfiles and Theme

`dotfiles/` must be self-contained: no Nix placeholders or interpolation. Runtime paths
use `$HOME` or environment variables. A file generated by Nix is not a dotfile.

Modules deploy static files through `localLib.utils.mkDotfilesSource`:

- `store` (default) — Home Manager sources come from the Nix store,
- `live` — sources link to the checkout at `vars.repoPath` through
  `mkOutOfStoreSymlink`; edits take effect without another activation.

Each module shipping dotfiles exposes `dotfiles.mode`, defaulting to
`core.dotfiles.mode`. Set the global option for all such modules or override it per
program. Only live sources require `repoPath`; it must point to the checkout that
exists on the target machine. Generated Nix configuration still requires a rebuild.

### Theme and Palette

The `theme/` root holds visual settings. Modules are selected individually and share
palette, font and icon options. The theme base (`modules/core/theme.nix`) enables
`theme.palette` and `theme.fonts` by default, and `theme.icons` on Linux:

| Module                    | Provides                                                       |
| ------------------------- | -------------------------------------------------------------- |
| `theme.palette`           | curated 16-color palette (3 built-in variants)                 |
| `theme.fonts`             | monospace font (Nerd Fonts and Noto) via fontconfig            |
| `theme.icons`             | Papirus icon theme                                             |
| `theme.cursors`           | Bibata cursor theme                                            |
| `theme.gtk`               | Dracula GTK theme, wired to palette, icons and font            |
| `theme.wallpapers`        | wallpaper collection and the active wallpaper                  |
| `theme.pywal`             | runtime wallpaper-to-colors override of the palette            |
| `theme.nix-on-droid-theme` | droid terminal font and colors                                |

`theme.palette` provides the curated 16-color palette used by GTK, Rofi, Waybar, dunst,
Fuzzel, Swaylock, Qtile and the droid theme. Customize the look in the host's
`modules.nix`:

```nix
theme = {
  palette = {
    enable = true;
    variant = "espresso";
    # Override a single color of the built-in variant:
    palettes.espresso.color4 = "#22a2c9";
  };
  fonts.enable = true; # JetBrainsMono Nerd Font by default
  icons = {
    enable = true;
    name = "Papirus"; # default: Papirus-Dark
  };
  cursors = {
    enable = true;
    size = 28; # default: 24
  };
  wallpapers = {
    enable = true;
    active = "mountains.jpg";
  };
};
```

The built-in variants are `blueberry-banana`, `espresso` and `midnight`. You can override
any color of a built-in variant through `theme.palette.palettes.<variant>.<color>`; a
partial override keeps the remaining built-in colors. Adding a completely new variant
means editing `modules/theme/palette/default.nix` (the `variant` enum is fixed). The theme
base supplies the palette default; profiles do not set it.

To switch the monospace font, change `theme.fonts.monospace.name`, `.package` and `.file`
together — they must stay consistent (the `file` field is used by consumers such as the
droid terminal).

Rofi, Waybar and Qtile's shared font setting use the generic `monospace` family.
When enabled, `theme.fonts` maps it to the selected font through Fontconfig. Without
this module, those dotfiles use the system's default monospace font.

`theme.pywal` can be enabled together with `theme.palette`. Nix writes palette
colors as regular files under `~/.cache/wal`, and a later `wal` run overwrites them
with wallpaper-derived colors. The next rebuild copies the palette back, so the last
writer wins. Waybar, Rofi, Fuzzel, dunst, Swaylock and GTK read these shared files;
Fuzzel uses the configured font and icon theme. Enabling `theme.fonts` and
`theme.icons` installs the corresponding assets; they may also be provided
externally. On nix-on-droid the palette skips `colors.json` because the droid theme
reads palette values directly.

`theme.wallpapers.active` selects the wallpaper used by the session.

### Default Applications (desktop.xdg)

`desktop.xdg` sets the default application per file type (MIME) across the desktop. Enable
it and pick the app for each role in `modules.nix`:

```nix
desktop.xdg = {
  enable = true;
  browser = "firefox";
  codeEditor = "vscode";
  pdfViewer = "zathura";
  mediaPlayer = "mpv";
  fileManager = "nemo";
};
```

Each role accepts only the apps listed in `modules/desktop/xdg/applications.nix`, and the
chosen app applies only when its own program module is enabled (for example
`programs.browsers.firefox.enable = true`):

| Role                 | Available choices                 |
| -------------------- | --------------------------------- |
| `browser`            | `brave`, `chrome`, `firefox`      |
| `imageViewer`        | `imv`                             |
| `imageEditor`        | `gimp`                            |
| `codeEditor`         | `vscode`                          |
| `pdfViewer`          | `evince`, `okular`, `zathura`     |
| `textEditor`         | `gnome-text-editor`, `vscode`     |
| `officeWriter`       | `libreoffice`                     |
| `officeSpreadsheet`  | `libreoffice`                     |
| `officePresentation` | `libreoffice`                     |
| `mediaPlayer`        | `mpv`                             |
| `torrentClient`      | `qbittorrent`                     |
| `fileManager`        | `nautilus`, `nemo`, `thunar`      |

## Adding a Program

1. Copy the template:

   ```bash
   cp -r templates/program modules/programs/<category>/<program>
   ```

2. Rename `programs.category.program` to match the directory, for example
   `modules/programs/dev/foo` becomes `programs.dev.foo`, and write a meaningful
   `mkEnableOption` description.

3. Fill in `default.nix`, then add `home.nix`, `system.nix` or `droid.nix` only when
   needed. Put static files in `dotfiles/` and link them from the module with
   `localLib.utils.mkDotfilesSource`. Install runtime packages and add `assertions` for
   hard dependencies. Delete the copied `README.md` — it describes the template itself,
   not your module.

4. Enable the program in `hosts/<name>/modules.nix` or in a profile.

5. Run the validation commands below.

The template lives outside `modules/`, so the importer does not see it. Do not copy
`templates/` into `modules/`. `templates/` is an ordinary copy-paste scaffold — it is
not the Nix flake `templates` output, so `nix flake init -t` does not use it.

## Validation and CI

Use the existing unit tests and flake checks after a change:

```bash
# Syntax of a changed file, for example:
nix-instantiate --parse modules/programs/dev/opencode/default.nix

# Unit tests
nix eval --raw --file lib/tests/default.nix

# Structure and evaluation checks, without builds
nix flake check --no-build
```

The unit tests cover importers, discovery, vars validation, duplicate detection,
dotfiles source resolution, the CI manifest and structural checks. They use small
fixtures and synthetic data rather than building systems. Run them separately;
`nix flake check` does not invoke this unit-test entry point.

Some flake checks evaluate many configurations and can take several minutes. They
are not syntax-only checks. A Git-based flake sees only tracked files; use a `path:`
source when you intentionally need local untracked files included.

These validation levels provide different guarantees:

| Level | What it establishes |
| ----- | ------------------- |
| Unit test | A helper or check behaves as expected on selected inputs |
| Evaluation | Modules compose, required values resolve and checked assertions hold |
| Build | The requested derivation and its dependencies can be built |
| Activation | The generated configuration can be applied to the target environment |
| Runtime | The application or service actually behaves as intended |

Evaluation and successful builds do not by themselves prove activation or runtime
behavior.

Evaluate the local host you changed, using the `host` variable from Quick Start:

```bash
# NixOS
nix eval --raw "path:$PWD#nixosConfigurations.$host.config.system.build.toplevel.drvPath"

# Standalone Home Manager
nix eval --raw "path:$PWD#homeConfigurations.$host.activationPackage.drvPath"
```

To build without switching:

```bash
# NixOS
nix build --no-link "path:$PWD#nixosConfigurations.$host.config.system.build.toplevel"

# Standalone Home Manager
nix build --no-link "path:$PWD#homeConfigurations.$host.activationPackage"
```

For a full Droid build, run inside nix-on-droid. Its default Nix configuration
already includes the Nix-on-Droid cache and public key; these settings are not
declared globally by this flake, so other targets do not need to accept them:

```bash
nix build --impure --no-link \
  "path:$PWD#nixOnDroidConfigurations.$host.activationPackage"
```

### Flake checks

The checks run over the module roots `programs`, `hardware`, `theme`, `desktop` and
`profiles`. `nix flake check` runs one check per concern:

- `module-has-default` — every module directory has a `default.nix`,
- `option-has-description` — every option has a non-empty description,
- `option-path-matches-directory` — option paths match their directory and expose `enable`,
- `module-isolation` — leaf modules do not set other modules' project options;
  native upstream options are allowed and profiles are exempt,
- `no-orphan-module-files` — a text-based heuristic flags apparently unused Nix files,
- `module-evaluates-on-base` — leaf modules evaluate on the project base for the
  selected platform cases that have an integration file,
- `module-has-effect` — enabling a module changes the selected derivation or, for
  Droid system integration, its compared configuration values,
- `profile-evaluates` — profiles evaluate on Linux Home Manager, NixOS and Droid,
- `all-configurations-evaluate` — flake hosts evaluate the checked derivations and
  assertions; Droid checks its environment and embedded Home Manager derivation,
- `no-duplicate-packages` — test hosts' Home Manager package lists do not contain
  different derivations of the same package; this does not inspect the whole closure,
- `vars-schema` — committed vars fixtures satisfy the schema.

Module checks use the Linux project base and selected macOS/Droid Home Manager
modules from the fixtures. They do not require every application to work everywhere.

Two checks warn instead of failing: `host-enables-acting-module` flags directly
host-enabled modules with no imported integration file, and `vars-unknown-keys`
reports unknown keys in the checked vars fixtures and example.

### CI hosts and builds

`hosts/test/default.nix` is the source of truth for test hosts. Flake output
`lib.testHosts` derives their names and build matrix through
`lib/flake/mkTestHostManifest.nix`. The workflow checks that only these hosts are
present in CI, then builds the NixOS and standalone Home Manager fixtures on matching
runners. Duplicate-package checks use the same test configurations.

To add a test host, add its fixtures under `hosts/test/` and register it in
`hosts/test/default.nix`. There is no separate host-name list to update in the workflow.
A previously unsupported build platform also needs a runner mapping in the manifest
helper.

CI runs unit tests, formatting, structure/evaluation checks and fixture builds. It
does not activate the fixtures, test complete desktop sessions or build the full Droid
activation package.

### Formatting

```bash
nix fmt
```

Without arguments the formatter only takes Git-tracked files, so pass new files
explicitly. The `pre-commit` hook formats staged `.nix` files. Enable it with:

```bash
git config core.hooksPath .githooks
```

## Troubleshooting

### A production host is missing

Check its registration and the presence of `hosts/<name>/vars.nix`. `mkHostIfVars`
omits missing hosts, and `.` does not include ignored vars. Use `path:$PWD` for your
local host. For example, list Home Manager outputs with:

```bash
nix eval --json "path:$PWD#homeConfigurations" --apply builtins.attrNames
```

### A module is not discovered

Check its root and `default.nix`. Discovery does not descend inside a directory
already identified as a module, and ignores `dotfiles`. Files outside the Git-tracked
source are absent from a plain `.` flake; `templates/` is intentionally outside the
module roots.

### Live dotfiles point to the wrong checkout

`vars.repoPath` must name the checkout on the target machine. Changing the path or
switching deployment mode requires another activation; only subsequent edits to the
linked static files are live.

### Droid cannot resolve its activation package

Run on the intended Droid target and check access to the nix-on-droid cache. Direct
Nix commands need `--impure` for the full activation package. The default Droid
configuration includes `https://nix-on-droid.cachix.org` in `nix.substituters` and
its signing key in `nix.trustedPublicKeys`; verify those settings on the Droid
installation if downloads fail. Successful partial evaluation does not establish
that the required `proot-static` path is available.

### Home Manager reports an existing file

Inspect the conflicting file before replacing it. For standalone Home Manager, a
backup extension can preserve it during activation:

```bash
home-manager -b backup switch --flake "path:$PWD#$host"
```

Choose an unused extension if an earlier backup already exists. The NixOS builder
already configures the `bak` extension.

## Maintenance and Updates

Update application packages within the configured channels with `nix flake update`.
Qtile and its Python extensions use the separate `nixpkgs-qtile` input, pinned to a
specific revision so ordinary updates leave them unchanged. Update that revision in
`flake.nix` only when intentionally upgrading Qtile.

Read the repository in this order:

1. `flake.nix` — inputs, outputs and helper calls,
2. `hosts/production.nix` and `hosts/test/default.nix` — host definitions,
3. `lib/flake/` — host registration, CI manifest, module roots and formatter helpers,
4. `lib/builders/` — how a host becomes a system, Home Manager or droid configuration,
5. `lib/importers/` — how modules are discovered,
6. `lib/utils/` — path and schema helpers shared by importers and checks,
7. `lib/checks/` — how flake checks are composed,
8. `modules/core/` — shared settings and defaults,
9. one module — `default.nix`, `home.nix`, `system.nix`, `droid.nix`,
10. one host — `modules.nix`, `configuration.nix`, `vars.nix`,
11. `lib/tests/` — helper and check unit tests with their fixtures.

Where to change what:

| Change                                      | Location                                             |
| ------------------------------------------- | ---------------------------------------------------- |
| Add a program                               | `modules/programs/<category>/<program>/`             |
| Choose application settings on a host       | the application's project options in `hosts/<name>/modules.nix` |
| Change application implementation           | the module's `default.nix`, `home.nix`, `system.nix` or `droid.nix` |
| Enable programs on a machine                | `hosts/<name>/modules.nix`                           |
| Change a machine's bootloader or filesystem | `hosts/<name>/configuration.nix` and hardware config |
| Change personal data                        | `hosts/<name>/vars.nix`                              |
| Change shared defaults                      | `modules/core/`                                      |
| Change theme or palette                     | `modules/theme/`                                     |
| Add a machine                               | `hosts/<name>/` plus `hosts/production.nix`          |
| Add a CI test host                          | `hosts/test/` fixtures plus `hosts/test/default.nix` |
| Change flake inputs or outputs              | `flake.nix`                                          |
| Change check composition                    | `lib/checks/mkFlakeChecks.nix`                       |
| Change CI platform runners                  | `lib/flake/mkTestHostManifest.nix`                    |
| Add a reusable program set                  | `modules/profiles/<name>/`                           |

Keep `homeStateVersion` and `systemStateVersion` tied to the installation's history,
not the current software version. Review the relevant migration notes before changing
them.
