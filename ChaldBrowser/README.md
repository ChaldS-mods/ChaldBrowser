# Chald Browser

A source-build project for a standalone Chromium-based browser. It does not use Electron, Tauri, CEF, or Qt WebEngine.

## Current milestone

This repository currently builds upstream Chromium. It is not yet a completed custom browser shell or a precompiled browser release. Chromium supplies the browser engine, Blink, V8, networking, profile management, and its built-in extensions implementation.

The Compact build profile reduces debug information, disables NaCl, printing, and the built-in PDF viewer, uses shallow Git checkouts, limits compilation to two parallel jobs, and packages runtime files instead of the full build directory. The standard Chromium extensions implementation remains enabled by default.

Disabling the PDF viewer and printing reduces functionality. These choices can be revisited after the first successful build.

## GitHub Actions

The workflow uses GitHub-hosted ubuntu-latest runners; no self-hosted server is required. It removes selected preinstalled SDKs to reclaim disk space, then checks out Chromium with reduced Git history and builds the Compact profile.

Important: this is a best-effort attempt, not a guarantee that the standard runner can build Chromium. Chromium's source dependencies and generated build output are very large. The runner may still run out of disk space or memory, and the six-hour job limit may be reached.

Run Actions → Build Chald Browser → Run workflow. The default revision is Chromium main. For repeatable builds, use a known Chromium commit hash.

## Chrome Web Store compatibility

Chromium includes the extensions platform and supports unpacked extensions and Chromium-compatible extension packages. Installing directly from the official Chrome Web Store is not guaranteed merely because Chromium builds successfully. Google may restrict store installation or certain APIs to Google Chrome. This project does not bypass those restrictions, impersonate Chrome, or bundle private Google credentials.

The first milestone is a genuine Chromium build with its native extensions subsystem. A subsequent browser-shell milestone must implement the Chald Browser UI and verify extension installation on the exact build.

## Repository layout

- .github/workflows/build-chromium.yml — GitHub Actions workflow.
- scripts/bootstrap.sh — obtains depot_tools and shallow Chromium dependencies.
- scripts/build.sh — generates GN configuration and builds Chromium.
- scripts/package.sh — packages runtime files without build intermediates.
- patches/README.md — location for maintained Chromium patches.

## Local build

Use a dedicated Linux x86_64 machine with substantial free disk space and RAM. Chromium's current Linux build instructions are available at:
https://chromium.googlesource.com/chromium/src/+/main/docs/linux/build_instructions.md

    ./scripts/bootstrap.sh
    ./scripts/build.sh
    ./scripts/package.sh

## Extension smoke test

After building Chromium, launch it and visit chrome://version and chrome://extensions. Enable Developer mode and load a test extension directory using Load unpacked. This verifies the native extension infrastructure. It does not prove Chrome Web Store one-click installation works.

## Licensing

Chromium is an open-source project with multiple licenses and third-party notices. Review and preserve all upstream licenses and third-party notices when distributing builds. Chald Browser branding and project files do not change Chromium's licensing obligations.
