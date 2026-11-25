# Context Bridge Desktop v1.0.1

## Direct setup (no system-wide Node.js install required)

Extract this ZIP, then run the script for your operating system:

- **Windows 10/11:** double-click `Setup-Windows.bat`. It installs a private Node.js 22 runtime under your user profile, installs app dependencies, creates a desktop shortcut, and launches Context Bridge.
- **macOS:** right-click `Setup-macOS.command` and choose **Open**. It installs a private Node.js 22 runtime under your user profile, installs app dependencies, creates `~/Applications/Context Bridge.command`, and launches the app.

The initial setup needs an internet connection to download Node.js and npm packages. No administrator rights are normally required. To build a native installer on the target operating system, run `Build-Windows-Installer.bat` on Windows or `Build-macOS-Installer.command` on macOS. The Windows installer and macOS DMG must be built on their respective operating systems; macOS output is unsigned unless you configure Apple Developer ID signing and notarization.

The setup scripts do not erase your existing Context Bridge session data. API keys and saved conversations are not included in this ZIP.

# Context Bridge Desktop v1.0.1

A Windows and macOS desktop companion to Claude Context Bridge Chrome Extension v0.3.0. It preserves the same core workflow: user-initiated Claude conversation capture, local session storage, heuristic extraction, optional Gemini/OpenRouter summarization, provider fallback, long-transcript chunking, portable handoff prompts, and JSON export.

## What this desktop build does

- Opens Claude in a dedicated, persistent in-app browser window.
- Lets you sign in to Claude in that browser window. The login session is kept by Electron's persistent browser partition; the app does not read Claude cookies or passwords.
- Reads the currently rendered Claude conversation only after you click **Capture current Claude chat**.
- Captures rendered user/assistant messages, page title, URL, and timestamp. Very long chats may have older messages virtualized or unloaded by Claude, just as with the extension.
- Performs the same best-effort secret redaction and basic project/decision extraction as the v0.3.0 extension.
- Stores saved sessions on the local computer, supports loading and editing them, and builds a portable continuation prompt.
- Optionally summarizes a conversation on demand or immediately after capture using a user-provided Gemini or OpenRouter key.
- Supports sequential transcript chunking and synthesis for long conversations.
- Tries the preferred provider first and the other configured provider as fallback when consent is enabled. Gemini also has automatic model fallback from Gemini 3.8 Flash to 3.6 Flash and 3.5 Flash-Lite when a model pool returns a server-capacity error.
- Copies a handoff, opens a new Claude chat, and exports a session as JSON without including API keys.

There is no local model, background inference process, account creation, automated login, or free-account cycling.

## v1.0.1 reliability update

This release addresses transient AI provider availability failures such as HTTP 503 (model currently experiencing high demand). It adds short exponential-backoff retries for transient server/network failures, honors a provider's `Retry-After` header when available, and tries alternate stable Gemini Flash models when the preferred Gemini model returns a server-capacity error. If all Gemini models fail, the configured secondary provider is attempted. OpenRouter's `openrouter/free` route is kept as a free-model route; availability and free-tier limits remain controlled by OpenRouter and the upstream model providers.

A 503 is generally a provider-side temporary capacity/availability response, not proof that your API key is invalid. Repeated 503s can still occur if all configured model pools are busy.

## How desktop capture works

1. Launch Context Bridge.
2. Click **Open Claude Browser**.
3. Sign in to Claude inside that browser window and open the conversation to capture.
4. Return to the Context Bridge window and click **Capture current Claude chat**.
5. The app saves the session locally and builds a handoff. AI summarization runs only if you configured it and enabled the required consent.
6. Click **Copy & open new Claude chat**, then paste the handoff into the new chat and send it.

The built-in Claude browser has its own login session. It does not reuse a login from Chrome, Safari, or another browser. Some third-party sign-in flows may behave differently inside embedded browser windows; signing in with an available supported method inside the app's Claude window may be necessary.

## Requirements

- Node.js 22.12.0 or newer.
- npm.
- Internet connection for the first dependency installation, Claude access, and optional AI provider requests.
- For building a Windows installer: Windows 10/11 x64 is recommended.
- For building a macOS app: build on macOS. Build separately for Apple Silicon (arm64) and Intel (x64) if you need both.

This project pins Electron 45.5.0 and electron-builder 26.18.1. Electron's release page lists 45.5.0 as the latest stable release as of November 24, 2026. See the official release page before upgrading: https://releases.electronjs.org/ .

## Run from source

### Windows

