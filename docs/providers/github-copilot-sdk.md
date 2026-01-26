---
summary: "Integrate GitHub Copilot SDK for agentic workflows and tool execution"
read_when:
  - You want to use Copilot SDK agentic capabilities in Clawdbot
  - You need custom tool execution with Copilot
  - You want programmatic Copilot agent integration
---

# GitHub Copilot SDK Integration

Clawdbot integrates with the **GitHub Copilot SDK** (`@github/copilot-sdk`) for advanced agentic workflows, custom tool execution, and programmatic AI agent capabilities beyond the standard model provider API.

## What is the Copilot SDK?

The GitHub Copilot SDK is a multi-platform SDK that embeds Copilot's agentic runtime into your applications. It provides:

- **Agentic Workflows** - Plan and execute multi-step tasks
- **Custom Tools** - Define domain-specific functions Copilot can invoke
- **File Operations** - Automate file editing and project scaffolding
- **Command Execution** - Run commands in controlled environments
- **Multi-turn Conversations** - Persistent, context-aware sessions
- **Streaming Responses** - Real-time updates for interactive UIs

## Installation

The Copilot SDK is optional. Install it to enable advanced features:

```bash
npm install @github/copilot-sdk
```

Or with the Clawdbot repo:

```bash
pnpm add @github/copilot-sdk
```

## Use Cases in Clawdbot

### 1. Enhanced Agent Mode

Use Copilot SDK for more sophisticated agent interactions:

```bash
# Standard agent (uses Pi agent)
clawdbot agent --message "Help me refactor this code"

# With Copilot SDK (future enhancement)
clawdbot agent --message "Help me refactor this code" --engine copilot-sdk
```

### 2. Custom Tool Integration

The SDK allows Clawdbot to leverage Copilot's tool calling while maintaining access to Clawdbot's existing tools (bash, browser, channels, etc.).

### 3. Agentic Workflows

Multi-step autonomous tasks:
- Code refactoring across multiple files
- Project scaffolding and generation
- DevOps automation sequences
- Complex research and synthesis

### 4. PowerShell Integration

Perfect for Windows users - Copilot SDK can execute PowerShell commands and scripts:

```powershell
# Ask Copilot to help with Windows admin tasks
clawdbot agent --message "Set up a scheduled task to backup my config" --engine copilot-sdk
```

## Architecture

### Copilot SDK vs Copilot Provider

Clawdbot has two ways to use GitHub Copilot:

| Feature | Copilot Provider | Copilot SDK |
|---------|-----------------|-------------|
| **Purpose** | Model provider for chat | Agentic runtime |
| **API** | OpenAI-compatible responses | Copilot SDK API |
| **Capabilities** | Chat completions | Tools, planning, file ops |
| **Auth** | GitHub token | GitHub token |
| **Streaming** | Yes | Yes |
| **Tool Calling** | Via Pi agent | Native SDK tools |
| **Use Case** | Chat responses | Complex workflows |

**When to use each:**
- **Copilot Provider** - Fast chat responses, standard Q&A, model failover
- **Copilot SDK** - Multi-step tasks, file operations, complex automation

### Integration Points

```
┌─────────────────────────────────────────┐
│   User Request                          │
│   "Refactor this file to use TypeScript"│
└────────────────┬────────────────────────┘
                 │
                 ▼
         ┌───────────────────┐
         │  Clawdbot Agent   │
         │   (Orchestrator)  │
         └────────┬──────────┘
                  │
      ┌───────────┴───────────┐
      ▼                       ▼
┌─────────────┐       ┌──────────────────┐
│ Pi Agent    │       │ Copilot SDK      │
│ (Standard)  │       │ (Enhanced)       │
└─────────────┘       └────────┬─────────┘
                               │
                    ┌──────────┴──────────┐
                    ▼                     ▼
            ┌───────────────┐     ┌──────────────┐
            │ SDK Tools     │     │ Clawdbot     │
            │ (File, Cmd)   │     │ Tools        │
            └───────────────┘     └──────────────┘
```

## Configuration

### Enable Copilot SDK

In `~/.clawd/config.json`:

```json5
{
  agents: {
    defaults: {
      // Use Copilot SDK engine
      engine: "copilot-sdk",
      
      // Or select per-agent
      model: {
        primary: "github-copilot/gpt-4o"
      }
    },
    
    // Agent-specific SDK config
    copilotSdk: {
      enabled: true,
      defaultModel: "gpt-4o",
      temperature: 0.7,
      maxTokens: 4096,
      
      // Custom tools (beyond Clawdbot's built-in tools)
      customTools: [
        {
          name: "deploy_app",
          description: "Deploy application to production",
          // Tool schema and implementation
        }
      ]
    }
  }
}
```

### Authentication

Uses the same GitHub authentication as the Copilot provider:

```bash
clawdbot models auth login-github-copilot
```

Or set environment variable:

```bash
export GITHUB_COPILOT_ACCESS_TOKEN="your-token"
```

