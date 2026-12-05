---
name: visual-verification
description: Agentic Visual Verification & Self-Healing Protocol for UI, Layout, Styling, and visual rendering changes. Enforces zero blind coding, screenshot capture, 4-criteria Visual Chain-of-Thought, and self-healing loops.
---

# Agentic Visual Verification & Self-Healing Protocol

## 1. Core Principle (Zero Blind Coding)
- **Never** report completion of any UI, Layout, Styling, or visual rendering change without capturing actual visual evidence (screenshot) and verifying it visually.
- **Never** trust source code or DOM/Instance trees blindly: an instance existing in code does not mean it renders properly on screen.

---

## 2. Mandatory Verification Loop (Max 4 Iterations)

### Step 1: Capture
- Use the available screen/browser capture MCP tool (e.g. Playwright / Screen Capture) to open or refresh the target UI.
- Capture a screenshot in the default state.
- **Interactive state checks**: Click, hover, open dropdowns/modals, or type into the modified component, then capture additional screenshots of those interactive states.
- Read `console_logs` / `read_console` simultaneously to ensure zero runtime errors or layout warnings.

### Step 2: Visual Chain-of-Thought (Required Before Verdict)
Before concluding `PASS` or `FAIL`, explicitly describe what is actually visible in the screenshot across all 4 criteria:
1. **Layout & Alignment**: Are components misaligned, overflowing, overlapping, or clipped?
2. **Contrast & Readability**: Is text readable against its background? Are font sizes and padding/margins balanced?
3. **Interactive States**: When opening dropdowns/panels, are sub-menus anchored correctly and not occluded by other `ZIndex` layers?
4. **Consistency**: Do corner radii, colors (`#ba91fc`, dark Memory theme), and visual style match the surrounding UI?

### Step 3: Critique & Self-Heal
- **If ANY abnormality is found in Step 2**: Mark status as `FAIL`, list the exact visual defect, fix the code, and repeat from **Step 1**.
- **Only when all 4 criteria pass**: Mark status as `PASS` and present the verified summary to the user.

---

## 3. Resource Optimization, Cleanup & Blocker Rule
- Prefer cropped/focused screenshots of the edited UI region over huge full-screen captures to save context tokens.
- **Cleanup**: Always delete any temporary screenshots captured for visual verification right after completing the verification loop so they do not clutter the workspace or disk.
- If the target runtime is not running or the screen-capture tool is unavailable/disconnected, **stop and ask the user** to enable the environment or provide a screenshot instead of silently skipping visual verification.

---

## 4. Web UI Visual Verification Protocol (Chrome DevTools MCP)

### Auto-Trigger
- Whenever finishing any Web UI code edit (HTML, CSS, JS/TS, React, Tailwind...), **MUST** immediately use **Chrome DevTools MCP** (`chrome-devtools` skill) to visually verify before concluding the turn.
- **Never** report "Done" based solely on static code inspection or passing terminal builds.

### 4-Step Verification Flow
1. **Open & Sync Page:** Navigate to the dev server URL (e.g. `localhost:...`) or reload the current tab via Chrome DevTools MCP.
2. **Scan Hidden Errors First:** Check `Console` (JS runtime, hydration, missing assets) and `Network` (4xx/5xx API/image failures). Fix critical errors immediately.
3. **Multi-State Capture & Interaction:**
   - Capture default-state screenshots at Desktop (`1280x800`) and Mobile (`390x844`).
   - Interact with the edited area (click, open dropdown, hover, fill form) and capture post-interaction screenshots.
4. **Visual CoT & Self-Heal:**
   - Describe the visible layout honestly: check overflow, text overlap, alignment, and contrast (`a11y-debugging`).
   - On any defect, mark `FAIL`, fix CSS/Layout, and re-verify (max 4 loops) until `PASS`.
