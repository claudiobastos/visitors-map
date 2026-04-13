# Design System Strategy: The Architectural Curator

## 1. Overview & Creative North Star

The Creative North Star for this design system is **"The Architectural Curator."** This concept marries the structural rigor of institutional design with the vibrant, expressive soul of high-end editorial print. It moves beyond the generic "flat web" look by treating the interface as a physical object—a premium event guide that is both authoritative and tactile.

To break the "template" look, we employ **Intentional Asymmetry**. Rather than centering everything, we use heavy, oversized typography aligned to strict vertical axes, contrasted with generous white space. This creates a rhythm that feels curated rather than generated. By using a "Paper-on-Stone" layering approach, we provide deep visual hierarchy that remains accessible for users with low visual acuity through high-contrast color pairings and massive scale shifts.

---

## 2. Colors

Our palette is anchored by deep, scholarly reds and blacks, softened by warm peach tones and a "bright white" base that ensures maximum legibility for print and digital accessibility.

- **Primary Narrative:** `primary` (#610000) and `primary_container` (#8b0000) are used for "Institutional Authority." Use these for critical headlines and primary CTAs.
- **The Peach Accents:** `secondary_container` (#ffa58a) and `secondary_fixed` (#ffdbd1) provide the "Playful" element. Use these for highlighting dates, locations, or status chips.
- **The "No-Line" Rule:** To maintain a premium editorial feel, **1px solid borders are strictly prohibited** for sectioning. Boundaries must be defined through background shifts. For example, a content block using `surface_container_low` (#f5f3f3) should sit on a `surface` (#fbf9f8) background.
- **Surface Hierarchy & Nesting:** Treat the UI as stacked sheets. 
  - *Level 0:* `surface` (Base page)
  - *Level 1:* `surface_container` (Content regions)
  - *Level 2:* `surface_container_lowest` (#ffffff) (Actionable cards/High-focus areas)
- **The "Glass & Gradient" Rule:** While primarily a light system, use a subtle linear gradient from `primary` (#610000) to `primary_container` (#8b0000) for large-scale headers. For floating navigation or modal overlays, apply `surface` with 80% opacity and a `20px` backdrop-blur to create a "frosted glass" effect that keeps the background context visible.

---

## 3. Typography

We utilize **Inter** to achieve a modern, Swiss-inspired clarity. The typography is the primary driver of the brand's "Institutional" personality.

- **Display-LG (3.5rem):** Used for the primary event title. Tracking should be tightened (-2%) for a "locked-in" architectural feel.
- **Headline-MD (1.75rem):** Used for section starts. These should always use `on_surface` (#1b1c1c) for maximum contrast.
- **Body-LG (1rem):** This is our "Comfortable Reading" standard. It is larger than the industry average to ensure accessibility for low visual acuity.
- **Label-MD (0.75rem):** Always uppercase with +5% letter spacing. Used for "Institutional" metadata (e.g., "TIMESTAMP," "VENUE").

The hierarchy relies on **Weight and Scale** rather than color. A `headline-lg` in `primary` red should dominate the page, while `body-md` in `on_surface_variant` provides the supporting detail.

---

## 4. Elevation & Depth

In this system, depth is a function of light and layering, not artificial shadows.

- **The Layering Principle:** Avoid shadows where possible. Achieve lift by placing a `surface_container_lowest` (#ffffff) card against a `surface_dim` (#dbdad9) background. This creates a crisp, printable edge that feels high-end.
- **Ambient Shadows:** If a floating element (like a FAB or Pop-over) requires a shadow, use a "Tinted Ambient" approach: `box-shadow: 0 12px 32px rgba(90, 64, 60, 0.08);`. The subtle red-brown tint in the shadow color makes it feel like it belongs to the palette.
- **The "Ghost Border" Fallback:** If a container needs more definition, use a 1px stroke of `outline_variant` (#e3beb8) at **20% opacity**. It should be felt, not seen.
- **Minimal Roundness:** All containers must use a `DEFAULT` radius of **4px** or an `lg` radius of **8px**. This maintains the "structured" institutional look while preventing the design from feeling overly aggressive or sharp.

---

## 5. Components

### Buttons

- **Primary:** Background `primary` (#610000), text `on_primary` (#ffffff). Minimal 4px corner radius.
- **Secondary:** Background `secondary_fixed` (#ffdbd1), text `on_secondary_fixed` (#3a0a00). No border.
- **Tertiary:** No background. Text `primary`. Used for low-priority actions to avoid visual clutter.

### Event Cards

- Forbid divider lines. Separate sessions using a vertical margin of `2rem` and a background shift to `surface_container_low`.
- The time should be set in `title-lg`, `primary` color, to act as a clear visual anchor.

### Timeline Chips

- Use `secondary_container` (#ffa58a) for active states.
- Shape: 4px radius (never fully rounded pills) to maintain the architectural theme.

### Schedule Lists

- Use **large-format leading elements**. For an event guide, the "Time" should be as large as the "Event Title" to ensure those with low vision can navigate the schedule at a glance.

---

## 6. Do's and Don'ts

### Do:

- **DO** use whitespace as a structural element. If a section feels crowded, increase the padding—never add a line.
- **DO** ensure all text on color backgrounds meets WCAG AAA standards. Use `on_primary_fixed` (#410000) for text on peach backgrounds.
- **DO** use "Institutional" alignment: align small labels to the bottom-left of large display numbers to create a bespoke, grid-breaking look.

### Don't:

- **DON'T** use 100% black (#000000). Always use `on_surface` (#1b1c1c) for a softer, more sophisticated editorial feel.
- **DON'T** use standard "drop shadows" with grey hex codes. They muddy the peach and red tones.
- **DON'T** use "Pill" shapes for buttons. Keep the 4px–8px radius to maintain the system's "Structured" promise.
- **DON'T** use dividers. If you feel the need for a line, try a `4px` gap of the background color instead.

