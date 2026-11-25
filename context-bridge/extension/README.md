# Claude Context Bridge v0.3.0

A Chrome Manifest V3 extension that captures the rendered text of the currently open Claude conversation, stores the session locally, and prepares a portable handoff. This version adds an optional AI context engine using user-owned Gemini and OpenRouter API keys. No local model is installed or kept running.

## What is new in v0.3.0

- Optional AI-generated project summaries: objectives, current state, user-confirmed decisions, completed work, open issues, technical details, next step, and uncertainties.
- Google Gemini API integration, pinned to `gemini-3.8-flash` in this build.
- OpenRouter integration using `openrouter/free` by default. The extension blocks model IDs that are not `openrouter/free` or a `:free` variant.
- Provider fallback: if both keys are configured, the other provider is tried when the preferred provider fails.
- Optional automatic summarization immediately after capture.
- Long transcripts are split into sequential segments and then consolidated, reducing the chance of exceeding a provider's context window.
- AI summaries are stored with the session and included in the handoff. API keys are not included in session JSON exports.
- v0.2.0 sessions remain readable; the new `aiSummary` field is optional.

## Install / update in Chrome

1. Download and extract this ZIP to a permanent folder.
2. Open `chrome://extensions` and turn on **Developer mode**.
3. Find the existing **Claude Context Bridge** card and click **Reload** if it points to this updated folder. If it points to the old folder, remove that unpacked entry and click **Load unpacked**.
4. Select the extracted `claude-context-bridge` folder (the folder containing `manifest.json`).
5. Pin **Claude Context Bridge** from Chrome's Extensions menu.

Existing v0.2.0 sessions in Chrome extension storage are preserved when reloading/updating the same extension. Removing the extension may remove its local data, so export important sessions first.

## Configure the free-tier APIs

The extension does not provide shared API keys. Create your own keys in the providers' dashboards and paste them into the extension:

- **Gemini:** create a key in [Google AI Studio](https://aistudio.google.com/app/apikey). The default model is `gemini-3.8-flash`. Google's current pricing page lists a free tier for this model; free-tier availability, quota, and model access can depend on your project and can change. Check the project’s billing tier before use.
- **OpenRouter:** create a key in [OpenRouter](https://openrouter.ai/keys). Keep the model as `openrouter/free` or choose a model ID ending in `:free`. The OpenRouter free-model route selects from currently available free models.

Select a primary provider. If both API keys are present, the other provider is automatically tried when the primary provider errors or is rate-limited. The same conversation text may be sent to the fallback provider, and each attempt can consume that provider's quota.

Current OpenRouter documentation lists free-variant limits of 20 requests per minute and 50 requests per day for accounts below its credit-purchase threshold. Limits and available models can change. Gemini limits vary by model and project; consult the provider dashboard and current pricing/rate-limit documentation.

## Use

1. Open the Claude conversation you want to continue.
2. Open Context Bridge and enter at least one API key.
3. Choose the primary provider and leave OpenRouter on `openrouter/free` unless you deliberately select another `:free` model.
4. Enable **Allow sending...** to consent to external summarization. Enable **Automatically summarize...** to run the AI summary immediately after each capture.
5. Click **Save API settings**.
6. Click **Capture current Claude chat**. If automatic summarization is enabled and configured, Bridge sends the redacted transcript to the API and saves the generated summary. Otherwise click **Generate AI context summary** when needed.
7. Review the extracted summary, then click **Build handoff** if you have made further edits.
8. Click **Copy & open new Claude chat**, paste the handoff, and send it.

The connection test sends a short test request and consumes one API request. It requires the consent checkbox.

## Privacy and security

- Conversation capture remains user-initiated. The content script reads rendered Claude message text only after the capture button is clicked.
- No local model, server, or background inference process is used. AI calls occur only when the user manually requests a summary or has enabled automatic summarization and then clicks capture.
- Before an AI call, a best-effort pattern-based redactor masks common API keys, access tokens, and password-like assignments. This is not a guarantee. Review and remove secrets yourself.
- When consent is enabled, the redacted transcript is sent to Gemini and/or OpenRouter. If fallback is available, the same text may be sent to both. Provider/model operators process the prompt; consult their data practices before sending anything private.
- Google's Gemini free-tier pricing page states that free-tier content may be used to improve Google products. OpenRouter states that prompts are transmitted to the selected model provider, and provider retention/training practices differ. Do not use this feature for secrets, credentials, confidential company data, or sensitive personal information.
- API keys are stored in `chrome.storage.local` for convenience. This extension does not encrypt them. Anyone with access to the same Chrome profile or its local extension data may be able to retrieve them. Use keys with appropriate quotas/restrictions and revoke them if exposed.
- API keys are not inserted into prompts, saved session data, or JSON exports.
- No automatic login, account creation, or free-account cycling is performed.

## Capture limitations

- Reads visible/rendered message text from the current `claude.ai` tab. It does not read cookies, credentials, local storage, or network traffic.
- Claude may virtualize or lazy-load long conversations. Older messages not present in the page DOM at capture time cannot be collected.
- Claude may change its page markup; selectors may need maintenance.
- Rule-based project/decision extraction is heuristic. AI-generated summaries are also drafts and should be checked before handoff.
- Long transcript summarization uses several sequential API requests. A provider may still reject a segment because of its current context, rate, or usage limit.

## API documentation

- [Gemini API pricing and free-tier notes](https://ai.google.dev/gemini-api/docs/pricing)
- [Gemini API REST reference](https://ai.google.dev/api)
- [OpenRouter free models and rate limits](https://openrouter.ai/collections/free-models)
- [OpenRouter privacy policy](https://openrouter.ai/privacy)

Free-tier availability and quotas are controlled by the providers and can change independently of this extension.