1. Extract the project folder.
2. Open PowerShell or Command Prompt in that folder.
3. Run:

   ```powershell
   npm install
   npm start
   ```

Or double-click `start-windows.bat`.

### macOS

1. Extract the project folder.
2. Open Terminal in that folder.
3. Run:

   ```bash
   npm install
   npm start
   ```

Or right-click `start-macos.command`, choose Open, and confirm the first-run prompt.

## Build a Windows installer / portable app

Run on Windows:

```powershell
npm install
npm run build:win
```

Artifacts are written to `release/`:
- `Context Bridge Setup <version>.exe` (NSIS installer)
- `Context Bridge <version>.exe` (portable build; exact artifact name is generated by electron-builder)

You can also double-click `build-windows.bat`.

## Build macOS DMG / ZIP

Run on macOS:

```bash
npm install
npm run build:mac
```

For a specific CPU architecture:

```bash
npm run build:mac:arm64  # Apple Silicon
npm run build:mac:x64    # Intel
```

Artifacts are written to `release/`. For distributing the app broadly, sign and notarize it with an Apple Developer ID. An unsigned local build may require the user to approve it in macOS Privacy & Security. Electron notes that macOS Keychain behavior is more consistent when the app has a stable code signature.

## Configure AI providers

### Gemini

1. Create an API key in Google AI Studio: https://aistudio.google.com/app/apikey
2. Paste the key into the Google Gemini API key field.
3. Keep the pinned model `gemini-3.8-flash`.

### OpenRouter

1. Create an API key: https://openrouter.ai/keys
2. Paste it into the OpenRouter API key field.
3. Keep `openrouter/free`, or use a model ID ending in `:free`.

Select a primary provider, enable the consent checkbox, and save settings. Use **Test primary key** to check the configured provider. If both keys are stored and sharing consent is enabled, the other provider can receive the same redacted conversation during fallback.

Free model availability, pricing, quotas, and provider data policies can change. Check each provider's current terms and data controls before sending private content.

## Storage and security

- Saved session transcripts and handoff content are stored locally in the Electron user-data directory as `sessions.json`. This file is local but **not encrypted by this app**. Restrict access to your Windows/macOS user account and avoid capturing confidential or sensitive content.
- API keys are encrypted before storage using Electron `safeStorage`: Windows DPAPI or macOS Keychain. If OS encryption is unavailable, the app refuses to save the key rather than storing it in plaintext.
- API keys are never inserted into prompts, saved sessions, or exported JSON files.
- AI requests are sent from the Electron main process, not directly from the renderer page.
- Before sending conversation text to an AI provider, the app runs the same best-effort regex redaction used by extension v0.3.0. This is not a guarantee; manually review the transcript before sending it.
- When consent is enabled, the configured provider receives the transcript or summary prompt. If fallback is used, the same or related prompt may be sent to the other configured provider.
- The Claude browser uses a separate persistent Electron session. The app does not inspect cookies, passwords, browser profile data from another browser, or network traffic.
- Capture is initiated only by the user. There is no continuous background page monitoring.

For more detail on Electron secure storage, see: https://www.electronjs.org/docs/latest/api/safe-storage/ .

## Data directory

Use **Open data folder** in the Saved Sessions card to open the exact application data folder. It contains `sessions.json` and encrypted provider settings. Back up this folder only to a private location. The saved session transcript file is not encrypted by this app.

## Limitations

- Capture reads rendered DOM text from the built-in Claude browser. Claude can virtualize or lazy-load old messages; messages not present in the DOM at capture time cannot be extracted.
- Claude may change its page markup, requiring selector maintenance.
- Embedded login providers may block embedded browser authentication or require a different sign-in method.
- Rule-based project and decision extraction is heuristic. AI-generated summaries are drafts and should be checked.
- Provider errors, changing free-tier limits, model availability, and rate limits can interrupt summarization.
- The desktop app does not automatically rotate accounts or bypass provider quotas.

## Project structure

```text
context-bridge-desktop/
├── main.js           # Electron main process, storage, Claude browser, API requests
├── preload.js        # Minimal secure IPC bridge
├── package.json      # Electron and packaging configuration
├── src/
│   ├── index.html    # Desktop UI
│   ├── styles.css    # Desktop styling
│   └── renderer.js   # Capture workflow, sessions, summary orchestration, handoff
├── Setup-Windows.bat
├── Setup-Windows.ps1
├── Build-Windows-Installer.bat
├── Setup-macOS.command
└── Build-macOS-Installer.command
```
