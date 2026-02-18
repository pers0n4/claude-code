# Repro: `--plugin-dir` only loads the last directory

Minimal reproduction for the bug where `claude --plugin-dir A --plugin-dir B` only loads the plugin from the last directory (`B`), silently ignoring all earlier directories.

## Structure

```
plugin-dir-multi-load/
├── README.md
├── run-test.sh              # Automated test script
├── plugin-alpha/
│   ├── .claude-plugin/
│   │   └── plugin.json
│   └── hooks/
│       ├── hooks.json
│       └── session-start.mjs   # Writes /tmp/.../alpha-loaded.txt
└── plugin-beta/
    ├── .claude-plugin/
    │   └── plugin.json
    └── hooks/
        ├── hooks.json
        └── session-start.mjs   # Writes /tmp/.../beta-loaded.txt
```

## How it works

Each plugin has a `SessionStart` hook that writes a unique marker file to `/tmp/plugin-dir-repro-results/`. By checking which marker files exist after running Claude with multiple `--plugin-dir` flags, we can determine which plugins were actually loaded.

## Quick start

```bash
bash run-test.sh
```

## Expected vs actual results

| Command | Expected alpha | Expected beta | Actual alpha | Actual beta |
|---------|:-:|:-:|:-:|:-:|
| `--plugin-dir alpha` | Yes | - | Yes | - |
| `--plugin-dir beta` | - | Yes | - | Yes |
| `--plugin-dir alpha --plugin-dir beta` | Yes | Yes | **No** | Yes |
| `--plugin-dir beta --plugin-dir alpha` | Yes | Yes | Yes | **No** |
| `--plugin-dir alpha beta` | Yes | Yes | **No** | Yes |

## Environment

- Claude Code 2.1.45
- macOS 15.4 (Darwin 25.3.0, arm64)
- Homebrew installation
