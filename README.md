# zit
 
A small version control tool written from scratch in [Zig](https://ziglang.org). It works like Git, but with only the core features.

I'm building zit to learn how version control works on the inside.
 
> **Status:** In early development and the version control commands are still being built, Don't rely on zit as the only copy of anything you care about.

## Build

*Prerequisite*: [Zig](https://ziglang.org/download/), at or above the minimum version in `build.zig.zon`.
 
```sh
zig build
```
 
The program is created at `zig-out/bin/zit`.

## Usage
 
```sh
zit [flag or command]
```
 
### Flags
 
| Flag | What it does |
|---|---|
| `-h`, `--help` | Show help |
| `-v`, `--version` | Show the version |

### Commands
 
| Command | What it does |
|---|---|
| `zit init` | Create a repository in the current folder |
| `zit add <paths>` | Stage files for the next commit |
| `zit status` | Show staged, unstaged and untracked changes |
| `zit commit -m <message>` | Save the staged files as a commit |
| `zit log` | Show the commit history, newest first |
| `zit branch [name]` | List branches, or create one |
| `zit switch <name>` | Switch to another branch |
| `zit revert-to <commit>` | Restore an old commit's files as a new commit |

## License
 
Copyright (C) 2026 The zit contributors
 
zit is free software under the [GNU General Public License](LICENSE), version 3 or any later version.
 
- You can use, study, change and share it, including commercially.
- If you distribute zit or a modified version, you must provide the source code under the same license.
- It comes with no warranty.
