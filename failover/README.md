# Dual-credential failover examples

Keep the provider you already use. Add a second OpenAI-compatible gateway as a backup, used only when the primary call fails.

| Path | What it covers |
|---|---|
| [`litellm/`](litellm/) | LiteLLM Proxy `config.yaml` and a `Router` script (`router_settings.fallbacks`) |
| [`n8n/`](n8n/) | A second OpenAI credential plus an error-branch; n8n has no built-in provider failover |

The backup `api_base` in the templates is HZAPI (HZ AI): `https://api.hzapi.vip/v1`. See the [official guide](https://hziai.cc/guide/?utm_source=github&utm_medium=readme&utm_campaign=llm-gateway-client-configs). Never commit real keys.
