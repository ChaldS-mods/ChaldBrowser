# Chald Browser

A source-build project for a standalone Chromium-based browser. It does **not** use Electron, Tauri, CEF, or Qt WebEngine.

## Important scope and limitations

This repository is a **build bootstrap**, not a precompiled browser and not a completed custom browser UI. It fetches and builds upstream Chromium from source. Chromium itself supplies the browser process, Blink, V8, networking, profile management, and the Chromium extensions implementation.

A full Chromium build is very large: expect roughly 100 GB or more of working space and substantial build time. GitHub-hosted runners generally do not have enough disk space or memory for a reliable full build. The included workflow therefore targets a self-hosted Linux x86_64 runner labelled `chromium-builder`.

### Chrome Web Store compatibility

Chromium includes the extensions platform and supports unpacked extensions and Chromium-compatible extension packages. However, **installing directly from the official Chrome Web Store is not guaranteed** just because Chromium builds successfully. Google may restrict store installation or certain APIs to Google Chrome, and some Chrome-branded services require Google-provided credentials or policies. This project does not bypass those restrictions, impersonate Chrome, or bundle private Google credentials.

The first milestone is a genuine Chromium build with its native extensions subsystem. A subsequent browser-shell milestone must implement the Chald Browser UI and verify Web Store installation on the exact build.

## Repository layout

- `.github/workflows/build-chromium.yml` — manual GitHub Actions build workflow.
- `scripts/bootstrap.sh` — installs depot_tools and fetches Chromium.
- `scripts/build.sh` — syncs dependencies, generates GN files, and builds Chromium.
- `scripts/package.sh` — packages the resulting `chrome` executable and resources.
- `patches/README.md` — where maintained Chromium patches belong.

## Build on a self-hosted runner

Prepare a Linux x86_64 machine with:
- 16+ CPU threads recommended
- 32 GB RAM recommended (more is better)
- 100–150 GB free disk space
- Git, Python 3, curl, and standard Chromium build dependencies

Register it with GitHub Actions using these labels:

`self-hosted`, `linux`, `x64`, `chromium-builder`

Then run **Actions → Build Chald Browser → Run workflow**.

The workflow uses the upstream Chromium `main` branch by default. For reproducible builds, set `CHROMIUM_REVISION` to a known Chromium commit hash or branch in the workflow environment.

## Local build

```bash
git clone --recurse-submodules https://github.com/YOUR_ACCOUNT/ChaldBrowser.git
cd ChaldBrowser
./scripts/bootstrap.sh
./scripts/build.sh
./scripts/package.sh
```

The bootstrap/build scripts are intended for a dedicated build machine. Review Chromium's current Linux build instructions before running them:
https://chromium.googlesource.com/chromium/src/+/main/docs/linux/build_instructions.md

## Extension smoke test

After building Chromium, launch the packaged browser and visit:

- `chrome://version`
- `chrome://extensions`

Enable Developer mode and load a test extension directory using **Load unpacked**. This verifies the native extension infrastructure. It does not prove Chrome Web Store one-click installation works.

## Licensing

Chromium is an open-source project with multiple licenses and third-party notices. Review and preserve all upstream licenses and ` about:credits`/third-party notices when distributing builds. Chald Browser branding and project files do not change Chromium's licensing obligations.
