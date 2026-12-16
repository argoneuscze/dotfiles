# Dotfiles

chezmoi source directory, applied to every machine the owner uses: desktop PC, VPS, homelab, WSL. A change is done when it is safe on all of them, including a bare server with no sudo, no desktop and old distro packages.

## Headless by default

Everything is headless unless gated. Each machine answers one question at `chezmoi init`, stored as `gui` in its local chezmoi config.

- Gate desktop-only files and scripts in `.chezmoiignore.tmpl`, and desktop-only downloads in `.chezmoiexternal.toml.tmpl`.
- Read the flag as `dig "gui" false .`. Machines set up before the flag existed have no `gui` key, and `.gui` makes every chezmoi command fail there.
- When the desktop set changes, update the prompt text in `.chezmoi.toml.tmpl` and the table in `README.md` with it.
- Shell config guards each optional tool (`(( $+commands[tool] ))`, `[[ -r file ]]`), so a missing tool stays silent at startup.

## chezmoi gotchas

- `.chezmoiignore.tmpl` matches target names: `run_once_after_debloat-brave.sh` is ignored as `.chezmoiscripts/debloat-brave.sh`. A wrong name fails silently.
- Any new root file without a leading dot gets installed into `~`. Repo-only files like this one belong in `.chezmoiignore.tmpl`.
- Removing a file from the repo leaves the copy on each machine. Tell the owner which paths to delete.
- Editing a `run_once_` script makes it run again on every machine it applies to, so keep scripts idempotent.

## Verify

Test in a throwaway home; the real `~` is the owner's to apply. From the repo root:

```sh
t=$(mktemp -d); mkdir "$t/home"
cm() { chezmoi -S "$PWD" -D "$t/home" -c "$t/chezmoi.toml" --persistent-state "$t/state.boltdb" --cache "$t/cache" "$@"; }

cm init --promptDefaults
cm --override-data '{"gui":false}' apply                     # headless: full install
cm --override-data '{"gui":true}' managed                    # desktop: list only, the Brave script needs sudo
env -i HOME="$t/home" PATH="$PATH" TERM=xterm-256color script -qec "zsh -ic 'echo ok'" /dev/null
```

Passing means the headless apply exits 0, its home holds no desktop files, the desktop list has every gated file, and zsh prints `ok` with no errors.
