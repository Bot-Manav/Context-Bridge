# Security and privacy

## Handling conversation data

Context Bridge captures rendered text from a Claude conversation only after the user initiates capture. The captured transcript can contain sensitive information. Review it before saving, exporting, or sending it to an AI provider.

## API keys

- Chrome extension: keys are stored in `chrome.storage.local` and are not encrypted by this extension. Use restricted keys where possible and revoke exposed keys promptly.
- Desktop app: keys are stored using Electron `safeStorage`, backed by Windows DPAPI or macOS Keychain where supported. Do not assume this protects against malware or access to an already-unlocked user account.
- Never commit keys, `.env` files, exported settings, or personal session data.

## External AI providers

When AI summarization is enabled and consented to, redacted conversation text is sent to the configured Gemini and/or OpenRouter route. Provider fallback may send content to more than one provider. Redaction is best-effort and can miss secrets. Review provider retention, training, and privacy terms before use.

## Reporting a vulnerability

Please do not publish exploitable details in a public issue. Contact the repository maintainer privately with reproduction steps and impact. A private reporting address should be added by the repository owner before public launch.
