# Changelog

## Chrome extension 0.3.0

- Added optional AI-generated structured project context summaries.
- Added Gemini and OpenRouter API integrations with provider fallback.
- Added optional automatic summarization after a user-initiated capture.
- Added sequential transcript chunking and summary consolidation.
- Kept sessions and handoff prompts locally stored; API keys are excluded from session JSON exports.

## Desktop app 1.0.1

- Added transient network/server retries with backoff and `Retry-After` handling.
- Added Gemini model fallback for temporary capacity/availability failures.
- Added fallback to the other configured provider when available.
- Added direct setup scripts for Windows and macOS.
- Added OS-backed API-key storage using Electron `safeStorage`.
