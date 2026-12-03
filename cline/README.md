# Cline (VS Code)

Two working setups in Cline's settings panel.

**A. Anthropic protocol (Claude models)**
1. API Provider: **Anthropic**
2. API Key: `sk-xxxx`
3. Tick **Use custom base URL**: `https://gateway.example.com` (**no `/v1`**)
4. Model: an ID from `GET /v1/models`

**B. OpenAI Compatible**
1. API Provider: **OpenAI Compatible**
2. Base URL: `https://gateway.example.com/v1`
3. API Key: `sk-xxxx`; Model ID: from `GET /v1/models`
4. Set context window / max output to match the model, then press **Verify**

Source: Cline docs (OpenAI Compatible and Anthropic provider pages).
