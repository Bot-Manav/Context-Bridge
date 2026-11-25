# Changelog

## 1.0.1
- Added bounded exponential-backoff retries for transient HTTP/network failures.
- Honors Retry-After when supplied by the provider.
- Added Gemini model fallback: 3.8 Flash → 3.6 Flash → 3.5 Flash-Lite on server-capacity errors.
- Improved aggregated provider-failure messages and success status to show the model actually used.
- Preserved the existing app ID and local data location so an in-place app update can retain local sessions and encrypted API keys.

## 1.0.0
- Initial Windows/macOS desktop release.
