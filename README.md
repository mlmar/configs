# configs

Personal configuration for Ghostty, Helix, and tmux, plus an optional Zsh prompt.

## Install with Stow

Install GNU Stow (`brew install stow` on macOS). Run these commands from the checkout root. If you already have configs for these apps, see [Migrate an existing setup](#migrate-an-existing-setup) first. Review the preview before installing.

```sh
mkdir -p ~/.config
stow -nv xdg
stow xdg
```

To remove the links, run `stow -D xdg`. If you use a custom `XDG_CONFIG_HOME`, create it in place of `~/.config` and add `-t "$XDG_CONFIG_HOME"` to each Stow command, for example `stow -t "$XDG_CONFIG_HOME" xdg`.

Keep the checkout in place while using the links. To move the checkout, remove the links first and reinstall them from the new location.

## Migrate an existing setup

Move any existing files or symlinks at these paths under `~/.config` or your custom `XDG_CONFIG_HOME` into a backup directory. Preserve their subpaths so you can restore them later. Links created by the previous README may already be dangling after the repo layout changes.

- `ghostty/config.ghostty`
- `helix/config.toml`
- `helix/languages.toml`
- `tmux/tmux.conf`
- `tmux/workspace`
- `zsh/prompt.zsh`

For the repo settings to take effect on their own, also back up `ghostty/config` under the config root and `~/.tmux.conf` if present. On macOS, check for both `config.ghostty` and `config` under `~/Library/Application Support/com.mitchellh.ghostty/`. Ghostty loads those files after the XDG config. [Ghostty config locations](https://ghostty.org/docs/config#file-location) · [tmux manual](https://github.com/tmux/tmux/blob/master/tmux.1)

Run the Stow preview again after backing up conflicts. To roll back, remove the Stow links, return to the old checkout layout if the backed-up links point into it, and move the backups to their original locations.

## Optional Zsh prompt

`stow xdg` links the prompt file without enabling it. Skip this section on machines where Oh My Zsh or another tool already manages your prompt.

To show the current Git branch next to the directory name, add this line to `~/.zshrc` and open a new terminal session.

```zsh
source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/prompt.zsh"
```

To disable the prompt, remove that line and restart Zsh. Remove it before unstowing the file to avoid a startup error.

## Using tmux

Run `tmux source-file "${XDG_CONFIG_HOME:-$HOME/.config}/tmux/tmux.conf"` once in an existing session to load the new shortcuts. After that, press Ctrl+B followed by lowercase `r` to reload.

| Keys | Action |
| --- | --- |
| Option+Shift+Arrows | Move between panes while preserving zoom |
| Ctrl+Shift+Arrows | Switch sessions |
| Option+Shift+F | Toggle zoom |
| Option+Shift+Space or Option+Shift+P | Return to the previous pane while preserving zoom |
| Ctrl+Option+Arrows | Resize by five columns or two rows |
| Ctrl+B then `"`, `%`, or `c` | Split top/bottom, split left/right, or open a window in the active directory |

Use Option+Shift+P if the terminal cannot distinguish shifted Space. The bottom bar shows the current command, a yellow `[ZOOM]` when zoomed, and `!` for sessions requesting attention. Newly created panes retain up to 100,000 lines of history.

### Save and restore panes

Install Resurrect and Continuum once per machine, then reload the tmux config.

```sh
plugins="$HOME/.local/share/tmux/plugins"
mkdir -p "$plugins"
mkdir -p -m 700 "${XDG_DATA_HOME:-$HOME/.local/share}/tmux/resurrect"
git clone https://github.com/tmux-plugins/tmux-resurrect.git "$plugins/tmux-resurrect"
git clone https://github.com/tmux-plugins/tmux-continuum.git "$plugins/tmux-continuum"
```

Continuum saves every five minutes while a client is attached. Before shutting down, press Ctrl+B then Ctrl+S to save recent changes. After reboot, run `tmux` to restore the latest snapshot automatically. Press Ctrl+B then Ctrl+R to restore manually.

Resurrect saves sessions, window layouts, pane directories, and command lines. Keep snapshots private. Save your work separately because unsaved edits and running processes do not survive a reboot.

## Workspace presets

After running `stow xdg`, add this alias to your shell configuration or run it in the current shell.

```sh
alias workspace='"${XDG_CONFIG_HOME:-$HOME/.config}/tmux/workspace"'
```

From the project directory, run one of the following commands with your chosen session name.

```sh
workspace dev people-protect
workspace edit configs
```

Both presets focus Codex on the left and open Helix above a shell on the right. The dev preset adds a small shell above Helix for starting services manually. New sessions require `tmux`, `codex`, and `hx` on PATH. An existing session with the same name opens unchanged, even if you specify a different preset or directory.

## Set up LESS highlighting in Helix

Stow links the full `languages.toml` into the Helix config directory. Its top-level `use-grammars = { only = ["less"] }` limits fetching and building to the pinned LESS grammar. [Helix grammar selection](https://docs.helix-editor.com/languages.html#choosing-grammars)

```sh
runtime="${XDG_CONFIG_HOME:-$HOME/.config}/helix/runtime"
less_source="$runtime/grammars/sources/less"

hx --grammar fetch && hx --grammar build
```

After the parser builds, install the highlight query with CSS inheritance and check that Helix finds both the parser and the query.

```sh
test -f "$less_source/queries/highlights.scm" &&
  mkdir -p "$runtime/queries/less" &&
  {
    printf '%s\n\n' '; inherits: css'
    cat "$less_source/queries/highlights.scm"
  } > "$runtime/queries/less/highlights.scm" &&
  hx --health less
```

The original macOS setup on November 20, 2026 fetched the full grammar set, built `less.so` manually with `clang`, and installed the query above. It took several edits and fetch/build attempts before `languages.toml` reached its current LESS-only filter. Shell history records the commands and editor launches, while the intermediate edits are unknown.

If the fetch succeeds and Helix's builder fails, use the original macOS build command before installing the query.

```sh
clang -shared -fPIC -O2 -I "$less_source/src" \
  "$less_source/src/parser.c" "$less_source/src/scanner.c" \
  -o "$runtime/grammars/less.so"
```
