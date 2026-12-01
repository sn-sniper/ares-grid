# Ares Grid

A red-on-black neon theme for Claude Code, inspired by the look of *Tron: Ares*.
One red (`#F00`) for every accent, cyan for your own messages and the model,
and a small red identity disc in place of the welcome mascot.

![Ares Grid preview](docs/preview.png)

It comes in three parts. Use any of them on their own.

| Part | What it does |
|---|---|
| `themes/ares-grid.json` | Claude Code color theme (`/theme`) |
| `ares-grid-disc` plugin | Welcome screen disc: red outer circle, gray inner circle, red dot |
| `ghostty/` | Optional [Ghostty](https://ghostty.org) shaders: animated red grid floor, cursor light trail, launch scan beam |

## Install

### 1. Color theme

```sh
mkdir -p ~/.claude/themes && curl -fsSL https://raw.githubusercontent.com/sn-sniper/ares-grid/main/themes/ares-grid.json -o ~/.claude/themes/ares-grid.json
```

Restart Claude Code, then pick **Ares Grid** with `/theme`.

### 2. Welcome disc

In Claude Code:

```text
/plugin marketplace add sn-sniper/ares-grid
/plugin install ares-grid-disc@ares-grid
```

Start a new session to see it.

### 3. Ghostty shaders (optional)

Needs Ghostty 1.2 or newer. Run from a clone of this repo:

```sh
mkdir -p ~/.config/ghostty/shaders
cp ghostty/shaders/*.glsl ~/.config/ghostty/shaders/
cat >> ~/.config/ghostty/config <<CONF
custom-shader = $HOME/.config/ghostty/shaders/light-cycle-cursor.glsl
custom-shader = $HOME/.config/ghostty/shaders/ares-grid.glsl
custom-shader-animation = true
CONF
```

Reload Ghostty with `Ctrl+Shift+,` (`Cmd+Shift+,` on macOS). The grid only
draws in empty space, so text is never covered or blurred. The shaders apply to
every Ghostty window; remove the three lines to turn them off.

## Notes

- Theme colors only change what Claude Code's theme tokens allow; borders,
  fonts and layout stay as they are.
- *Tron* is a trademark of Disney. This is an unofficial fan theme with no
  affiliation.

## License

MIT
