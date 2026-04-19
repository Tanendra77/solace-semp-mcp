---
name: Solace SEMP MCP Usage
description: This skill should be used when the user asks to "check broker health", "list queues", "inspect a queue", "find backlogged queues", "find idle consumers", "monitor clients", "check client connections", "create a queue", "delete a queue", "purge messages", "disconnect a client", "manage ACL profiles", "manage client usernames", "manage client profiles", "investigate message lag", "check redundancy status", "check HA health", "use the Solace MCP tools", or "run a SEMP request". This skill is also applicable whenever the user references a broker, VPN, queue, client, ACL profile, or client username in the context of Solace PubSub+.
---

# Solace SEMP MCP Usage

This skill governs how to use the Solace PubSub+ SEMP MCP tools correctly, safely, and efficiently. These tools expose Solace broker management over MCP — covering monitoring, queue management, client inspection, ACL configuration, and diagnostics.

---

## Golden Rules

These rules apply to every interaction with the MCP tools:

1. **Always call `list_brokers` first** — never guess a broker name. Broker names are case-sensitive and registry-exact. If `list_brokers` returns an empty list, prompt the user to add a broker via `add_broker` and note that in-memory registrations are lost on restart — use `brokers.json` or `SEMP_BROKER_*` env vars for persistence.
2. **Never pass `confirm: true` without showing the user the dry-run output first** — let the user read and approve the planned action.
3. **Never expose credentials** — tool responses and logs strip credentials automatically; never echo passwords back to users in explanatory text.
4. **Prefer specific tools over `semp_request`** — only fall back to the passthrough when no dedicated tool exists.
5. **Diagnose before acting** — use read-only and diagnostic tools to understand state before issuing writes or deletes.

---

## Tool Groups at a Glance

| Group | Tools | Safe to call freely? |
|---|---|---|
| Broker | `list_brokers`, `add_broker`, `remove_broker`, `get_broker_version`, `describe_broker` | All except `remove_broker` |
| Monitor | `get_broker_health`, `get_broker_stats`, `get_redundancy_status`, `get_config_sync_status`, `list_vpns`, `get_vpn_stats` | Yes — all read-only |
| Queues | `list_queues`, `get_queue_stats`, `list_queue_subscriptions`, `list_queue_consumers`, `list_queue_messages`, `get_queue_config`, `create_queue`, `update_queue_config`, `delete_queue`, `clear_queue`, `purge_queue` | Read ops yes; write/delete require confirmation |
| Clients | `list_clients`, `get_client_details`, `list_client_subscriptions`, `list_client_connections`, `disconnect_client`, `clear_client_stats` | Read ops yes; `disconnect_client` requires confirmation |
| ACL & Access | `list_acl_profiles`, `get_acl_profile`, `create_acl_profile`, `update_acl_profile`, `delete_acl_profile`, `list_client_usernames`, `get_client_username`, `create_client_username`, `update_client_username`, `delete_client_username`, `list_client_profiles`, `get_client_profile`, `create_client_profile`, `update_client_profile`, `delete_client_profile` | Read ops yes; write/delete require confirmation |
| Diagnostics | `find_backlogged_queues`, `find_idle_consumers`, `detect_message_lag` | Yes — all read-only |
| Passthrough | `semp_request` | Carefully; last resort only |

For complete parameter details, see **`references/tool-catalog.md`**.

---

## The Dry-Run / Confirm System

All write (`POST`/`PATCH`/`PUT`) and delete (`DELETE`) operations are **dry-run by default**.

### Write operations (create / update)

Before calling any create or update tool, show the user a **proposed end-state** — what the full resulting configuration object will look like after the operation. This lets them catch mistakes (wrong owner, wrong spool size, wrong access type) before anything changes on the broker.

**Pattern:**
1. Build the full config object from the user's instructions
2. Display it as formatted JSON with a label like `Proposed configuration:`
3. Ask: `"Does this look right? I'll create/update this on broker X once you confirm."`
4. After the user says yes: call the tool with `confirm: true` → tool returns `[EXECUTED]`

**Example — user says "create a queue called payments.inbound, owned by user alice, 2 GB spool":**

```
Proposed configuration:
{
  "queueName": "payments.inbound",
  "owner": "alice",
  "accessType": "exclusive",
  "maxMsgSpoolUsage": 2000,
  "ingressEnabled": true,
  "egressEnabled": true
}

Does this look right? I'll create this queue on broker "prod" (Production) once you confirm.
```

Then wait for the user to say yes before proceeding.

### Delete operations

DELETE operations are irreversible. The required sequence is:

1. Call the tool with `confirm: false` → get the `[DRY RUN]` output (includes ⚠️ warning)
2. Show the full `[DRY RUN]` output verbatim — do not summarise it
3. Ask explicitly: `"Are you sure you want to proceed? This cannot be undone. Reply 'yes' to confirm."`
4. Wait for the user's explicit confirmation — a vague "ok" or "sure" counts, but do not proceed on silence or ambiguity
5. Only then call with `confirm: true` → `[EXECUTED]`

**Never skip this flow.** Even if the user says "just do it" or "yes delete it", always show the dry-run and ask once more for irreversible operations — it is the safety net and the change record.

---

## Standard Workflows

### Health Triage

When the user asks about broker health or something "seems wrong":

```
1. list_brokers                     → confirm broker name
2. get_broker_health {broker}       → uptime, memory, client count, rates
3. list_vpns {broker}               → see which VPNs are active
4. get_vpn_stats {broker, vpn}      → per-VPN message throughput and client count
5. get_redundancy_status {broker}   → HA role and standby connection (if HA setup)
```

