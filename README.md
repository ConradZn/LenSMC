<p align="center">
  <img src="assets/icon-1024.png?v=3d2" width="128" height="128" alt="LenSMC Icon" />
</p>

<h1 align="center">LenSMC</h1>

<p align="center">
  <strong>Complete macOS driver (<code>LenSMC.kext</code>) &amp; modern companion app (<code>LenSMC.app</code>) for Lenovo laptops.</strong><br/>
  Built upon <strong>YogaSMC</strong> · Accurate 65+ model detection · Minimalist dark Bento UI · 100% localized floating HUD · Actively maintained.
</p>

<p align="center">
  <a href="https://conradzn.github.io/LenSMC/">🌐 Website</a> ·
  <a href="https://github.com/ConradZn/LenSMC/releases/latest">⬇️ Download Latest Release (App + Kext)</a> ·
  <a href="#-screenshots">📸 Screenshots</a> ·
  <a href="#-why-lensmc">✨ Why LenSMC?</a> ·
  <a href="#-lensmckext">🧩 LenSMC.kext</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-13%20%E2%80%93%2026%20Tahoe-27272A?style=flat-square&logo=apple&logoColor=white" alt="macOS 13-26 Tahoe" />
  <img src="https://img.shields.io/badge/SwiftUI%20%2B%20C%2B%2B%20Kext-Zero%20Dependencies-3F3F46?style=flat-square&logo=swift&logoColor=white" alt="SwiftUI + Kext" />
  <img src="https://img.shields.io/badge/Languages-EN%20%C2%B7%20CS%20%C2%B7%20SK%20%C2%B7%20DE%20%C2%B7%20ES%20%C2%B7%20IT-7D2FF1?style=flat-square" alt="6 Languages" />
  <img src="https://img.shields.io/badge/Identity-PrismUI-A758FF?style=flat-square" alt="PrismUI Identity" />
</p>

---

## 📸 Screenshots

<p align="center">
  <img src="docs/screenshots/dashboard.png?v=3d2" width="880" alt="LenSMC — Dashboard (English UI)" />
  <br/>
  <sub><strong>Dashboard</strong> — Live Lenovo model detection (65+ models), CPU &amp; battery thermals, glowing battery health ring, keyboard backlight, and instant hardware toggles.</sub>
</p>

<table>
  <tr>
    <td align="center" valign="top" width="50%">
      <img src="docs/screenshots/power.png?v=3d2" width="100%" alt="LenSMC — Power & Battery" /><br/>
      <sub><strong>Power &amp; Battery</strong> — Battery Conservation (~60%), Rapid Charge, Lenovo DYTC thermal profiles (<code>Fn+Q</code>), and full <code>AppleSmartBattery</code> telemetry.</sub>
    </td>
    <td align="center" valign="top" width="50%">
      <img src="docs/screenshots/controls.png?v=3d2" width="100%" alt="LenSMC — Controls & HUD Preview" /><br/>
      <sub><strong>Controls &amp; HUD</strong> — 3-level Keyboard Backlight deck, Fn Lock, Always-On USB, hardware capability indicators, and 1-click localized HUD overlay previews.</sub>
    </td>
  </tr>
</table>

<p align="center">
  <img src="docs/screenshots/menubar.png?v=3d2" width="320" alt="LenSMC — Menu Bar Quick Panel" />
  <br/>
  <sub><strong>Menu Bar Quick Panel (<code>L✦</code>)</strong> — Instant live CPU temperature, battery percentage, DYTC mode, keyboard backlight, and 2×2 quick toggles.</sub>
</p>

---

## ✨ Why LenSMC?

