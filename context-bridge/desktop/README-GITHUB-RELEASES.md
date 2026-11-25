# Desktop release build notes

Use the root repository README for full setup and build instructions.

- Build Windows x64 on Windows: `npm install` then `npm run build:win`.
- Build macOS Apple Silicon on an arm64 Mac: `npm install` then `npm run build:mac:arm64`.
- Build macOS Intel on an Intel Mac: `npm install` then `npm run build:mac:x64`.

Upload generated installers from `release/` to GitHub Releases. Do not commit release binaries or user data to the source repository. Sign/notarize macOS builds before broad distribution.
