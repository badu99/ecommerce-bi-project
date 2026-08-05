# Dashboard Layout Blueprint

Power BI's default canvas is 1280 x 720px (16:9). Every visual has
exact X/Y/Width/Height fields under: click visual → Format pane
(paint roller icon) → General → Properties → Size and Position.
Type these numbers in directly instead of dragging — this is how
professional dashboards get pixel-perfect alignment.

Grid logic used below: 24px outer margin, 16px gutter between
visuals, everything aligned to a consistent left edge.

============================================================
PAGE 1 — EXECUTIVE SUMMARY
============================================================

## Title text box
X: 24   Y: 16   W: 1232   H: 40
Font: Segoe UI Semibold, 24pt, color #1F2933
Text: "E-Commerce Sales & Operations — Executive Summary"

## 4 KPI Cards (row 1)
Each card: W: 284   H: 110   Y: 72
- Total Revenue        X: 24
- Total Orders         X: 324
- Average Order Value  X: 624
- Late Delivery %      X: 924

Card format settings (apply to all 4):
- Callout value font: 32pt, Segoe UI Semibold, #1F2933
- Category label font: 12pt, Segoe UI, #5A6572
- Background: #F7F9FB (light grey-blue, NOT white — makes cards
  visually separate from the page background)
- Border: 1px solid #E1E5EA, corner radius 4px (if your Power BI
  version supports it — check Format > Effects > Visual border)

## Revenue Trend Line Chart
X: 24   Y: 200   W: 760   H: 280
- Title font: 14pt Semibold
- Line thickness: 3px (already set in the theme)
- Y-axis: turn OFF gridlines beyond light grey (Format > Y-axis >
  Gridlines > color #EEF1F4)
- Add data label ONLY on the peak point (right-click the spike →
  "Add data label" if available) to call out the Jan 2018 anomaly

## Revenue by Region Bar Chart
X: 800   Y: 200   W: 456   H: 280
- Sort descending (already done)
- Bar color: single blue (#2E5EAA) — don't let it auto-rainbow;
  Format > Data colors > turn OFF "Show all" and set one color

## Footer / page number (optional polish)
X: 24   Y: 690   W: 400   H: 20
Small text box, 9pt grey: "Page 1 of 3 | Data: Olist Brazilian
E-Commerce, 2016-2018"


============================================================
PAGE 2 — REGIONAL & DELIVERY OPS
============================================================

## Title text box
X: 24   Y: 16   W: 1232   H: 40
Text: "Regional & Delivery Operations"

## Insight callout banner (your existing text box)
X: 24   Y: 64   W: 1232   H: 56
Background: #FFF4E5 (soft amber — draws the eye as "the finding")
Font: 16pt italic, #1F2933
Padding: use the text box's built-in padding if available, or
add a thin left border strip in amber (#E8A33D) via Format > Effects

## Late Delivery % by Region (bar chart)
X: 24   Y: 136   W: 600   H: 340

## Average Rating by Delivery Status (column chart)
X: 648   Y: 136   W: 340   H: 340
- Color the "Late" bar red (#C0392B) and "On Time" bar green
  (#4C9F70) manually: click chart → Format > Data colors > click
  each bar's color swatch and override individually — this makes
  the contrast immediately obvious instead of both bars being blue

## KPI Cards (stack vertically, right side)
Late Delivery % card:  X: 1012   Y: 136   W: 244   H: 160
Average Rating card:   X: 1012   Y: 316   W: 244   H: 160
(Same card formatting as Page 1)


============================================================
PAGE 3 — CUSTOMER SEGMENTATION
============================================================

## Title text box
X: 24   Y: 16   W: 1232   H: 40
Text: "Customer Segmentation (RFM Analysis)"

## Segment Slicer (top, horizontal)
X: 24   Y: 64   W: 1232   H: 48
Format > Slicer settings > Orientation: Horizontal
Format > Selection controls > "Single select" OFF (allow multi)

## Donut Chart — segment distribution
X: 24   Y: 128   W: 380   H: 340
Manually assign segment colors (Format > Data colors):
- Champion: #4C9F70 (green)
- Loyal: #2E5EAA (blue)
- At Risk: #E8A33D (amber)
- Lost: #C0392B (red)
This makes the chart legible at a glance without reading the legend.

## "At Risk" Highlight Card
X: 420   Y: 128   W: 340   H: 160
- Callout font: 40pt (bigger than other cards — this is the
  headline number of the page)
- Callout color: #E8A33D (amber, matches the segment's donut color)
- Background: #FFF9EF (very light amber tint)

## Insight text box (below the At Risk card)
X: 420   Y: 300   W: 340   H: 168
Text: "29.5K customers (30.6%) are At Risk — a key retention
target. Cross-reference with Page 2: late deliveries likely
contribute to this segment's size."
Font: 13pt, #5A6572

## Top Customers Table
X: 776   Y: 128   W: 480   H: 560
- Header background: #2E5EAA, white text (set by theme already)
- Alternate row shading: Format > Column headers/Values >
  turn on banding if available, light grey #F7F9FB every other row
- Sort by monetary descending (already done)


============================================================
GENERAL RULES ACROSS ALL PAGES
============================================================
1. Every page background: white (#FFFFFF) — set once at
   File > Options > Report settings, or per-page via Format
   page > Canvas background.
2. Never let two visuals' edges touch without at least 8-16px
   gap — use the X/Y math above, it already accounts for this.
3. Keep title font size IDENTICAL across all 3 pages (24pt) —
   inconsistent title sizing is the #1 thing that makes a
   dashboard look unpolished.
4. Turn off visual borders/shadows Power BI adds by default
   unless you've deliberately styled them (the theme file
   already disables default borders globally).
