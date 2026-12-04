---
name: ui-craft-anti-slop
description: High-craft frontend UI/UX and anti-AI-slop design standards for React, Tailwind, landing pages, dashboards, and interactive web applications.
---

# UI Craft & Anti-AI-Slop Standard

Build interfaces that look designed by a senior product designer—not auto-generated AI templates.

## 1. Anti-AI-Slop Ban List (Strictly Avoid)
- No default purple/indigo/cyan neon gradients, glowing orbs, or gratuitous glassmorphism blur on dark cards unless the existing brand system explicitly uses them.
- No repetitive 3-column "icon-in-a-colored-circle + title + 2 lines" feature card grids stacked endlessly.
- No "badge soup" (dozens of rounded pill tags competing for attention), fake social proof stats, or generic buzzword copy ("Supercharge your workflow", "Unlock the power of AI").
- No cramped layouts, inconsistent border radii, or mixing random shadow depths on the same screen.

## 2. Executive Design System Rules
- **Match Existing Brand First:** Inspect the app's existing theme config, CSS variables, layout shell, and typography before styling. Extend existing design tokens rather than inventing conflicting styles.
- **Color Discipline (60-30-10):** Neutral, readable surfaces (clean light or deep charcoal, high text contrast >= 4.5:1) + subtle hairline borders + **one** intentional primary brand accent + semantic status colors only (success/warn/error).
- **Typography & Hierarchy:** Clear scale contrast between display headings, section headers, body text (15–16px comfortable reading, 1.5–1.6 line-height, max ~65–75ch for prose), and tabular numerals (`tabular-nums`) for scores, timers, prices, and analytics tables.
- **Spatial Rhythm:** Use an intentional 4px/8px spacing grid, generous whitespace around focal points, clear visual grouping (proximity over heavy boxes), and editorial or asymmetric bento layouts where appropriate instead of uniform grids.
- **Purposeful Motion:** Subtle, fast micro-transitions (150–200ms `ease-out`) on interactive controls only—never sluggish entrance animations that delay users from acting.

## 3. Production UX Completeness
Every view or interactive flow MUST handle all 5 states cleanly:
1. **Default / Populated** (real hierarchy, clear single primary CTA per view).
2. **Loading** (layout-matched skeletons or subtle inline spinners—no layout shift).
3. **Empty** (helpful explanation + clear next action, never a blank box).
4. **Error** (actionable human message + retry path).
5. **Interactive Feedback** (distinct hover, active, disabled, and `focus-visible` keyboard rings).

## 4. Accessibility, Responsiveness & Visual Verification
- Semantic HTML (`main`, `nav`, `button` vs `a`, proper `label`/`aria-*`), full keyboard navigation, and responsive layouts verified at both **mobile (~375px)** and **desktop (~1440px)** with zero horizontal overflow.
- For major UI builds or visual fixes, inspect the rendered app in a browser/DevTools preview to confirm spacing, alignment, contrast, and console cleanliness before reporting done.