## Examples

### Multi-File Refactoring

```typescript
// Example: Using Copilot SDK for project-wide refactoring
import { CopilotClient } from "@github/copilot-sdk";

const client = new CopilotClient();
await client.start();

const session = await client.createSession({
  model: "gpt-4o",
  customInstructions: "You are an expert TypeScript developer"
});

await session.send({
  prompt: "Refactor all .js files in src/ to TypeScript with proper types",
  tools: [
    // Clawdbot's file system tools
    clawdbotTools.readFile,
    clawdbotTools.writeFile,
    clawdbotTools.listDirectory,
  ]
});

// SDK handles the multi-step process:
// 1. Discover files
// 2. Read each file
// 3. Convert to TypeScript
// 4. Write back with .ts extension
```

### PowerShell Automation

```typescript
// Example: Windows admin automation
const session = await client.createSession({
  model: "gpt-4.1",
  customInstructions: "You are a Windows PowerShell expert"
});

await session.send({
  prompt: "Create a scheduled task to backup my Clawdbot config daily",
  tools: [
    clawdbotTools.executePowerShell,
    clawdbotTools.readConfig,
  ]
});

// SDK generates and executes PowerShell script:
// 1. Read current config location
// 2. Generate New-ScheduledTask cmdlets
// 3. Execute with proper escaping
// 4. Verify task was created
```

### Custom Tool Definition

```typescript
// Define custom tools for Copilot SDK
const deployTool = {
  name: "deploy_to_production",
  description: "Deploy the application to production environment",
  parameters: {
    type: "object",
    properties: {
      environment: {
        type: "string",
        description: "Target environment (staging, production)",
      },
      version: {
        type: "string",
        description: "Version to deploy",
      }
    },
    required: ["environment", "version"]
  },
  handler: async (args) => {
    // Your deployment logic
    const result = await deployApp(args.environment, args.version);
    return `Deployed ${args.version} to ${args.environment}: ${result}`;
  }
};

await session.registerTool(deployTool);
```

## Tool Mapping

Clawdbot's existing tools can be mapped to Copilot SDK format:

```typescript
// Clawdbot tool
const bashTool = {
  name: "bash",
  description: "Execute bash commands",
  execute: async (args) => {
    return executeBashCommand(args.command);
  }
};

// Map to Copilot SDK format
const copilotSdkTool = mapClawdbotToolToCopilotSdk(bashTool);

// Now usable in Copilot SDK session
await session.registerTool(copilotSdkTool);
```

## Limitations

- **Technical Preview** - The SDK is in preview; APIs may change
- **Requires Copilot Subscription** - Needs active GitHub Copilot access
- **Node.js Only** - Currently TypeScript/JavaScript only (Python, Go, .NET coming)
- **Safety Boundaries** - Tool execution requires permission policies

## Comparison with Alternatives

### vs. GitHub Copilot CLI (`gh copilot`)

| Feature | Copilot CLI | Copilot SDK |
|---------|-------------|-------------|
| **Type** | Command-line tool | Programmable SDK |
| **Use Case** | Interactive suggestions | Embedded agents |
| **Integration** | Shell aliases | TypeScript code |
| **Workflow** | One-shot commands | Multi-step automation |

**Use both:**
- CLI for interactive shell help
- SDK for programmatic agent workflows

### vs. Anthropic/OpenAI Direct APIs

| Feature | Copilot SDK | Anthropic/OpenAI |
|---------|-------------|------------------|
| **Agentic Loop** | Built-in | Manual implementation |
| **Tool Calling** | Native | Function calling |
| **File Operations** | Built-in | Manual |
| **Command Execution** | Built-in | Manual |
| **GitHub Integration** | Seamless | Separate |

**Copilot SDK advantages:**
- Less boilerplate for agentic workflows
- GitHub-native authentication
- Built-in safety guardrails

## Resources

- GitHub Copilot SDK: https://github.com/github/copilot-sdk
- SDK Documentation: https://github.com/github/copilot-sdk#readme
- Examples: https://github.com/github/copilot-sdk/tree/main/examples
- Changelog: https://github.blog/changelog/2026-01-14-copilot-sdk-in-technical-preview/

## Future Enhancements

Planned integrations:

- [ ] Agent engine selection (`--engine copilot-sdk`)
- [ ] Automatic tool mapping from Clawdbot → SDK format
- [ ] PowerShell-specific tool library
- [ ] Windows admin automation templates
- [ ] Multi-file editing workflows
- [ ] Project scaffolding commands
- [ ] SDK session management in Gateway
- [ ] Streaming progress in CLI

## See Also

- [GitHub Copilot Provider](/providers/github-copilot) - Model provider setup
- [GitHub Copilot CLI Skill](/skills/github-copilot-cli) - CLI tool integration
- [Windows PowerShell Guide](/platforms/windows-powershell) - PowerShell setup
- [Tools](/concepts/tools) - Clawdbot's tool system
