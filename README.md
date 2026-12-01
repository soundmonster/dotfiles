# dotfiles

Managed with [chezmoi](https://chezmoi.io). The source lives in `~/.local/share/chezmoi`
(`chezmoi cd` takes you there).

Packages come from Homebrew on both macOS and Linux, from one shared list in
`.chezmoidata/packages.yaml`:

- `packages.brews`: installed everywhere
- `packages.darwin.brews` / `packages.darwin.casks`: macOS only
- `packages.linux.apt`: Linux only, just what Homebrew needs plus `zsh` (so it can be the login shell)

The `run_onchange_*-install-packages.sh` scripts re-run whenever that list changes.

## Bootstrap on macOS

1. Install [Homebrew](https://brew.sh). This also installs the Xcode Command Line Tools.
   Let the installer add `brew shellenv` to `~/.zprofile` for now; once the dotfiles are in,
   `.zshrc` does this itself and you can delete that line.
2. Make sure an SSH key that GitHub accepts is loaded (`ssh -T git@github.com`). The repo is
   cloned over SSH.
3. Install chezmoi and apply:
   ```sh
   brew install chezmoi
   chezmoi init --apply git@github.com:soundmonster/dotfiles.git
   ```
   This runs `brew bundle` with every formula and cask in the list, so it takes a while.
4. Open a new terminal (zsh is already the macOS default shell).
5. Start `nvim` once. lazy.nvim installs plugins at the versions in `lazy-lock.json`, and
   nvim-treesitter compiles its parsers with the `tree-sitter` CLI from Homebrew.
   Then check `:checkhealth`.
6. Optional:
   - `mise install` to install the runtimes in `~/.config/mise/config.toml`
   - `atuin login` to sync shell history
   - Unquarantine WezTerm:
     ```sh
     xattr -rd com.apple.quarantine /Applications/WezTerm.app
     ```

## Bootstrap on Linux (Debian / Raspberry Pi OS / openHABian)

Tested on Debian 13 (Trixie) arm64. Homebrew on Linux has arm64 bottles for everything in
the list.

Needs a user with `sudo` rights. Homebrew installs to `/home/linuxbrew/.linuxbrew`, the
only prefix where its prebuilt bottles work.

1. From the Mac, connect with agent forwarding so the Linux box can clone over SSH using your
   Mac's GitHub key, without storing a key on it:
   ```sh
   ssh -A leonid@openhab3.local
   ssh -T git@github.com   # should greet you as soundmonster
   ```
   (Accept the host key the first time you connect.)
2. Install the two things the bootstrap itself needs, then chezmoi, then apply:
   ```sh
   sudo apt-get update && sudo apt-get install -y curl git
   sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply git@github.com:soundmonster/dotfiles.git
   ```
   The Linux install script then:
   - installs the apt packages (`build-essential curl file git procps zsh`)
   - installs Homebrew if `/home/linuxbrew/.linuxbrew/bin/brew` is missing
   - runs `brew bundle` with `packages.brews`
   - changes your login shell to `/usr/bin/zsh`

   `sudo` asks for your password once at the start.

   Budget about 3.5 GB of disk: about 3 GB for `/home/linuxbrew` and about 250 MB for nvim
   plugins and parsers. In an arm64 container on an M-series Mac the apply took about
   4.5 minutes, so expect it to take a good deal longer on a Pi's SD card.
3. chezmoi is now also installed by Homebrew, so remove the bootstrap copy (`~/.local/bin`
   comes first in `$PATH`):
   ```sh
   rm ~/.local/bin/chezmoi
   ```
4. Log out and back in to get zsh, then start `nvim` once, as on macOS.

### What differs on Linux

- These configs aren't deployed: Karabiner, kitty, Ghostty, Alacritty and WezTerm, plus the
  WezTerm color schemes. `~/.terminfo` is still deployed, so `TERM=wezterm` works over SSH.
- Neovim skips Copilot (and its completion source and statusline parts), nvim-metals and the
  Elixir/Gleam/Rust LSPs. This is controlled by `is_mac` in
  `dot_config/nvim/lua/my/platform.lua`.
- Neovim connects to openHAB's language server on `127.0.0.1:5007` for `.items`, `.things`,
  `.sitemap` and `.persist` files, and for `.rules`/`.script` files inside openHAB's `rules/` and
  `scripts/` folders. openHAB runs this server itself (`services/lsp.cfg`).
- `dark-mode` and the casks aren't installed.
- Don't run `:Lazy update` or `:Lazy sync` on Linux: they would rewrite `lazy-lock.json`
  without the Mac-only plugins. Update plugins on the Mac and `chezmoi update` everywhere else.

## Day to day

```sh
chezmoi update        # pull and apply (on Linux, connect with ssh -A first)
chezmoi diff          # what apply would change
chezmoi edit ~/.zshrc # edit the source file of a target
chezmoi cd            # shell in the source repo
```

To add a package, add it to `packages.brews` (or a platform list) in
`.chezmoidata/packages.yaml` and run `chezmoi apply`.
