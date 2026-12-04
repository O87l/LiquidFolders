# LiquidFolders — المجلدات السائلة

An iOS (SwiftUI, iOS 16+) recreation of Xiaomi HyperOS 4's **liquid folder** home-screen effect:

- Home screen with stylized app tiles and 3 glass folders (تطبيقات، ألعاب، تواصل)
- Tap a folder and it **expands elastically** from its grid spot into a floating glass sheet — width and height run on different springs, so it stretches like liquid; icons fly from their mini-grid spots to full size. Tap outside to shrink it back.
- Folder sizes: square (3×3), wide (4×2), extra-wide (5×3) — long-press a folder to rename it, change its size, and pick its glow color.
- Gear settings: animation speed + bounciness sliders, backdrop-blur toggle. Everything persists.

Unsigned IPA is built by GitHub Actions (`.github/workflows/build.yml`) and attached to a Release — sign it with your own certificate (Lube / iStore) to install.
