# n8n: keep the original OpenAI credential, add a backup

n8n has no built-in provider-failover setting like LiteLLM's `fallbacks`. The pattern that fits without extra plugins is: leave your existing OpenAI credential on the first node, and wire that node's error output to a second, identical node that uses a backup credential.

This matches the official n8n OpenAI credential fields (API Key, optional Organization ID, Base URL; the credential test is `GET {base}/models`). n8n UI labels vary by version. This note was not run against a live n8n instance or a live gateway.

## 1. Keep the original credential

Do not edit the OpenAI credential you already use. That is the primary.

## 2. Add a second OpenAI credential for the backup

Create another credential of the same type (OpenAI / OpenAI API):

- **Base URL:** `https://api.hzapi.vip/v1` (HZAPI / HZ AI, OpenAI-compatible form from the [official guide](https://hziai.cc/guide/?utm_source=github&utm_medium=readme&utm_campaign=llm-gateway-client-configs), section 02)
- **API Key:** a key from the backup console; never paste it into this repo or a shared workflow export
- Leave Organization ID empty unless the backup documents one

The model ID on the backup may differ from the primary. Confirm it with the credential test (`GET /v1/models`) or the backup's model list before you copy an ID across.

## 3. Wire an error branch (regular OpenAI / HTTP nodes)

This applies to regular nodes that have an error output, such as the OpenAI node or an HTTP Request node that posts to `/v1/chat/completions`:

1. On the primary node, set On Error to **Continue (using error output)** (wording may be "Continue On Fail" plus an error output, depending on version).
2. Add a second node of the same type. Point it at the backup credential. Use the backup model ID.
3. Connect the primary node's error output to the second node.
4. Connect both success outputs to the rest of the workflow so a successful primary call never hits the backup.

Do not use "Retry On Fail" alone for this: retries still use the same credential.

## 4. LangChain / AI Agent sub-nodes

The Chat Model sub-nodes used under an AI Agent do not expose a first-class "fail over to another credential" option. If the workflow is an Agent, a reliable approach is to put the HTTP Request pattern from step 3 in a sub-workflow and call that, or keep failover in LiteLLM in front of n8n. Do not assume the Agent node will switch providers on its own.

## What this is not

This is a backup path, not a replacement of the original provider, and not a claim about price or model quality. No workflow JSON is included, because n8n export format is version-specific and a checked-in export would be easy to run with a real key still inside it.
