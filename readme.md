# Eric's macOS Dotfiles

This repository manages my terminal environment and user-level macOS
configuration with Nix and Home Manager. Homebrew is bootstrapped during the
first Home Manager activation for tools that live outside the Nix profile.

## Requirements

The current flake assumes:

- an Apple Silicon Mac (`aarch64-darwin`)
- the macOS account name `eric`
- the home directory `/Users/eric`

Change `home-manager/flake.nix` and `home-manager/home.nix` before activation
if the target machine differs.

## Bootstrap a New Mac

### 1. Install Apple's Command Line Tools

```bash
xcode-select -p >/dev/null 2>&1 || xcode-select --install
```

If the installer opens, wait for it to finish before continuing.

### 2. Install Determinate Nix

```bash
curl -fsSL https://install.determinate.systems/nix | sh -s -- install
```

Open a new Terminal window and verify that Nix is available:

```bash
nix --version
```

Determinate Nix enables flakes by default.

### 3. Clone and Link the Home Manager Configuration

```bash
mkdir -p "$HOME/src" "$HOME/.config"
git clone https://github.com/eric-tramel/dotfiles.git "$HOME/src/dotfiles"
ln -s "$HOME/src/dotfiles/home-manager" "$HOME/.config/home-manager"
```

The Zsh configuration sources `$HOME/.secrets`, but the secrets themselves do
not belong in this repository. Restore that file through a secure channel, or
create an empty placeholder:

```bash
touch "$HOME/.secrets"
chmod 600 "$HOME/.secrets"
```

### 4. Bootstrap and Activate Home Manager

The first activation uses `nix run` because the `home-manager` command has
not been installed yet:

```bash
cd "$HOME/.config/home-manager"
nix run github:nix-community/home-manager/master -- \
  switch --flake ".#eric"
```

The first activation can take a while. It installs the locked Nix packages,
installs Homebrew if it is absent, and may prompt for an administrator password
and Homebrew confirmation.

If Home Manager reports an existing-file collision, inspect the listed files
before retrying. To preserve them with an `.hm-before-nix` suffix:

```bash
nix run github:nix-community/home-manager/master -- \
  switch --flake ".#eric" -b hm-before-nix
```

Reload the managed shell:

```bash
exec zsh -l
```

Then verify the installation in the new shell:

```bash
home-manager generations
```

## Apply Configuration Changes

After the first activation, Home Manager installs its own command:

```bash
cd "$HOME/.config/home-manager"
home-manager switch --flake ".#eric"
```

The committed `flake.lock` is used automatically. Updating inputs is a
separate maintenance operation, not part of new-machine bootstrap:

```bash
cd "$HOME/.config/home-manager"
nix flake update
home-manager switch --flake ".#eric"
```

Review and commit the updated `flake.lock` after a successful switch.

## Neovim

Home Manager installs Neovim, while this repository keeps its configuration
separately. Link it after bootstrap if desired:

```bash
mkdir -p "$HOME/.config/nvim"
ln -s "$HOME/src/dotfiles/nvim/init.lua" "$HOME/.config/nvim/init.lua"
```

## Resetting Key Presses

To increase keyboard repeat speed and reduce the initial delay:

```bash
defaults write -g KeyRepeat 1.3
defaults write -g InitialKeyRepeat 10
```