**LenSMC** is a modern, actively maintained evolution of **[YogaSMC](https://github.com/zhen-zen/YogaSMC)** — delivering both an updated kernel driver (`LenSMC.kext`) and a completely rebuilt macOS companion app (`LenSMC.app`):

1. **Updated Kernel Driver (`LenSMC.kext`) Built from YogaSMC**  
   Based on the original [YogaSMC](https://github.com/zhen-zen/YogaSMC) ACPI/EC/SMC driver (GPL-2.0) and brought up to date for modern macOS releases including **macOS 26 Tahoe**, with reliable DYTC v4/v5 thermal profile readback, validated ACPI control transactions, and clean `LenSMCUserClient` Mach hotkey notifications.
2. **Accurate Lenovo Model Detection (65+ models)**  
   Shared Intel PCH PCI subsystem IDs (such as `IMEI 17aa:3805`) previously caused Intel laptops like the **Lenovo IdeaPad S540-14IWL (`81ND`)** to be misidentified as unrelated AMD models. LenSMC reads motherboard-level PCI fingerprints (`MCHC`, `IGPU`, `GFX0`, `LPCB`, `HDEF`) with strict Intel vs. AMD platform checks across **65+ IdeaPad, Yoga, ThinkPad, Legion, and LOQ** models.
3. **Completely Redesigned Modern Dark UI**  
   No generic left-sidebar utility window. LenSMC introduces a **floating pill top navigation bar**, a **minimalist dark Bento dashboard** (`#09090B` with brushed silver chrome accents), a compact **menu bar popover**, and a bespoke **3D chrome Lightning-L icon**.
4. **100% Localized Interface & Floating Hardware HUD (6 Languages)**  
   Supports **Czech (`CS`), English (`EN`), Slovak (`SK`), German (`DE`), Spanish (`ES`), and Italian (`IT`)** — including every on-screen HUD popup when pressing hardware Fn keys (**Keyboard Backlight**, **Fn+Q Thermal Profile**, **Fn Lock**, **Camera**, **Mic Mute**, **Touchpad**, **Airplane Mode**, **Yoga Mode**).
5. **Actively Maintained & Kept Up to Date**  
   Pure SwiftUI & AppKit (`LenSMC.app`, zero external dependencies) + reproducible C++ kernel build (`Kext/build_kext.sh`), kept continuously updated for new macOS versions and Lenovo models.

---

## 🧩 LenSMC.kext

The [`Kext/`](Kext/) directory contains the full source code for **`LenSMC.kext`** (`io.github.conradzn.LenSMC`), derived from **YogaSMC** and licensed under **GPL-2.0**:

- Supports **IdeaPad / Yoga (`IdeaVPC` + `IdeaSMC`)**, **ThinkPad (`ThinkVPC` + `ThinkSMC`)**, **DYTC (`DYVPC` + `DYSMC`)**, **WMI (`LenWMI`)**, and **HIDD (`LenHIDD`)**.
- Requires **Lilu.kext** (≥ 1.4.5) and **VirtualSMC.kext** (≥ 1.1.4) loaded before `LenSMC.kext` in `EFI/OC/Kexts/`.
- `LenSMC.app` also remains backward-compatible with existing `YogaSMC.kext` installations if you prefer to keep your current EFI unchanged.

---

## 🚀 Key Features

- **Menu Bar Quick Panel (`L✦`)**: Live CPU temperature, battery percentage & wattage, active DYTC thermal mode (`Fn+Q`), 3-level Keyboard Backlight control, and 2×2 quick toggle tiles (**Battery Conservation**, **Rapid Charge**, **Fn Lock**, **Always-On USB**).
- **Main Dashboard Window**:
  - **Dashboard**: Exact detected Lenovo model banner, CPU/GPU/Battery thermals, glowing battery charge ring, and instant hardware toggles.
  - **Power & Battery**: Battery Conservation (~60% charge limit), Rapid Charge, Lenovo DYTC thermal profile viewer (`Quiet / Balanced / Performance`), and full `AppleSmartBattery` diagnostics (health %, cycles, mAh, voltage, wattage, adapter watts).
  - **Controls**: Visual Keyboard Backlight deck, Fn Lock, Always-On USB (`Off / AC Only / AC + Battery`), hardware capability chips, and **one-click localized HUD preview buttons**.
  - **System**: Instant 6-language switcher, Launch at Login (`SMAppService`), HUD toggle, and full hardware diagnostics with one-click **Copy Report**.

---

## 📦 Installation

### 1. Kernel Driver (`LenSMC.kext`)
1. Download **`LenSMC.kext-v1.0.zip`** from the [Releases page](https://github.com/ConradZn/LenSMC/releases/latest) and extract **`LenSMC.kext`**.
2. Copy `LenSMC.kext` into `EFI/OC/Kexts/` (removing any older `YogaSMC.kext` so they don't conflict).
3. Add `LenSMC.kext` to `config.plist → Kernel → Add` **after** `Lilu.kext` and `VirtualSMC.kext`.

*(Already running a compatible YogaSMC kext in your EFI? You can install `LenSMC.app` directly without touching your EFI first.)*

### 2. Companion App (`LenSMC.app`)
1. Quit any older YogaSMC menu bar app if running.
2. Download **`LenSMC-v1.0.dmg`** (or `.zip`) from [Releases](https://github.com/ConradZn/LenSMC/releases/latest) and drag **LenSMC.app** into `/Applications`.
3. Open **LenSMC** — it automatically detects your system language and hardware model.

---

## 🛠️ Building from Source

Requires macOS 13+ and Xcode Command Line Tools (`swift` & `clang++`):

```bash
git clone https://github.com/ConradZn/LenSMC.git
cd LenSMC

# Build LenSMC.app
./build_app.sh

# Build LenSMC.kext (automatically fetches locked MacKernelSDK, Lilu & VirtualSMC headers)
./Kext/build_kext.sh
```

---

## ✦ PrismUI — ConradZn Identity

**LenSMC** is crafted with **PrismUI** — ConradZn's signature visual identity for native macOS utilities (minimalist dark Bento dashboards, bespoke 3D macOS graphite & brushed chrome icons, floating pill navigation, and zero-dependency SwiftUI).

Part of the **PrismUI macOS Suite**:
- **[Aera](https://github.com/ConradZn/Aera)** — Zero-delay double-tap-to-drag for macOS & OpenCore touchpads
- **[LenSMC](https://github.com/ConradZn/LenSMC)** — `LenSMC.kext` & Lenovo companion app with 65+ model detection and localized HUD
- **[Glyph](https://github.com/ConradZn/Glyph)** — Native macOS icon customizer (SIP-safe & full SSV System Mode)

## 📜 License & Credits

- **`LenSMC.app`** (`Sources/`): MIT License — see [LICENSE](LICENSE).
- **`LenSMC.kext`** (`Kext/`): GNU General Public License v2.0 — based on **[YogaSMC](https://github.com/zhen-zen/YogaSMC)** by Zhen. See [Kext/LICENSE](Kext/LICENSE).

---

<p align="center">
  <a href="https://buymeacoffee.com/ieu8wenfjg"><img src="https://img.shields.io/badge/Buy%20Me%20a%20Coffee-Support%20ConradZn-D4D4D8?style=for-the-badge&logo=buy-me-a-coffee&logoColor=09090B" alt="Buy Me a Coffee" /></a>
</p>

<p align="center">
  Built with <strong>PrismUI</strong> (ConradZn Identity) · Developed by <a href="https://github.com/ConradZn">ConradZn</a>
</p>
