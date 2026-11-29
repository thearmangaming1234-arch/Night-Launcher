# Night Launcher

Windows-first Electron launcher for Minecraft Java Edition. `package.json` is the source of the app version and electron-builder configuration. The renderer UI is in `src/index.html`, `src/style.css`, and `src/renderer.js`; Electron startup, IPC, storage, instance management, and updater behavior are in `src/main.js` and `src/preload.js`.

## Development and installed app

- **Development:** run `npm start` from this project directory. The app is not packaged, does not check GitHub for updates, and stores test instances in this checkout's `instances/` folder. Other Electron user data (settings, logs, cache, etc.) uses `%APPDATA%\.night-launcher`. The sidebar version includes `[DEV]`, for example `Night v1.26.3 [DEV]`.
- **Installed app:** build with `npm run dist`, then install the generated `dist/Night-Launcher-Setup-<version>.exe`. Packaged builds check GitHub releases for updates and store settings, logs, runtime files, and instances in `%APPDATA%\.night-launcher`. The sidebar shows `Night v<version>` without `[DEV]`.
- Do not remove the `isDev` split for `instancesDir`: development instances belong in the project checkout; installed instances belong in per-user app data. The `app:version` IPC handler adds `[DEV]` only for an unpackaged run.
- On first launch after the storage-path change, packaged builds migrate data from `%APPDATA%\eclipse-launcher` to `%APPDATA%\.night-launcher`. Missing files are moved; if same-named files already exist at the destination, the destination is kept and leftovers remain in the old folder as a recovery copy. Development does not migrate or read instances from either AppData folder.
- The installer keeps the existing app ID and legacy install folder for upgrade compatibility. The app data folder is a separate path and uses `.night-launcher`.

## Current milestone
- Custom purple scrollbar
- Local instance discovery from `instances/` during development
- Official Minecraft.net RSS news feed
- Clicking Read More opens the official Minecraft article in a Night Launcher child window

## Instance layout
Put an instance directly inside `instances/`, for example:

```text
instances/
└── 1.20.1-PVP/
    ├── config/
    ├── mods/
    ├── resourcepacks/
    ├── ...
    └── eclipse-instance.json
```

The `eclipse-instance.json` belongs in the root of the instance folder, next to `config`, `mods`, etc.

## File locations
The launcher resolves bundled files from Electron's application directory, not from the terminal's working directory or a fixed development path. See **Development and installed app** above for the intentional instance and user-data paths. Bundled assets and initial bundled instances are read from the application package.

## Versioning
The launcher version uses `Night vx.y.z`: increment `y` for a feature or other addition, `z` for a patch or bug fix, and `x` for a very large release. Keep `package.json` and its lockfile version in sync; the sidebar reads the packaged app version automatically. Current version: `v1.26.3`.

## Windows installer
Run `npm run dist` on Windows to create `dist/Night-Launcher-Setup-<version>.exe`. It is an assisted, per-user NSIS installer with Eclipse artwork and a custom welcome page. It keeps the existing `%APPDATA%\.eclipse\Eclipse Launcher` install folder so upgrades retain their current data, and the directory page lets the user choose a different location. The finish page lets the user launch Night Launcher and optionally add a Start Menu shortcut. The installer does not create a Desktop shortcut, which avoids the Windows shortcut-arrow overlay; it also removes the old Desktop shortcut during an upgrade. Windows does not provide a supported per-user installer command to pin an app directly to the Start pinned section. Installer-only artwork and the `dist/` output are excluded from the packaged app by the explicit `build.files` list.

## Windows updates
Packaged Windows builds use electron-updater with the public GitHub releases for `eclipse-launcher/eclipse-launcher.github.io`. This is the repository where launcher installers are released; the Night website is hosted from the same repository. The `build.publish` owner and repo in `package.json` set the release feed embedded into packaged builds. The updater is enabled only in packaged Windows builds; `npm start` does not contact the release feed. An available update downloads in the background, shows an in-app notice, then asks whether to install now or later. Choosing Later leaves the installer in electron-updater's cache; on the next launch, the updater checks the release metadata and reuses the cached installer when it still matches.

For each update release, increment the package version and run `npm run dist` on Windows to build the Windows **NSIS installer** locally without publishing. Attach the installer `.exe`, its matching `.blockmap`, and the generated `latest.yml` from `dist/` to a published (not draft) GitHub release in `eclipse-launcher/eclipse-launcher.github.io`. Use a release tag matching the package version; keep the repository public for anonymous update checks. `latest.yml` contains the installer filename and checksum and is required by electron-updater; the installer does not need a particular name, though this project's configured name is `Night-Launcher-Setup-<version>.exe`. The `.blockmap` enables smaller differential downloads; without it the updater can fall back to a full installer download. `app-update.yml` is embedded in the installed app by electron-builder and is not a release asset. Do not hand-edit or mix a manifest with files from another build. The updater checks stable releases by default; a GitHub prerelease such as `v1.8.16` is ignored unless prerelease updates are explicitly enabled in the app.

People using builds from before updater support need to install an updater-enabled build manually once. Publish each new installer, `.blockmap`, and `latest.yml` together as assets on a public GitHub release.

Example:

```json
{
  "name": "PvP",
  "version": "1.20.1",
  "loader": "Fabric",
  "lastPlayed": 0
}
```

Run `npm install`, then `npm start`.
