# Chromium patches

This directory is reserved for reviewed patches against the pinned Chromium revision.

Do not apply blind text substitutions to Chromium source. Any patch should:
1. Be pinned to a known Chromium commit.
2. Be tested against that exact revision.
3. Preserve upstream security checks and extension permission enforcement.
4. Include a short explanation and reproducible test.

The initial project intentionally builds upstream Chromium without branding hacks. A custom Chald Browser window/UI and product branding are a separate engineering milestone.
