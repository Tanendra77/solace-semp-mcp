# Solace SEMP MCP — Full Tool Catalog

Complete parameter reference for all registered MCP tools, organized by group.

---

## Broker Tools

### `list_brokers`
List all registered brokers (name, label, URL — credentials never included).

_Parameters: none_

### `add_broker`
Register a broker in-memory (lost on server restart; use `brokers.json` or env vars for persistence).

| Parameter | Type | Required | Notes |
|---|---|---|---|
| `name` | string | yes | Unique registry key |
| `label` | string | yes | Human-readable display name |
| `url` | string | yes | `http://` or `https://` only |
| `username` | string | yes | SEMP admin username |
| `password` | string | yes | SEMP admin password |

### `remove_broker`
Remove a broker from the in-memory registry.

| Parameter | Type | Default | Notes |
|---|---|---|---|
| `name` | string | — | Required |
| `confirm` | boolean | `false` | Dry-run unless `true` |

### `get_broker_version`
Return PubSub+ software version, SEMP version, and uptime.

| Parameter | Type | Required |
|---|---|---|
| `broker` | string | yes |

### `describe_broker`
High-level summary: VPNs, client counts, queue counts, message rates. Best starting point.

| Parameter | Type | Required |
|---|---|---|
| `broker` | string | yes |

---

## Monitor Tools

### `get_broker_health`
Uptime, memory, client count, message rates. Use to check if the broker is healthy.

| Parameter | Type | Required |
|---|---|---|
| `broker` | string | yes |

### `get_broker_stats`
Raw stats from the `/about` SEMP endpoint.

| Parameter | Type | Required |
|---|---|---|
| `broker` | string | yes |

### `get_redundancy_status`
HA role (primary/backup), standby connection, replication state.

| Parameter | Type | Required |
|---|---|---|
| `broker` | string | yes |

### `get_config_sync_status`
Config sync status between HA peers.

| Parameter | Type | Required |
|---|---|---|
| `broker` | string | yes |

### `list_vpns`
List message VPNs on the broker. Paginated.

| Parameter | Type | Default | Notes |
|---|---|---|---|
| `broker` | string | — | Required |
| `limit` | integer | 50 | 1–500 |
| `cursor` | string | — | Optional; from previous page |

### `get_vpn_stats`
Detailed stats for a specific VPN.

| Parameter | Type | Required |
|---|---|---|
| `broker` | string | yes |
| `vpn` | string | yes |

---

## Queue Tools

### `list_queues`
List queues on a VPN. Paginated.

| Parameter | Type | Default |
|---|---|---|
| `broker` | string | — |
| `vpn` | string | — |
| `limit` | integer | 50 (1–500) |
| `cursor` | string | — |

### `get_queue_stats`
Runtime stats for a queue: depth, bind count, spool usage, msg rates.

| Parameter | Type | Required |
|---|---|---|
| `broker` | string | yes |
| `vpn` | string | yes |
| `queue` | string | yes |

### `list_queue_subscriptions`
Topic subscriptions attached to a queue. Paginated.

| Parameter | Type | Default |
|---|---|---|
| `broker` | string | — |
| `vpn` | string | — |
| `queue` | string | — |
| `limit` | integer | 50 |
| `cursor` | string | — |

### `list_queue_consumers`
Active consumer flows (txFlows) bound to a queue.

| Parameter | Type | Required |
|---|---|---|
| `broker` | string | yes |
| `vpn` | string | yes |
| `queue` | string | yes |

### `list_queue_messages`
Peek at spooled messages (non-destructive). Max 100. Payload previewed up to `MESSAGE_PAYLOAD_PREVIEW_BYTES` (default 2048).

| Parameter | Type | Default |
|---|---|---|
| `broker` | string | — |
| `vpn` | string | — |
| `queue` | string | — |
| `max_messages` | integer | 10 (max 100) |

### `get_queue_config`
Persistent queue configuration (maxMsgSize, maxSpoolUsage, accessType, etc.).

| Parameter | Type | Required |
|---|---|---|
| `broker` | string | yes |
| `vpn` | string | yes |
| `queue` | string | yes |

### `create_queue`
Create a new queue. Dry-run by default.

| Parameter | Type | Default | Notes |
|---|---|---|---|
| `broker` | string | — | Required |
| `vpn` | string | — | Required |
| `queue` | string | — | Required |
| `access_type` | string | `exclusive` | `exclusive` or `non-exclusive` |
| `max_msg_spool_usage` | integer | 5000 | MB |
| `owner` | string | — | Client username that owns the queue |
| `ingress_enabled` | boolean | `true` | Allow messages to be spooled |
| `egress_enabled` | boolean | `true` | Allow messages to be consumed |
| `max_msg_size` | integer | — | Max message size in bytes |
| `confirm` | boolean | `false` | Must be `true` to execute |

### `update_queue_config`
Update persistent config on an existing queue. Dry-run by default.

| Parameter | Type | Default |
|---|---|---|
| `broker` | string | — |
| `vpn` | string | — |
| `queue` | string | — |
| `config` | object | — |
| `confirm` | boolean | `false` |

### `delete_queue`
Permanently delete a queue and all its messages. ⚠️ Irreversible.

| Parameter | Type | Default |
|---|---|---|
| `broker` | string | — |
| `vpn` | string | — |
| `queue` | string | — |
| `confirm` | boolean | `false` |

### `clear_queue`
Drain all messages from a queue without deleting the queue itself. ⚠️ Irreversible.

