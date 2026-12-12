# configs

Personal configuration for Ghostty, Helix, and tmux.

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

For the repo settings to take effect on their own, also back up `ghostty/config` under the config root and `~/.tmux.conf` if present. On macOS, check for both `config.ghostty` and `config` under `~/Library/Application Support/com.mitchellh.ghostty/`. Ghostty loads those files after the XDG config. [Ghostty config locations](https://ghostty.org/docs/config#file-location) · [tmux manual](https://github.com/tmux/tmux/blob/master/tmux.1)

Run the Stow preview again after backing up conflicts. To roll back, remove the Stow links, return to the old checkout layout if the backed-up links point into it, and move the backups to their original locations.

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
