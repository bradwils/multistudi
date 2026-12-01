---
name: gated-loop
description: >-
  Plan checkpoints when intermediate evidence can change the next step or catch
  a costly mistake early, such as a store migration failing before readers switch.
---

# Gated loop

A gate is a check on the real artifact tied to a pass condition. Use its verdict to decide which work can proceed.

## 1. Plan the checkpoints first

Before editing, write the checkpoint list into the task list. Each entry has three parts:

- **Unit.** One small change that leaves the app in a working state, such as the model change, the view model change, or the view change.
- **Gate.** The cheapest gate from the table below that would catch this unit's likely failure.
- **Pass condition.** A sentence that a command's output can prove true or false, such as "`StudySessionTests` passes" or "the Sessions tab lists the new session after relaunch".

Order the units by dependency, riskiest unknown first. See **sequence-verifiable-units** in **principles**.

## 2. Gates, cheapest first

Use the cheapest gate that can fail for the reason you care about. Higher gates cost time and usage, so they run only where the table says.

| Gate | When to choose it | Check |
|---|---|---|
| G0 static | Every checkpoint | Check the diff and lint changed Swift files where SwiftLint is available. |
| G1 compile | A particular signature, SDK API or isolation change needs compiler evidence. | Type-check the affected files with the required dependencies and settings. If that requires an app build, follow the build rule in AGENTS.md. |
| G2 tests | A focused test can show whether logic or persistence behaves as intended. | Run the smallest relevant test or script. Follow the build rule in AGENTS.md for app and simulator tests. |
| G3 runtime/UI | Running the app can answer an important runtime or visual question. | When the build rule in AGENTS.md permits it, use **simslim** to exercise the affected flow. |

For G0, run `git diff --check`. If the checkpoint changes Swift files and SwiftLint is available, lint the added or modified Swift files. SwiftLint's custom rules in `.swiftlint.yml` enforce the layer rules in AGENTS.md.

A new screen, navigation change, or background/foreground issue may warrant a simulator check. A small visual fix, such as a clipped button at large text sizes, can warrant one too. Routine copy and colour edits generally need G0 alone.

Follow the build rule in AGENTS.md at every checkpoint. When a check needs user permission or the required toolchain is unavailable, record it as INCONCLUSIVE, state the remaining question and exact command or steps, and continue work that does not depend on its result.

## 3. Verdicts

Every gate ends in exactly one of these verdicts:

- **VERIFIED.** The command ran and its output proves the pass condition.
- **NOT VERIFIED.** The command ran and the output disproves it.
- **INCONCLUSIVE.** The command could not run, or its output does not decide the condition. This is not a pass.

On NOT VERIFIED, fix and rerun the same gate. After **two** failures on one gate:

1. Stop editing.
2. Write down the premise both fixes assumed.
3. Test the premise directly, following **attack-the-premise** in **principles**.
4. If that does not settle it, stop and report the gate, both failures and the premise to the user.

Keep the pass condition when a gate is inconclusive. If the gate itself is wrong, fix the gate as its own change and say so.

## 4. Review UI evidence (G3 only)

The main agent drives the simulator and checks the evidence. When the user requests an independent review, follow **Delegation** in AGENTS.md and choose a read-only reviewer that can inspect the images and snapshots.

1. Before building, write the acceptance checks that the run needs to prove. For example: "The Start button is visible without scrolling on iPhone 17", or "The session row shows the subject code".
2. Run the **simslim** skill: launch the app, drive the flow, and collect evidence that answers each check. For visual checks, save screenshots and `snapshot-ui` output.
3. For each check, inspect the evidence and record PASS, FAIL or CANNOT TELL with one sentence of evidence. For an independent review, give the reviewer the same checklist and the paths to the evidence.

4. Any FAIL makes the verdict NOT VERIFIED. CANNOT TELL makes it INCONCLUSIVE. Recapture the missing evidence once, then report.
5. Include the checklist results and evidence paths in the checkpoint report. Say who inspected the evidence.

## 5. Report

At the end, give one line per checkpoint with the unit, the gate, the verdict and the evidence: a command and its last relevant output line, or a screenshot path. List anything left INCONCLUSIVE separately. Do not fold it into "done".

## Optional: enforce gates with hooks

These optional examples apply to Claude Code. Ask the user before adding a hook to `.claude/settings.json`. In Codex or another harness, run G0 directly and include the verdict in the checkpoint report.

- **Free:** a command `Stop` hook that runs the G0 commands and exits with code 2 when one fails. Claude Code then keeps working with stderr as the reason. Check `stop_hook_active` in the hook input and exit 0 when it is `true`, so the hook cannot loop forever.
- A prompt-based `Stop` hook can ask whether every checkpoint has a reported verdict. Choose an available lightweight text model. This uses one model call per stop.

Adapted from figure-it-out and sequence-verifiable-units in [pstack](https://github.com/cursor/plugins/tree/main/pstack) by Lauren Tan (MIT).
