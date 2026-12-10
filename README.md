# configs

Personal configuration for Ghostty, Helix, and tmux.

## Prepare the destination

Set the checkout path and use the app configuration directories under `XDG_CONFIG_HOME` or `~/.config`.

```sh
config_repo="$HOME/projects/configs"
config_root="${XDG_CONFIG_HOME:-$HOME/.config}"
```

Run the backup block before installing or switching methods. It prints the backup directory so you can restore individual files later. Ghostty can load a legacy `config` file and the macOS Application Support files after the new XDG file. tmux can also load `~/.tmux.conf`. The block backs up those files if they exist. [Ghostty config locations](https://ghostty.org/docs/config#file-location) · [tmux manual](https://github.com/tmux/tmux/blob/master/tmux.1)

```sh
(
  set -eu
  set -- ghostty/config.ghostty helix/config.toml helix/languages.toml tmux/tmux.conf
  for file in "$@"; do
    if [ ! -f "$config_repo/$file" ]; then
      printf 'Missing config in checkout: %s\n' "$config_repo/$file" >&2
      exit 1
    fi
  done

  mkdir -p "$config_root/ghostty" "$config_root/helix" "$config_root/tmux"
  backup_dir="$(mktemp -d "$config_root/configs-backup.XXXXXX")"
  printf 'Backups: %s\n' "$backup_dir"

  backup_config() {
    config_file="$1"
    backup_file="$backup_dir/$2"
    if [ -f "$config_file" ] || [ -L "$config_file" ]; then
      mkdir -p "$(dirname "$backup_file")"
      mv "$config_file" "$backup_file"
    elif [ -e "$config_file" ]; then
      printf 'Expected a file: %s\n' "$config_file" >&2
      return 1
    fi
  }

  for file in "$@" ghostty/config; do
    backup_config "$config_root/$file" "$file"
  done
  backup_config "$HOME/.tmux.conf" "home/.tmux.conf"

  if [ "$(uname -s)" = Darwin ]; then
    macos_ghostty="$HOME/Library/Application Support/com.mitchellh.ghostty"
    backup_config "$macos_ghostty/config.ghostty" "macos/ghostty/config.ghostty"
    backup_config "$macos_ghostty/config" "macos/ghostty/config"
  fi
)
```

## Copy the files

Copies work independently of the checkout. Rerun the backup and copy commands to pick up repo updates.

```sh
cp -i "$config_repo/ghostty/config.ghostty" "$config_root/ghostty/config.ghostty"
cp -i "$config_repo/helix/config.toml" "$config_root/helix/config.toml"
cp -i "$config_repo/helix/languages.toml" "$config_root/helix/languages.toml"
cp -i "$config_repo/tmux/tmux.conf" "$config_root/tmux/tmux.conf"
```

## Symlink the files

Edits and repo updates are visible through the links. Keep the checkout at the same path or recreate the links after moving it.

```sh
ln -s "$config_repo/ghostty/config.ghostty" "$config_root/ghostty/config.ghostty"
ln -s "$config_repo/helix/config.toml" "$config_root/helix/config.toml"
ln -s "$config_repo/helix/languages.toml" "$config_root/helix/languages.toml"
ln -s "$config_repo/tmux/tmux.conf" "$config_root/tmux/tmux.conf"
```

## Set up LESS highlighting in Helix

After either installation method, leave the full `languages.toml` in place. The top-level `use-grammars = { only = ["less"] }` limits fetching and building to the pinned LESS grammar. [Helix grammar selection](https://docs.helix-editor.com/languages.html#choosing-grammars)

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
