# Contributing

1. Open an issue describing the bug or proposed change before substantial work.
2. Keep extension and desktop changes in their respective folders.
3. Do not include real Claude conversation transcripts, API keys, credentials, screenshots containing private data, or personal exports in commits.
4. Test the Chrome extension by loading `extension/` through `chrome://extensions` with Developer mode enabled.
5. Test the desktop app on the target operating system with `cd desktop && npm install && npm start`.
6. For packaging changes, build on the target OS using the scripts documented in the root README.
7. Update the relevant component README and changelog when behavior changes.

Pull requests should describe what changed, how it was tested, and any remaining limitations.
