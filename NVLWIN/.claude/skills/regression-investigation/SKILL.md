---
name: regression-investigation
description: Systematic workflow for investigating regressions, bugs, and unexpected behaviors in Luau and Roblox cheat codebases. Use when investigating broken features, animation conflicts, tool holding bugs, rig/joint detachment, or regressions after code updates.
---

# Regression Investigation Skill

A structured, evidence-based methodology for isolating, diagnosing, and fixing regressions in Luau and Roblox scripts without creating collateral damage.

---

## 1. Reconstruct the Sequence of Changes
- Do not immediately edit code based on speculation or first impressions.
- Check recent changes using git diff, commit history, or conversation history:
  ```bash
  git log -n 5 --stat
  git diff HEAD~1
  ```
- Identify what worked previously, what changed between working and broken states, and the exact timeline of modifications.

---

## 2. Inspect Minimal Relevant Code Paths
- Trace execution flow starting strictly from the symptom trigger:
  - Event listeners (e.g. `RenderStepped`, `Heartbeat`, `CharacterAdded`, `ChildAdded`, `Equipped`).
  - State transitions and debounce flags.
  - Lifecycle cleanup (`Destroy()`, `Disconnect()`, `table.clear()`).
- Avoid wide scans or refactoring unrelated files. Focus surgically on the interacting components.

---

## 3. Formulate & Distinguish Competing Hypotheses
- List competing hypotheses for the observed failure instead of assuming one is true:
  - *Hypothesis A*: Animation priority collision (e.g. `Idle` track playing at `Action` priority overriding tool hold track).
  - *Hypothesis B*: Weld or attachment destruction during avatar / limb swapping.
  - *Hypothesis C*: Humanoid state or Animate script interference.
- For each hypothesis, define the **distinguishing test**: what specific property, log, or state would prove or disprove it?

---

## 4. Design Falsification Tests (Smallest Useful Observation)
- Use runtime inspection tools (e.g. Potassium MCP `execute_script` + `read_console`):
  - Check active playing tracks:
    ```luau
    for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
        print(track.Animation.AnimationId, track.Priority, track.Weight, track.IsPlaying)
    end
    ```
  - Check limb joints and welds:
    ```luau
    local grip = char:FindFirstChild("RightHand"):FindFirstChild("RightGrip")
    print("Grip exists:", grip ~= nil, "Part0:", grip and grip.Part0, "Part1:", grip and grip.Part1)
    ```
- Run the minimal snippet to falsify incorrect hypotheses before writing production code.

---

## 5. Surgical Fix Application
- Implement the smallest safe change that addresses the verified root cause:
  - Never rewrite entire subsystems or touch unrelated features.
  - Preserve surrounding architecture, function signatures, and configuration models.
  - Do not introduce breaking changes or heavy overhead in performance-critical loops.

---

## 6. Regression Verification Across Neighboring Features
- Verify not only the fixed bug but also adjacent features that share components:
  - Example (Locomotion & Tools): Verify running, jumping, falling, tool equipping, weapon un-equipping, custom avatar body swap, and gun firing.
  - Example (UI Scroll): Verify item visibility on frame 0, scrolling down, scrolling up, boundary clipping, and slider interaction.

---

## 7. Project Context Case Study: Tool Holding & Custom Rig
- **Context**: In `NVL.lua` and `neverlosedahood-original.lua`, custom locomotion tracks and avatar body transfer both interact with character limbs and equipped tools.
- **Leads vs Facts**:
  - Lead 1: Animation priority override (`idleTrack` at `Action` suppressing `ToolNoneAnim`).
  - Lead 2: Avatar swap destroying `RightGrip` or limb attachments.
  - Investigation: Distinguish by checking whether the tool's weld exists in `RightHand` vs whether an animation track has high weight/priority on arm bones.
- Treat every user report as an investigation lead, verify against actual runtime instances, and report findings transparently.