### Queue Investigation

When the user asks about a specific queue or queue problems:

```
1. list_brokers                                        → confirm broker name
2. list_queues {broker, vpn}                           → enumerate queues (paginate if needed)
3. get_queue_stats {broker, vpn, queue}                → backlog, bind count, spool usage
4. list_queue_consumers {broker, vpn, queue}           → active consumer flows
5. list_queue_messages {broker, vpn, queue}            → peek at spooled messages (up to 100)
```

### Performance Triage (Proactive)

When the user wants to spot problems across the whole VPN:

```
1. find_backlogged_queues {broker, vpn, threshold=80}  → queues near spool limit
2. detect_message_lag {broker, vpn}                    → HIGH/MEDIUM/LOW severity buckets
3. find_idle_consumers {broker, vpn}                   → consumers bound but not draining
```

These three tools each scan up to 500 queues. If the VPN has more, suggest using `semp_request` with pagination.

### Creating or Modifying a Queue

```
1. get_queue_config {broker, vpn, queue}    → inspect current config (if exists)
2. Build proposed config JSON, show to user → "Does this look right?"
3. Wait for user confirmation
4. create_queue / update_queue_config (confirm: false) → show [DRY RUN]
5. Ask once more for deletes; for creates/updates, confirm: true → [EXECUTED]
```

### Client Debugging

When investigating why a client is misbehaving:

```
1. list_clients {broker, vpn}                              → enumerate active clients
2. get_client_details {broker, vpn, clientName}            → subscriptions, stats, flags
3. list_client_subscriptions {broker, vpn, clientName}     → what topics it listens to
4. list_client_connections {broker, vpn, username}         → all connections for a user
```

To disconnect: dry-run first, show user, then `disconnect_client {confirm: true}`.

---

## Pagination

Paginated tools (`list_queues`, `list_vpns`, `list_clients`, `list_client_subscriptions`, `list_client_connections`, `list_queue_subscriptions`, `list_acl_profiles`, `list_client_profiles`, `list_client_usernames`) include a cursor hint at the end of the response:

```
More results available. Use cursor="<value>" for the next page.
```

Pass this cursor value in the next call. Default `limit` is usually `50`; max is `500` for most tools.

---

## Using `semp_request` (Passthrough)

Use only when no dedicated tool covers the operation. The mode is controlled by `SEMP_PASSTHROUGH_MODE`:

- `disabled` — tool not available
- `monitor_only` — GET requests, monitor API only
- `advanced` (default) — full access

Correct call structure:
```
semp_request {
  broker: "<name>",
  api: "monitor" | "config",
  method: "GET" | "POST" | "PATCH" | "PUT" | "DELETE",
  path: "/msgVpns/<vpn>/...",
  body: { ... }   // for writes only
}
```

Use `api: "monitor"` for runtime state; `api: "config"` for persistent resource creation/modification.

GET responses include `meta.paging.nextPageUri` when more pages exist — extract the cursor from the URL's `cursor=` query param.

---

## Renaming Is Not Supported

Solace does **not** support renaming any object after it is created. The following names are permanent once set:

- Queue names
- VPN names
- Client username names
- Client profile names
- ACL profile names
- Topic subscription strings

**What CAN be changed** via update operations are *properties* of those objects — for example:
- Queue: `maxMsgSpoolUsage`, `owner`, `accessType`, `ingressEnabled`, `egressEnabled`, `maxMsgSize`
- Client username: `enabled`, `aclProfileName`, `clientProfileName`, `password`
- Client profile: rate limits, connection limits, subscription limits
- ACL profile: publish/subscribe topic exceptions

**If the user asks to "rename" something**, explain that renaming is not supported and offer the alternative:

1. Create a new object with the desired name and the same configuration as the old one
2. Migrate subscriptions, producers, and consumers to the new object
3. Delete the old object once traffic has moved over (dry-run + user confirmation required)

Always make this trade-off explicit — especially the migration step — before offering to proceed.

---

## What Not to Do

- **Do not call `confirm: true` speculatively** — always show the `[DRY RUN]` output and wait for explicit user confirmation
- **Do not skip the end-state preview for creates/updates** — show the full proposed config JSON before calling the tool
- **Do not chain multiple destructive ops without separate user confirmation per step** — each `delete_queue`, `purge_queue`, or `disconnect_client` needs its own explicit "yes"
- **Do not use `semp_request` to bypass the dry-run system** — WRITE/DELETE passthrough calls execute immediately
- **Do not guess broker names** — always call `list_brokers` first
- **Do not ignore `⚠️` warnings on DELETE dry-runs** — surface them verbatim to the user
- **Do not call `purge_queue` on production queues without explicit user instruction** — data loss is permanent
- **Do not call `delete_queue` when `clear_queue` (drain) was intended** — clarify with the user first
- **Do not attempt to rename any Solace object** — explain the limitation and offer the create-migrate-delete alternative

---

## API Selection Reference

| Situation | Use `api:` |
|---|---|
| Checking runtime state (clients, stats, current queue depth) | `monitor` |
| Creating/updating/deleting persistent resources (queues, ACLs, client usernames) | `config` |
| Not sure | Default to `monitor` for reads; `config` for writes |

---

## Additional Resources

- **`references/tool-catalog.md`** — Full parameter reference for every tool, organized by group