| Parameter | Type | Default |
|---|---|---|
| `broker` | string | — |
| `vpn` | string | — |
| `queue` | string | — |
| `confirm` | boolean | `false` |

### `purge_queue`
Same effect as `clear_queue` — alias for clearing spooled messages.

| Parameter | Type | Default |
|---|---|---|
| `broker` | string | — |
| `vpn` | string | — |
| `queue` | string | — |
| `confirm` | boolean | `false` |

---

## Client Tools

### `list_clients`
List connected clients on a VPN. Paginated.

| Parameter | Type | Default |
|---|---|---|
| `broker` | string | — |
| `vpn` | string | — |
| `limit` | integer | 50 |
| `cursor` | string | — |

### `get_client_details`
Full detail for a specific client: subscriptions, stats, flow counts.

| Parameter | Type | Required |
|---|---|---|
| `broker` | string | yes |
| `vpn` | string | yes |
| `client_name` | string | yes |

### `list_client_subscriptions`
Topic subscriptions for a client. Paginated.

| Parameter | Type | Default |
|---|---|---|
| `broker` | string | — |
| `vpn` | string | — |
| `client_name` | string | — |
| `limit` | integer | 50 |
| `cursor` | string | — |

### `list_client_connections`
All connections for a client username. Paginated.

| Parameter | Type | Default |
|---|---|---|
| `broker` | string | — |
| `vpn` | string | — |
| `username` | string | — |
| `limit` | integer | 50 |
| `cursor` | string | — |

### `disconnect_client`
Disconnect a client session. Dry-run by default.

| Parameter | Type | Default |
|---|---|---|
| `broker` | string | — |
| `vpn` | string | — |
| `client_name` | string | — |
| `confirm` | boolean | `false` |

### `clear_client_stats`
Reset stats counters for a client. Dry-run by default.

| Parameter | Type | Default |
|---|---|---|
| `broker` | string | — |
| `vpn` | string | — |
| `client_name` | string | — |
| `confirm` | boolean | `false` |

---

## ACL & Access Tools

### ACL Profile Tools

| Tool | Parameters | Dry-run? |
|---|---|---|
| `list_acl_profiles` | `broker`, `vpn`, `limit`, `cursor` | No (read) |
| `get_acl_profile` | `broker`, `vpn`, `acl_profile` | No (read) |
| `create_acl_profile` | `broker`, `vpn`, `acl_profile`, `config`, `confirm` | Yes |
| `update_acl_profile` | `broker`, `vpn`, `acl_profile`, `config`, `confirm` | Yes |
| `delete_acl_profile` | `broker`, `vpn`, `acl_profile`, `confirm` | Yes ⚠️ |

### Client Profile Tools

| Tool | Parameters | Dry-run? |
|---|---|---|
| `list_client_profiles` | `broker`, `vpn`, `limit`, `cursor` | No (read) |
| `get_client_profile` | `broker`, `vpn`, `client_profile` | No (read) |
| `create_client_profile` | `broker`, `vpn`, `client_profile`, `config`, `confirm` | Yes |
| `update_client_profile` | `broker`, `vpn`, `client_profile`, `config`, `confirm` | Yes |
| `delete_client_profile` | `broker`, `vpn`, `client_profile`, `confirm` | Yes ⚠️ |

### Client Username Tools

| Tool | Parameters | Dry-run? |
|---|---|---|
| `list_client_usernames` | `broker`, `vpn`, `limit`, `cursor` | No (read) |
| `get_client_username` | `broker`, `vpn`, `username` | No (read) |
| `create_client_username` | `broker`, `vpn`, `username`, `config`, `confirm` | Yes |
| `update_client_username` | `broker`, `vpn`, `username`, `config`, `confirm` | Yes |
| `delete_client_username` | `broker`, `vpn`, `username`, `confirm` | Yes ⚠️ |

---

## Diagnostic Tools

### `find_backlogged_queues`
Find queues exceeding a spool usage percentage threshold. Scans up to 500 queues.

| Parameter | Type | Default |
|---|---|---|
| `broker` | string | — |
| `vpn` | string | — |
| `spool_threshold_percent` | integer | 80 (0–100) |

Returns: sorted list of `{ queue, usagePct, consumers, spooledMsgCount }` with severity.

### `find_idle_consumers`
Find queues where consumers are bound but not draining messages. Scans up to 500 queues.

| Parameter | Type | Required |
|---|---|---|
| `broker` | string | yes |
| `vpn` | string | yes |

Returns: list of `{ queue, bindCount, spooledMsgCount }`.

### `detect_message_lag`
Identify queues with message backlogs, bucketed by severity. Scans up to 500 queues.

| Parameter | Type | Required |
|---|---|---|
| `broker` | string | yes |
| `vpn` | string | yes |

Severity thresholds: HIGH > 1000 msgs, MEDIUM > 100, LOW > 0.

---

## Passthrough Tool

### `semp_request`
Raw SEMP escape hatch. Availability controlled by `SEMP_PASSTHROUGH_MODE` env var.

| Parameter | Type | Required | Notes |
|---|---|---|---|
| `broker` | string | yes | Registry name |
| `api` | string | yes | `monitor` or `config` |
| `method` | string | yes | `GET`, `POST`, `PATCH`, `PUT`, `DELETE` |
| `path` | string | yes | e.g. `/msgVpns/myVpn/queues` |
| `body` | object | no | For write methods only |
| `params` | object | no | Query parameters |

⚠️ WRITE/DELETE calls via `semp_request` execute immediately — no dry-run protection.
