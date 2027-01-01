# dotfiles

My Linux setup for every machine I use: desktop, VPS, homelab, WSL. It's one repo managed with
[chezmoi](https://chezmoi.io), which copies the configs into the home directory. Servers only get the terminal
configs; desktops get the GUI ones too.

| | Every machine | Desktop only |
| --- | --- | --- |
| Configs | zsh, powerlevel10k, tmux, vim, btop | ghostty, mpv |
| Extras | tmux plugins (save and restore sessions) | Hack Nerd Font, Bibata cursor, Brave policies (needs sudo, skipped on SteamOS) |

Only configs are installed, not the programs themselves. Configs for programs you don't have just sit there unused.

## Fresh machine

1. Install the basics. `fzf`, `zoxide` and `btop` are optional.

   ```sh
   sudo apt install zsh git curl vim tmux fzf zoxide btop             # Debian, Ubuntu
   sudo dnf install zsh git curl vim-enhanced tmux fzf zoxide btop    # Fedora
   sudo pacman -S zsh git curl vim tmux fzf zoxide btop               # Arch
   ```

2. Install chezmoi into `~/.local/bin` and apply the dotfiles. **This overwrites existing files** such as `~/.zshrc`.

   ```sh
   cd ~ && sh -c "$(curl -fsLS get.chezmoi.io/lb)" -- init --apply argoneuscze/dotfiles
   ```

   It asks whether to install the desktop stuff. The default is yes if the machine has a desktop session, otherwise no.

3. Make zsh the default shell, then log out and back in.

   ```sh
   chsh -s "$(command -v zsh)"
   ```

To see the changes before they happen, leave out `--apply`, then run `~/.local/bin/chezmoi diff` and
`~/.local/bin/chezmoi apply`.

## Day to day

| | |
| --- | --- |
| Pull and apply the latest | `chezmoi update` |
| Preview pending changes | `chezmoi diff` |
| Edit a config | `chezmoi edit --apply ~/.zshrc` |
| Apply changes made in the repo | `chezmoi apply` |
| Keep an edit made directly to `~/.zshrc` | `chezmoi re-add ~/.zshrc` |
| Update the tmux plugins and prompt theme | `chezmoi apply --refresh-externals` |
| Go to the repo to commit | `chezmoi cd` |
| Change the desktop answer | `chezmoi init --prompt && chezmoi apply` |

Settings for a single machine go in `~/.zshrc.local`, which isn't tracked.

## Notes

- Prompt icons need a Nerd Font on the machine you're sitting at, not on the server
- Install separately on desktops: Noto Sans and Noto Serif (mpv subtitles use Noto Sans)
- Cursor theme: Bibata-Modern-Ice, 24px
- In tmux, `prefix` is `Ctrl-b`. Sessions are saved every 5 minutes while tmux is open on screen, and
  `prefix + Ctrl-s` saves right away
- After a reboot, run plain `tmux` first, not `tn`, and wait a few seconds before typing, because the restore
  replaces the first pane. `prefix + s` then picks a session. If they aren't back, press `prefix + Ctrl-r` right
  away, before the next save replaces them
- The same goes for closing the last session, because that stops tmux too
- Claude isn't restarted in restored panes. Run `claude --continue` there
