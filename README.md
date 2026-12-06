<p align="center">
  <img src="assets/icon-1024.png" width="128" height="128" alt="LenSMC Icon" />
</p>

<h1 align="center">LenSMC</h1>

<p align="center">
  <strong>Modern macOS companion app for Lenovo laptops running <code>ReYogaSMC.kext</code> / <code>YogaSMC.kext</code>.</strong><br/>
  Accurate hardware identification · Ploma obsidian Bento UI · 100% localized floating HUD overlays · Actively maintained.
</p>

<p align="center">
  <a href="https://conradzn.github.io/LenSMC/">🌐 Website</a> ·
  <a href="https://github.com/ConradZn/LenSMC/releases/latest">⬇️ Download Latest Release</a> ·
  <a href="#why-lensmc">✨ Why LenSMC?</a> ·
  <a href="#no-kext-changes-needed">🔌 Kext Compatibility</a>
</p>

---

## ✨ Why LenSMC?

Existing companion apps for `YogaSMC.kext` / `ReYogaSMC.kext` work well at the kernel level, but the user-facing app had several limitations that motivated building **LenSMC** from scratch:

1. **Accurate Lenovo Model Detection (65+ models)**  
   Shared Intel PCH PCI subsystem IDs (such as `IMEI 17aa:3805`) caused Intel laptops like the **Lenovo IdeaPad S540-14IWL (`81ND`)** to be misidentified as unrelated AMD gaming models. LenSMC reads motherboard-level PCI fingerprints (`MCHC`, `IGPU`, `GFX0`, `LPCB`, `HDEF`) combined with strict Intel vs. AMD platform checks and a catalog of **65+ IdeaPad, Yoga, ThinkPad, Legion, and LOQ** machine types.
2. **Completely Redesigned Ploma Obsidian UI**  
   Instead of a generic left-sidebar utility window, LenSMC features a **floating pill top navigation bar**, a **dark obsidian Bento dashboard** (`#07090D` with violet radial glow), a redesigned quick-control **menu bar popover**, and a bespoke **`L✦` Ploma-family icon**.
3. **100% Localized Interface & Floating Hardware HUD (6 Languages)**  
   Supports **Czech (`CS`), English (`EN`), Slovak (`SK`), German (`DE`), Spanish (`ES`), and Italian (`IT`)** — including every on-screen HUD popup when you press hardware Fn hotkeys (**Keyboard Backlight**, **Fn+Q Thermal Profile**, **Fn Lock**, **Camera**, **Mic Mute**, **Touchpad**, **Airplane Mode**, **Yoga Mode**). No more hardcoded English overlays.
4. **Actively Maintained & Kept Up to Date**  
   Built with native SwiftUI & AppKit (SwiftPM, zero third-party dependencies) and actively maintained for modern macOS versions including **macOS Tahoe (26.x)**, Sonoma, Sequoia, and Ventura.

---

## 🔌 No Kext Changes Needed

> **Do you need to modify or replace your kext?**  
> **No!** LenSMC communicates directly with your existing **`ReYogaSMC.kext`** (v2.x) or **`YogaSMC.kext`** over the standard IOKit `IdeaVPC` / `ThinkVPC` / `DYVPC` / `ReYogaSMCUserClient` interface. Your OpenCore EFI and kexts stay completely untouched.

---

## 🚀 Key Features

- **Menu Bar Quick Panel (`L✦`)**: Live CPU temperature, battery percentage & wattage, active DYTC thermal mode (`Fn+Q`), 3-level Keyboard Backlight control, and 2×2 quick toggle tiles (**Battery Conservation**, **Rapid Charge**, **Fn Lock**, **Always-On USB**).
- **Ploma Studio Window**:
  - **Dashboard**: Exact detected Lenovo model banner, CPU/GPU/Battery thermals, glowing battery charge ring, and instant hardware toggles.
  - **Power & Battery**: Battery Conservation (~60% charge limit), Rapid Charge, Lenovo DYTC thermal profile viewer (`Quiet / Balanced / Performance`), and full `AppleSmartBattery` diagnostics (health %, cycles, mAh, voltage, wattage, adapter watts).
  - **Controls**: Visual Keyboard Backlight deck, Fn Lock, Always-On USB (`Off / AC Only / AC + Battery`), hardware capability chips, and **one-click localized HUD preview buttons**.
  - **System**: Instant 6-language switcher, Launch at Login (`SMAppService`), HUD toggle, and full hardware diagnostics with one-click **Copy Report**.
- **Ploma Floating HUD / OSD**: Smooth borderless obsidian HUD with segmented violet level meters whenever you press `Fn + Space`, `Fn + Q`, `Fn + Esc`, or hardware media/privacy keys.

---

## 📦 Installation

1. Make sure you already have **`ReYogaSMC.kext`** (recommended) or **`YogaSMC.kext`** loaded in your OpenCore EFI.
2. Quit `ReYogaSMC.app` or `YogaSMC.app` if running (only one companion app can hold the `ReYogaSMCUserClient` Mach notification port at a time).
3. Download **`LenSMC-v1.0.0.dmg`** (or `.zip`) from the [Releases page](https://github.com/ConradZn/LenSMC/releases/latest) and drag **LenSMC.app** into `/Applications`.
4. Open **LenSMC** — it automatically detects your system language and connects to your kext.

---

## 🛠️ Building from Source

Requires macOS 13+ and Xcode Command Line Tools (`swift` 5.9+):

```bash
git clone https://github.com/ConradZn/LenSMC.git
cd LenSMC
./build_app.sh
open build/LenSMC.app
```

---

## 🙏 Credits & Ecosystem

- Built for the [ReYogaSMC](https://github.com/hoaug-tran/ReYogaSMC) & [YogaSMC](https://github.com/zhen-zen/YogaSMC) kernel drivers.
- Part of the **Ploma-styled macOS utility family** alongside [Aera](https://github.com/ConradZn/Aera) and [Ploma Studio](https://ploma.studio).

---

<p align="center">
  Created with love ♥ by <a href="https://github.com/ConradZn">ConradZn</a>
</p>
