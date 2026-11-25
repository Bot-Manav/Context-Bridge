# Context Bridge

**Keep your AI work portable. Capture a Claude conversation, preserve its context, and continue in a fresh chat.**

Context Bridge is available in two forms:

- **Chrome extension — v0.3.0:** runs alongside `claude.ai` in Chrome.
- **Desktop app — v1.0.1:** a standalone Electron application for Windows and macOS, with its own persistent Claude browser window.

Both editions capture the currently rendered Claude conversation after the user requests capture, preserve a local session, extract useful project context, and optionally use a user-provided Gemini or OpenRouter API key to generate a structured handoff summary. No local LLM runs in the background.

> **Important:** Context Bridge is a user-controlled context handoff tool. It does not automate account creation, rotate free accounts, bypass provider quotas, or guarantee uninterrupted access to any AI service.

## Repository layout

```text
context-bridge/
├── extension/                 # Chrome Manifest V3 extension (v0.3.0)
│   ├── manifest.json
│   ├── popup.html
│   ├── popup.js
│   ├── popup.css
│   └── content.js
├── desktop/                   # Electron desktop app (v1.0.1)
│   ├── main.js
│   ├── preload.js
│   ├── package.json
│   ├── src/
│   ├── Setup-Windows.bat
│   ├── Setup-Windows.ps1
│   └── Setup-macOS.command
├── README.md
├── CHANGELOG.md
├── SECURITY.md
├── CONTRIBUTING.md
├── LICENSE
└── .gitignore
```

## Features

### Shared workflow

- User-initiated capture of the currently rendered Claude conversation.
- Local session history and JSON export.
- Heuristic extraction of project name, objective, decisions, completed work, open issues, technical details, and next steps.
- Optional AI-generated structured summaries using the user's own API keys.
- Gemini and OpenRouter provider support with fallback when both are configured.
- Long-transcript chunking and summary consolidation.
- Portable handoff prompt that can be pasted into a new AI conversation.
- No local model or always-running inference service.

### Edition differences

| Capability | Chrome extension | Desktop app |
|---|---|---|
| Runs in Chrome | Yes | No |
| Built-in Claude browser | Uses the current Claude tab | Yes, separate persistent Electron browser session |
| Local session storage | Chrome extension local storage | Electron user-data directory |
| Gemini / OpenRouter | Yes | Yes |
| Provider fallback | Yes | Yes |
| Windows / macOS | Chrome on supported desktop systems | Native desktop builds for Windows and macOS |

## 1. Install the Chrome extension

The extension is an unpacked Manifest V3 extension. It is not currently distributed through the Chrome Web Store.

1. Download this repository ZIP or clone the repository.
2. Open Chrome and navigate to `chrome://extensions`.
3. Enable **Developer mode**.
4. Click **Load unpacked**.
5. Select the `extension/` folder (the folder containing `manifest.json`).
6. Pin **Claude Context Bridge** from Chrome's Extensions menu.
7. Open the Claude conversation you want to preserve, then open the extension.

### Configure the extension

