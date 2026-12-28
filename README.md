# .dotfiles

macOS + Zsh dotfiles managed with [chezmoi](https://www.chezmoi.io/), supporting separate **work** and **personal** machine profiles.

## Fresh Mac Setup

1. Install [Homebrew](https://brew.sh/) (if not already installed):
   ```zsh
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```

2. Install `chezmoi` and initialize your dotfiles:
   ```zsh
   brew install chezmoi
   chezmoi init --apply https://github.com/d-wierdsma/.dotfiles.git
   ```

On first run, `chezmoi` will prompt you once per machine for:
- **Is this a work machine?** (`true` / `false`)
- **Git user name** (defaults to `Daniel Wierdsma`)
- **Git user email** (defaults to personal email on personal machines; blank on work machines)

Answers are stored locally in `~/.config/chezmoi/chezmoi.toml` and never committed to git. Applying will also:
- Install [Oh My Zsh](https://ohmyz.sh/) (once, if `~/.oh-my-zsh` does not exist)
- Install CLI packages from `~/.Brewfile` via `brew bundle` (and automatically re-run whenever `~/.Brewfile` changes)

## Work vs. Personal & Machine-Local Overrides

- **Tracked, profile-aware config** (`home/dot_zshrc.tmpl`, `home/dot_gitconfig.tmpl`, `home/dot_Brewfile.tmpl`): Use `{{ if .isWork }}` blocks for non-sensitive differences between work and personal machines.
- **Untracked local shell overrides (`~/.zshrc.local`)**: Automatically sourced at the end of `~/.zshrc`. Put secrets, `GOOGLE_APPLICATION_CREDENTIALS`, tokens, or company-specific environment variables here so they stay out of git.
- **Untracked local git overrides (`~/.gitconfig.local`)**: Automatically included at the end of `~/.gitconfig`. Put machine-specific signing keys, work `url.insteadOf` rules, or credential helpers here.

## Daily Workflow

```zsh
# Edit a managed file (opens the chezmoi source template)
chezmoi edit ~/.zshrc
chezmoi edit ~/.gitconfig
chezmoi edit ~/.Brewfile

# Preview pending changes
chezmoi diff

# Apply changes to $HOME (also runs brew bundle if ~/.Brewfile changed)
chezmoi apply

# Pull latest changes from GitHub and apply them
chezmoi update

# Open a shell in the dotfiles git repo to commit & push
chezmoi cd
```

## Changing a Machine's Profile Later

Re-run initialization with `--prompt` or edit `~/.config/chezmoi/chezmoi.toml`, then run `chezmoi apply`:

```zsh
chezmoi init --prompt --apply
```
