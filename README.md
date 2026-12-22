# dotconfig
The OGs of the software development community called it a `dotconfig`, I call it my rucksack.
As defined here, it is a digital backpack; my opinionated setup for migrating to new lands of hardware without losing sane context.
Feel free to browse through and use pieces as you see fit.

## configs
- [Neovim Configuration](./.config/nvim)
- [Zsh Configuration](./.zshrc)
- [CLI Utilities](./Brewfile)

## How to use it
```bash
# One-shot bootstrap on a fresh Mac: stows dotfiles into ~, ships scripts to
# ~/.local/bin, and offers to apply macOS defaults. Idempotent — re-run after
# `gh auth login` or `git pull` to pick up ruck-work and repo changes.
git clone https://github.com/rhettjay/ruck.git ~/ruck && ~/ruck/.local/bin/install-ruck.sh

# Manual follow-ups (install-ruck.sh prints what's left): gh auth login,
# brew bundle, secrets/escrow restore, and ~/.macos if you skipped the prompt.
```

## Got an idea?
PRs welcome

### TODO
- [ ] Add nix configuration
- [ ] [Custom CLI Utilities --> scripts](./scripts) # Need to abstract them for more public consumption
- [ ] Fix bat config colorscheme
- [ ] Fix Neovim number column highlighting# Installation
- [ ] Retrofit zsh plugin manager
- [ ] Fix terminal text-encoding to handle reverse lookup
- [ ] Fix zle tab completion. Right now fzf is only activing on keybind
- [ ] Pull in other configs for zero-day start

# License
&copy; Rhett Bulkley
Released under the GNU General Public License, version 3 or later.
