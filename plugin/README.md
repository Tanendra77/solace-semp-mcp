# solace-semp-mcp — Claude Code Plugin

A Claude Code plugin that gives Claude guided, safe workflows for managing **Solace PubSub+ brokers** via the [solace-semp-mcp](https://github.com/Tanendra77/solace-semp-mcp) MCP server.

## What it does

Installs a skill that teaches Claude how to:

- **Monitor brokers** — health checks, VPN stats, redundancy status, config sync
- **Manage queues** — list, inspect, create, update, delete, purge (with dry-run previews)
- **Debug clients** — list connections, subscriptions, disconnect misbehaving clients
- **Configure access** — ACL profiles, client profiles, client usernames
- **Triage problems** — find backlogged queues, idle consumers, message lag (HIGH/MEDIUM/LOW)
- **Use `semp_request`** — raw SEMP passthrough as a last resort

### Safety built in

- **End-state preview**: before any create/update, Claude shows you the full proposed config JSON and asks for confirmation
- **Dry-run by default**: all write and delete operations show a `[DRY RUN]` plan before executing
- **Explicit delete confirmation**: Claude asks `"Are you sure?"` and waits for a clear yes before any irreversible operation
- **No rename support awareness**: Claude knows Solace objects can't be renamed and offers the create-migrate-delete alternative

## Prerequisites

1. The [solace-semp-mcp](https://github.com/Tanendra77/solace-semp-mcp) server running and connected to your Claude Code client
2. Claude Code CLI installed

## Installation

### Option A — npm (recommended)

```bash
npm install -g @tanendra77/solace-semp-mcp-plugin
cc --plugin-dir "$(solace-semp-mcp-plugin)"
```

To load it permanently in `~/.claude/settings.json`:

```json
{
  "plugins": [{ "path": "<output of: solace-semp-mcp-plugin>" }]
}
```

### Option B — curl (no npm, no git)

```bash
curl -fsSL https://raw.githubusercontent.com/Tanendra77/solace-semp-mcp/main/install-plugin.sh | bash
cc --plugin-dir ~/.claude-plugins/solace-semp-mcp
```

### Option C — Clone and use locally

```bash
git clone https://github.com/Tanendra77/solace-semp-mcp.git
cc --plugin-dir solace-semp-mcp/plugin
```

## Usage

Once installed, the skill activates automatically when you ask Claude anything Solace-related:

- `"Check if my broker is healthy"`
- `"Find queues that are filling up"`
- `"Create a queue called payments.inbound owned by user alice with 2 GB spool"`
- `"Delete the dead-letter queue on VPN prod"`
- `"Which clients are connected to the messaging VPN?"`
- `"Show me message lag across all queues"`

## Plugin structure

```
plugin/
├── .claude-plugin/
│   └── plugin.json                          # Plugin manifest
├── bin/
│   └── solace-semp-mcp-plugin.js            # CLI: prints install path for --plugin-dir
├── package.json                             # npm package definition
├── skills/
│   └── solace-semp-usage/
│       ├── SKILL.md                         # Core skill (workflows, safety rules)
│       └── references/
│           └── tool-catalog.md              # Full parameter reference for all 40+ tools
└── README.md
```

## Author

**Tanendra77** · [github.com/Tanendra77](https://github.com/Tanendra77)

## License

MIT
