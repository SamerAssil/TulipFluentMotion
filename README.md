# 🌷 TulipFluentMotion (Community Edition)

> **Declarative Motion for Delphi FMX.**

[![Version](https://img.shields.io/badge/Version-1.2.0-purple.svg)](https://github.com/SamerAssil/TulipFluentMotion/releases/tag/v1.2.0)
[![Delphi Version](https://img.shields.io/badge/Delphi-13%20Athens%20(VER370)-crimson.svg)](https://www.embarcadero.com/products/delphi)
[![Platform Support](https://img.shields.io/badge/Platforms-Windows%20%7C%20Android%20%7C%20iOS%20%7C%20macOS-blue.svg)](https://www.embarcadero.com/products/firemonkey)
[![Memory Hygiene](https://img.shields.io/badge/Memory%20Leaks-0%20(Zero%20Leaks)-success.svg)]()
[![License](https://img.shields.io/badge/License-MPL%202.0-brightgreen.svg)](LICENSE)

---

## 🌟 Why TulipFluentMotion?

Delphi UI developers have long struggled with legacy animation tools (`TFloatAnimation` and uncoordinated `TTimer` components): CPU overhead, lack of authentic spring physics, and verbose imperative code.

**TulipFluentMotion Community Edition** brings Apple's **SwiftUI** motion philosophy to Delphi FMX—completely free and open-source under **MPL 2.0**:

1. **Zero Component Dropping:** No design-time components needed. Invoke directly on any `TControl` via `.Motion` or instant one-liners.
2. **Declarative Fluent Chaining:** Compose parallel and sequential (`.&Then`) animation phases in a few readable lines.
3. **Analytical Spring Physics:** Exact mathematical solutions for damped harmonic oscillators (`TFluentSpring.Bouncy`, `Snappy`, `Smooth`, `Gentle`, etc.).
4. **Layout Alignment Safety:** Automatically handles controls with `Align <> TAlignLayout.None` during animations.
5. **Deterministic Memory Hygiene:** 0 memory leaks across Windows, Android, iOS, and macOS.

---

## 🚀 Quick Start

### 1. Add Source Folders to Search Path
Add `Source` and `Source\Effects` to your Delphi Project Search Path:
```text
TulipFluentMotion-Community\Source
TulipFluentMotion-Community\Source\Effects
```

### 2. Include `Tulip.FluentMotion` and Animate!
```pascal
uses
  Tulip.FluentMotion;

// Instant one-liners
ButtonSubmit.PopIn(250);
EditPassword.Shake(10.0, 350);
CardItem.Pulse(1.08, 260);
PanelOverlay.FadeIn(200);

// Declarative Fluent Chaining with Spring Physics
ButtonOrder.Motion
  .Anchor(TMotionAnchor.Center)
  .Scale(0.92, 120)
  .WithEase(TFluentEase.OutQuad)
  .&Then
  .Scale(1.0, 300)
  .WithSpring(TFluentSpring.Bouncy)
  .OnComplete(procedure
    begin
      ShowMessage('Order processed!');
    end)
  .Start;
```

### 3. `TListBox` Motion (Stagger & Item Feedback)
```pascal
// Staggered entrance / exit for TListBox items
ListBox1.StaggerIn(TTransitionDirection.FromRight, 45, 300);
ListBox1.StaggerOut(TTransitionDirection.FromLeft, 35, 250);

// Quick item feedback
ListBox1.PulseItem(0);
ListBox1.ShakeItem(1);
ListBox1.HighlightItem(2, $6038BDF8, 450);
```
See `examples\09_ListBoxMotion` for a runnable demo.

---

## 📦 Community vs. Pro & Enterprise

| Feature | Community (MPL 2.0) | Pro (Commercial) | Enterprise / Team |
| :--- | :---: | :---: | :---: |
| **Core Engine & Companion Driver** | ✅ | ✅ | ✅ |
| **Declarative `.Motion` & `.&Then` Phasing** | ✅ | ✅ | ✅ |
| **Analytical Spring Physics & Easing Curves** | ✅ | ✅ | ✅ |
| **Core Transforms** (`Scale`, `Move`, `MoveTo`, `Rotate`, `Resize`) | ✅ | ✅ | ✅ |
| **Core Transitions & Micro-interactions** (`Fade`, `PopIn/Out`, `SlideIn/Out`, `Shake`, `Pulse`, `Bounce`, `Wiggle`, `ColorTo`, `Tint`) | ✅ | ✅ | ✅ |
| **`TListBox` Basic Motion** (`StaggerIn`, `StaggerOut`, `PulseItem`, `ShakeItem`, `HighlightItem`) | ✅ | ✅ | ✅ |
| **`TListBox` Pro Suite** (SwiftUI `Insert/Remove/Move`, Accordion `Expand/Collapse`, iOS 17+ Scroll Transitions, Spring Swipe Actions, Viewport Lazy Reveal) | — | ✅ | ✅ |
| **GPU SkSL Shaders** (`LiquidGlass`, `LiquidGlassGroup` SDF, `FrostedGlass`, `BorderBeam`, `LiquidWave`, `MeshGradient`, `DissolveBurn`, `GooeyMetaball`, Custom SkSL) | — | ✅ | ✅ |
| **Windows 11 Native Backdrops** (`Mica`, `Acrylic`, Form DWM Transitions) | — | ✅ | ✅ |
| **Arabic-First Typography Engine** (`TFluentGraphemeHelper`, `ShimmerText`, `Typewriter`, `CountTo`) | — | ✅ | ✅ |
| **Skia Visual Filters & 3D** (`Blur`, `Glow`, `Shadow`/`Elevation`, `Grayscale`, `HueRotation`, `Flip3D`, `JumpArc`, `Ripple`, `Shimmer`) | — | ✅ | ✅ |
| **Commercial License (No MPL Copyleft)** | — | ✅ | ✅ |
| **Priority Engineering Support & Custom Integration** | — | — | ✅ |

---

## 💎 Upgrade to Pro or Modernize Your Legacy Delphi App

### 💎 TulipFluentMotion Pro
Unlock **LiquidGlass**, **SkSL GPU Shaders**, **Windows 11 Mica/Acrylic**, **Arabic Cluster-Aware Typography**, **Visual Filters & 3D**, and a **Perpetual Commercial License** (full source code + 1 year of updates, no MPL-2.0 copyleft):
* **Pro (1 Developer):** **$99**
* **Team (Up to 5 Developers):** **$299**
* **Enterprise (Unlimited + 3h Integration Support):** **$599**
* 👉 **[Get TulipFluentMotion Pro](https://tulipsoft.gumroad.com/l/tulip-fluent-motion-pro)**

### 🛠️ Legacy Delphi FMX UI Modernization Sprint
Have an existing **POS, ERP, Medical, or Fintech** application built in Delphi FMX that looks outdated?
Our engineering team uses `TulipFluentMotion Pro` and custom Skia components to transform legacy Delphi screens into modern, 60 FPS experiences in **14 days**.
* 👉 **[Book a Free 20-Minute UI Audit](https://tulipsoft.net)**

---

## 🎬 Visual Showcase

*Some effects shown below (such as `LiquidGlass`, `BorderBeam`, and `Blur`) require **TulipFluentMotion Pro**.*

| Core Motion & Micro-interactions | `[PRO]` LiquidGlass & SkSL Shaders |
| :---: | :---: |
| ![Micro-interactions](media/shake_puls_bounce_wiggle_popin.gif) | ![LiquidGlass](media/LiquidGlass.gif) |
| ![Scaling](media/scaling_modifiers.gif) | ![Shaders](media/borderbeam_dissolveburn_ripple_liquidwave_gooeyMetaball_.gif) |

---

## 📄 License

`TulipFluentMotion Community Edition` is licensed under the **Mozilla Public License Version 2.0 (MPL-2.0)** — see the [LICENSE](LICENSE) file for details.
For commercial licensing without MPL-2.0 obligations, see **TulipFluentMotion Pro** above.
