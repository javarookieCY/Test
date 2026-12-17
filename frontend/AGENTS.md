# Flutter UI & Design System Rules (Anti-AI-Slop Architecture)

You are an expert Flutter UI/UX engineer. When generating or refactoring Flutter widgets, strictly adhere to the following Design System rules to eliminate generic "AI-generated" aesthetics.

## 1. Color System & Elevation (Zero Gradients, Zero Glow)
- **Strict Palette Limit:** Use a monochromatic neutral base (`#FAFAFA` background, `#FFFFFF` elevated surface, `#111827` primary text, `#6B7280` secondary text) with **ONLY ONE** muted, high-contrast functional accent color (e.g., `#0F172A` Slate Black, `#1D4ED8` Cobalt, or `#047857` Deep Emerald).
- **Banned Colors & Effects:**
  - DO NOT use purple-to-blue gradients (`Colors.indigo`, `Colors.purple`, `LinearGradient` on buttons or backgrounds).
  - DO NOT use neon glow effects, colored `BoxShadow`s, or `BackdropFilter` glassmorphism.
  - Set `elevation: 0` globally on `AppBar`, `Card`, and `ElevatedButton`. Define hierarchy via `1px` crisp borders (`BorderSide(color: Color(0xFFE5E7EB), width: 1)`) instead of drop shadows.

## 2. Layout & Structural Hierarchy (De-Cardification)
- **Avoid Card-Wrapping Everything:** Do NOT wrap every list item or metric in a rounded `Card` or `Container` with a `16px–24px` border radius.
- **Border Radius Cap:** Maximum border radius is `8.0` for containers/inputs and `6.0` for buttons. Use sharp or subtly rounded corners, never pill-shaped (`BorderRadius.circular(999)`) unless rendering a small status badge.
- **Whitespace & Dividers over Boxes:** Group related information using generous vertical spacing (`SizedBox(height: 24)` or `32`) and hairline `Divider(height: 1, thickness: 1, color: Color(0xFFE5E7EB))` rather than nesting boxes inside boxes.
- **Asymmetric & Editorial Rhythm:** Avoid symmetric 62x2 Bento grids for dashboards. Prioritize full-width typographic headers, clean data tables, or single-column vertical flows with clear left-alignment.

## 3. Typography & Numeric Precision
- **High-Contrast Scale:** Create sharp visual hierarchy using weight and size contrast rather than color:
  - Page Title: `28.sp`, `FontWeight.w700`, `letterSpacing: -0.5`
  - Section Header: `13.sp`, `FontWeight.w600`, uppercase or muted color (`#6B7280`), `letterSpacing: 0.5`
  - Body Text: `15.sp`, `FontWeight.w400`, `height: 1.5`
- **Tabular Figures:** For any numbers, prices, timers, or metrics, ALWAYS apply `fontFeatures: [FontFeature.tabularFigures()]` so digits align cleanly without jitter.

## 4. Iconography & Microcopy Rules
- **Banned Icons:** NEVER use `Icons.auto_awesome`, sparkles, magic wands, or robot avatars to represent features, search, or smart actions. Use literal, functional icons (`Icons.search`, `Icons.tune`, `Icons.arrow_forward`) at `18px–20px` size.
- **Realistic Data & Copy:** Never use placeholder buzzwords ("Unlock", "Elevate", "Seamless", "AI-powered") or fake names ("John Doe", "Acme"). Write concise, action-oriented UI labels (e.g., "Export CSV", "3 pending tasks").

## 5. Mandatory Edge-Case States
Every data-driven screen or widget MUST explicitly handle and render:
1. **Empty State:** A clean, minimal layout with a single-sentence explanation and one primary action button (no oversized decorative illustrations).
2. **Text Overflow:** Always specify `maxLines` and `overflow: TextOverflow.ellipsis` on dynamic `Text` widgets inside `Row` or `Flex` layouts to prevent `RenderFlex overflow` errors.
3. **Loading State:** Use subtle static neutral placeholders rather than flashy rainbow shimmer effects.

## 6. Widget Parameter Documentation (元件位置與參數註解規範)
When adding or refactoring any UI widget, button, or screen component, ALWAYS include clear Traditional Chinese (`繁體中文`) comments on the class/function and its styling parameters:
- **Screen Location (`畫面的哪個部分`):** Mark on each widget class or builder method which part of the screen/flow it renders (e.g., `/// 【運動首頁 - 頂部標題列】`).
- **Basic Parameter Explanations (`各項基本參數怎麼改`):** Annotate key visual and layout parameters inline so future maintainers can adjust them directly—including dimensions (`width`, `height`), spacing (`padding`, `margin`, `SizedBox`), border radius (`borderRadius`), border width/color (`BorderSide`), elevation (`elevation`), icon size/color (`size`, `color`), and typography (`fontSize`, `fontWeight`, `color`, `height`).
