---
name: DapurLens AI
colors:
  surface: '#f7f9ff'
  surface-dim: '#d1dbe8'
  surface-bright: '#f7f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#edf4ff'
  surface-container: '#e4effd'
  surface-container-high: '#dfe9f7'
  surface-container-highest: '#d9e3f1'
  on-surface: '#121d26'
  on-surface-variant: '#3f4943'
  inverse-surface: '#27313c'
  inverse-on-surface: '#e8f2ff'
  outline: '#6f7a72'
  outline-variant: '#bec9c1'
  surface-tint: '#176b4b'
  primary: '#096444'
  on-primary: '#ffffff'
  primary-container: '#2e7d5b'
  on-primary-container: '#d0ffe3'
  inverse-primary: '#88d6af'
  secondary: '#8c5000'
  on-secondary: '#ffffff'
  secondary-container: '#fda548'
  on-secondary-container: '#6e3d00'
  tertiary: '#006437'
  on-tertiary: '#ffffff'
  tertiary-container: '#008048'
  on-tertiary-container: '#d0ffda'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#a4f3ca'
  primary-fixed-dim: '#88d6af'
  on-primary-fixed: '#002113'
  on-primary-fixed-variant: '#005236'
  secondary-fixed: '#ffdcbf'
  secondary-fixed-dim: '#ffb873'
  on-secondary-fixed: '#2d1600'
  on-secondary-fixed-variant: '#6a3b00'
  tertiary-fixed: '#70fda7'
  tertiary-fixed-dim: '#51df8e'
  on-tertiary-fixed: '#00210e'
  on-tertiary-fixed-variant: '#00522c'
  background: '#f7f9ff'
  on-background: '#121d26'
  surface-variant: '#d9e3f1'
typography:
  headline-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 40px
    letterSpacing: -0.02em
  headline-lg-mobile:
    fontFamily: Plus Jakarta Sans
    fontSize: 24px
    fontWeight: '700'
    lineHeight: 32px
    letterSpacing: -0.01em
  headline-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 28px
  body-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Plus Jakarta Sans
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-caps:
    fontFamily: Plus Jakarta Sans
    fontSize: 12px
    fontWeight: '700'
    lineHeight: 16px
    letterSpacing: 0.05em
  interactive-lg:
    fontFamily: Plus Jakarta Sans
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 24px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 8px
  xs: 4px
  sm: 12px
  md: 16px
  lg: 24px
  xl: 32px
  container-margin: 20px
  gutter: 16px
---

## Brand & Style
The design system for this kitchen management platform is built on a **Modern-Organic** aesthetic. It blends the systematic precision of a SaaS tool with the warmth of a culinary companion. The brand personality is professional yet approachable, catering to Indonesian households that value efficiency, food preservation, and local culinary traditions.

The style utilizes high-quality whitespace and soft depth to create an interface that feels light and organized. The emotional response should be one of "calm control"—reducing the mental load of inventory management through a friendly, welcoming interface.

**Design Pillars:**
- **Clarity over Complexity:** Information-dense inventory screens must feel airy.
- **Organic Precision:** Geometric foundations softened by generous corner radii.
- **Culinary Warmth:** Using color and illustration to evoke the freshness of a local "pasar" (market).

## Colors
The palette is rooted in the freshness of nature. The **Primary Green** represents growth and sustainability, while the **Warm Orange** acts as a high-visibility accent for calls-to-action and appetizing highlights.

- **Primary (#2E7D5B):** Used for key branding, primary buttons, and successful states.
- **Secondary (#F59E42):** Used for the central AI Scan feature and highlighting "DapurScore" achievements.
- **Surface & Background:** A soft off-white background is paired with pure white cards to create a subtle layered effect that reduces eye strain.
- **Semantic Logic:** Status colors follow a "Freshness Traffic Light"—Red for expired items, Orange for items near expiry, and Green for safe-to-consume stock.

## Typography
This design system uses **Plus Jakarta Sans** for its friendly, open counters and modern geometric structure, which resonates well with Indonesian digital audiences. 

- **Headlines:** Use Bold weights with tight letter spacing for a confident, editorial look.
- **Body:** Use Regular weights with generous line heights to ensure readability of recipe instructions and ingredient lists.
- **Labels:** Small labels use a Bold weight to maintain legibility even at 12px, especially for status badges like "Urgensi."

## Layout & Spacing
The system follows an 8px rhythmic grid. Layouts are primarily **fluid**, designed for a mobile-first experience.

- **Margins:** Standard mobile views use a 20px side margin to provide breathing room.
- **Card Spacing:** 16px vertical gaps between card items in a list.
- **Touch Targets:** All interactive elements (buttons, list items, chips) must adhere to a minimum 48px height/width for accessibility in high-activity environments like a kitchen.
- **Grid:** Use a 2-column grid for ingredient cards on mobile to maximize information density without clutter.

## Elevation & Depth
Depth is created through **Tonal Layering** combined with soft, ambient shadows. This avoids the "flatness" of utility apps while keeping the UI professional.

- **Level 0 (Background):** Soft off-white (#F8FAF7).
- **Level 1 (Cards/Sheets):** Pure white (#FFFFFF) with a `4px` blur, `0%` spread, and `4%` opacity black shadow.
- **Level 2 (Interactive/Floating):** The central Scan button and active floating elements use a more pronounced shadow (8px blur, 8% opacity) to suggest they are "lifted" and ready for interaction.
- **Outlines:** Use a subtle 1px border (#E4E7EC) on input fields and secondary cards instead of shadows to maintain a clean look.

## Shapes
The shape language is defined by **High Roundedness**, evoking a friendly and safe feeling. 

- **Standard Elements:** Buttons and small cards use a 12px radius.
- **Featured Cards:** Large recipe or hero cards use a 20px radius.
- **Bottom Sheets:** Top corners are rounded to 24px to create a soft "drawer" feel.
- **Pills:** Status badges (DapurScore) and active filter chips use full pill-rounding (999px) to distinguish them from structural cards.

## Components
Consistent implementation of components ensures the "DapurLens AI" experience feels cohesive.

- **Bottom Navigation:** The bar should have 5 slots. The center "Scan" button is larger, circular, and uses the Secondary Warm Orange color to signify its AI-powered nature. Icons are 2px stroke weight with rounded caps.
- **Ingredient Cards:** Feature a thumbnail (food illustration), a title, and a "freshness indicator" badge at the top right.
- **Buttons:** 
    - **Primary:** Filled Fresh Green with white text, 12px radius.
    - **Secondary:** Outlined Fresh Green with 1px border.
- **Status Badges:** Use a "Tinted" style (e.g., Light Red background with Dark Red text) for better readability and a softer aesthetic than solid blocks of color.
- **Input Fields:** 12px rounded corners, 48px height, with Medium Gray icons for search or data entry.
- **Illustrations:** Use a consistent "Flat-Organic" style for food items—avoiding hyper-realism in favor of clean, recognizable shapes with soft gradients.