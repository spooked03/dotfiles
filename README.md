# Dotfiles (chezmoi)

Personal Linux/Niri dotfiles managed with [chezmoi](https://www.chezmoi.io/).

## Theming (`0x96f` + Noctalia)

The desktop uses the custom **`0x96f`** dark palette defined in
`private_dot_config/noctalia/palettes/0x96f.json` (`~/.config/noctalia/palettes/0x96f.json`).

### Noctalia-templated apps
Configured in `dot_local/private_state/private_noctalia/settings.toml.tmpl` (`[theme.templates]`):
- **Built-in templates**: `btop`, `luciole`
- **Community templates**: `antigravity`, `claude-code`, `codex`, `fzf`, `lsd`, `micro`, `opencode`, `vicinae`, `yazi`

App configs that explicitly reference the generated `noctalia` theme:
- **btop**: `~/.config/btop/btop.conf` (`color_theme = "noctalia"`)
- **fzf (Fish)**: `~/.config/fish/config.fish` (sources `~/.config/fzf/themes/noctalia.fish`)
- **Micro**: `~/.config/micro/settings.json` (`"colorscheme": "noctalia"`)
- **Vicinae**: `~/.config/vicinae/settings.json` (`theme.dark.name = "noctalia"`)

### Directly themed with `0x96f` (outside Noctalia templates)
- **Kitty**: `~/.config/kitty/kitty.conf` includes `themes/0x96f.conf`
- **VS Code**: `~/.config/Code/User/settings.json` (`"workbench.colorTheme": "0x96f"`)
- **Zed**: `~/.config/zed/settings.json` (`"dark": "0x96f Theme"`)

### Noctalia config split
- `~/.config/noctalia/config.toml` holds static base settings (polkit, DDC/CI brightness, bar start layout, active-window sizing).
- `~/.local/state/noctalia/settings.toml` holds UI-managed state (theme, templates, idle, wallpaper, capsule groups).

## Machine-local template data

Create `~/.config/chezmoi/chezmoi.toml` (ignored by chezmoi, `0600`) on each machine for private/local values:

```toml
[data]
noctaliaLocation = "City, Country"
```

## Externals

Third-party agent skills (`~/.agents/skills/*`) and `mpv` `uosc` are pulled via `.chezmoiexternal.toml` (168h refresh). To force an update:

```sh
chezmoi apply --refresh-externals
```