1. Create your own Gemini API key in [Google AI Studio](https://aistudio.google.com/app/apikey), and/or an OpenRouter key at [OpenRouter](https://openrouter.ai/keys).
2. Enter the key(s) in the extension settings.
3. Choose the primary provider.
4. Enable the consent option before allowing conversation text to be sent for summarization.
5. Optionally enable automatic summarization after capture.
6. Save settings and use **Capture current Claude chat**.
7. Review the extracted context and generated summary.
8. Build/copy the handoff and paste it into the new conversation.

The extension source and its exact usage notes are also documented in [`extension/README.md`](extension/README.md).

## 2. Run the desktop app from source

The desktop app uses Electron. Node.js **22.12.0 or newer** and npm are required when running from source.

### Windows

```powershell
cd desktop
npm install
npm start
```

Or double-click `desktop/start-windows.bat`.

### macOS

```bash
cd desktop
npm install
npm start
```

Or right-click `desktop/start-macos.command`, choose **Open**, and approve the first-run prompt if macOS asks.

### Desktop first-use workflow

1. Launch Context Bridge Desktop.
2. Choose **Open Claude Browser**.
3. Sign in to Claude in the browser window opened by the app.
4. Open the conversation you want to capture.
5. Return to the dashboard and click **Capture current Claude chat**.
6. Review the locally captured session and optional AI summary.
7. Copy the handoff and open a new Claude chat.

The desktop app has its own browser profile. It does not automatically reuse the login session from Chrome, Safari, or another browser. See [`desktop/README.md`](desktop/README.md) for detailed setup, provider, storage, and troubleshooting instructions.

## 3. Build desktop installers

Build each native package on its target operating system.

### Windows installer and portable executable

On Windows x64, from the `desktop/` directory:

```powershell
npm install
npm run build:win
```

Or run `Build-Windows-Installer.bat` from the desktop folder. Outputs are written to `desktop/release/`.

### macOS DMG and ZIP

On macOS:

```bash
npm install
npm run build:mac
```

For a specific architecture:

```bash
npm run build:mac:arm64  # Apple Silicon
npm run build:mac:x64    # Intel
```

Outputs are written to `desktop/release/`. For broad public distribution, sign and notarize macOS builds with an Apple Developer ID. Unsigned builds may trigger Gatekeeper warnings.

### Direct setup scripts

The desktop folder also includes optional setup scripts:

- Windows: double-click `Setup-Windows.bat`.
- macOS: right-click `Setup-macOS.command` and choose **Open**.

These scripts download a private Node.js runtime and install app dependencies for the current user. They require an internet connection. Review the scripts before running them. They are convenience bootstrappers, not prebuilt native installers.

## 4. Publish installers through GitHub Releases

Keep this repository focused on source code. Attach built installers to a GitHub Release rather than committing large binaries into the source tree.

Suggested release assets:

| Platform | Suggested asset |
|---|---|
| Windows x64 | `Context-Bridge-Setup-1.0.1.exe` |
| Windows portable x64 | `Context-Bridge-Portable-1.0.1.exe` |
| macOS Apple Silicon | `Context-Bridge-macOS-arm64-1.0.1.dmg` |
| macOS Intel | `Context-Bridge-macOS-x64-1.0.1.dmg` |
| macOS ZIP (optional) | `Context-Bridge-macOS-1.0.1.zip` |

The exact filenames are determined by electron-builder; rename the output files consistently before uploading if desired. In GitHub, open **Releases → Draft a new release**, choose a tag such as `v1.0.1`, add release notes, and attach the generated files.

Do not upload API keys, `.env` files, personal session exports, `sessions.json`, encrypted settings, `node_modules/`, or local application data.

## AI providers and costs

- **Gemini:** use a key created in Google AI Studio. Model access, free-tier eligibility, quotas, and pricing are controlled by Google and may change.
- **OpenRouter:** use a key created in OpenRouter. The default route is `openrouter/free`; model availability and free-tier limits are controlled by OpenRouter and upstream model providers and may change.
- Context Bridge does not supply shared API keys. Users are responsible for their own keys, quotas, and any charges.
- If both providers are configured, fallback may send the same or related conversation text to the other provider. This can consume quota at both providers.

## Privacy and security notes

Read [`SECURITY.md`](SECURITY.md) before using or distributing the project.

- Capture is user-initiated; the app/extension reads rendered conversation text, not Claude passwords or cookies.
- Older messages may be missing if Claude has virtualized or unloaded them from the page.
- AI summarization is optional and requires the user's consent setting.
- Redaction is best-effort pattern matching, not a guarantee. Review captured text before sending it to an external provider.
- Extension API keys are stored in Chrome local extension storage and are not encrypted by this extension.
- Desktop API keys use Electron `safeStorage` (Windows DPAPI / macOS Keychain where available). Desktop session transcripts are stored locally and are not encrypted by the app.
- Do not capture or submit passwords, API secrets, confidential customer data, or other sensitive material.

## Compatibility and known limitations

- The extension targets Claude pages at `https://claude.ai/` and may need selector updates if Claude changes its page structure.
- Both editions capture text currently rendered in the conversation page. Very long conversations can have older messages absent from the DOM.
- Project and decision extraction is heuristic. AI summaries can also be inaccurate; review before relying on a handoff.
- AI provider outages, rate limits, model changes, and free-tier limits can interrupt summarization.
- The desktop app's embedded Claude login may not support every third-party authentication flow.
- macOS packages should be signed and notarized for a smoother public installation experience.

## Versions in this repository

- Chrome extension: **0.3.0**
- Desktop app: **1.0.1**

See [`CHANGELOG.md`](CHANGELOG.md) and the component-specific changelogs for changes.

## Contributing

Bug reports and pull requests are welcome. Before submitting a change, read [`CONTRIBUTING.md`](CONTRIBUTING.md) and do not include private conversation captures, credentials, or provider keys in issues or pull requests.

## License

MIT. See [`LICENSE`](LICENSE).
