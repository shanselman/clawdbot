---
name: github-copilot-cli
description: Use GitHub Copilot CLI for command suggestions and explanations.
homepage: https://github.com/github/gh-copilot
metadata: {"clawdbot":{"emoji":"🤖","requires":{"bins":["gh"]},"install":[{"id":"brew","kind":"brew","formula":"gh","bins":["gh"],"label":"Install GitHub CLI (brew)"},{"id":"winget","kind":"winget","package":"GitHub.cli","bins":["gh.exe"],"label":"Install GitHub CLI (winget)"},{"id":"scoop","kind":"scoop","package":"gh","bins":["gh.exe"],"label":"Install GitHub CLI (scoop)"}]}}
---

# GitHub Copilot CLI

Use the GitHub Copilot CLI extension (`gh copilot`) to get command suggestions, explain commands, and improve shell productivity.

## Setup

### Install GitHub CLI
- **macOS**: `brew install gh`
- **Windows**: `winget install GitHub.cli` or `scoop install gh`
- **Linux**: https://github.com/cli/cli/blob/trunk/docs/install_linux.md

### Install Copilot Extension
```bash
gh extension install github/gh-copilot
```

### Authenticate
```bash
gh auth login
```

## Common Commands

### Get command suggestions
Ask Copilot to suggest a command:
```bash
gh copilot suggest "find all TypeScript files modified in the last week"
```

### Explain a command
Get an explanation for a complex command:
```bash
gh copilot explain "find . -name '*.ts' -mtime -7 -type f"
```

### Interactive mode
Start an interactive Copilot session:
```bash
gh copilot
```

## PowerShell Integration

For Windows PowerShell 7+, you can create convenient aliases:

```powershell
# Add to $PROFILE
function ghcs { gh copilot suggest $args }
function ghce { gh copilot explain $args }

# Usage
ghcs "list all docker containers including stopped ones"
ghce "docker ps -a --filter 'status=exited'"
```

## Examples

### Shell command suggestions
```bash
# Ask for git commands
gh copilot suggest "show git commits from last month with stats"

# Ask for file operations
gh copilot suggest "recursively change file permissions"

# Ask for network commands
gh copilot suggest "find which process is using port 8080"
```

### Command explanations
```bash
# Explain a docker command
gh copilot explain "docker run -d -p 80:80 nginx"

# Explain a git command
gh copilot explain "git rebase -i HEAD~3"

# Explain a complex pipeline
gh copilot explain "find . -name '*.log' | xargs grep -i error | sort | uniq -c"
```

## Integration with Clawdbot

When asked for shell commands or explanations, use `gh copilot` to:
1. Generate accurate command suggestions
2. Explain complex commands before executing them
3. Provide multiple options for the user to choose from

The Copilot CLI is especially useful for:
- Translating natural language to shell commands
- Cross-platform command suggestions (bash, PowerShell, cmd)
- Understanding complex one-liners
- Learning new CLI tools

## Notes

- Requires GitHub account with Copilot access
- Works in bash, zsh, PowerShell, fish, and cmd
- Suggestions are context-aware based on your OS
- Can be combined with other skills for enhanced capabilities
