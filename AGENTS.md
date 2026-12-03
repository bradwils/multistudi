# AGENTS.md

This file provides guidance to agents (Claude Code / Codex) when working with code in this repository. It is the single source: `CLAUDE.md` is a symlink to it.

---

## Quick Start

**Build rule.** Choose the smallest check that answers a specific question about the change.

- **Targeted compiler checks** are allowed when the required compiler and SDK are available. Type-check changed files when the relevant imports, dependencies and compiler settings can be reproduced without building the app. Good reasons include a changed Swift signature, an actor-isolation issue or a new SDK API. Use review or static checks for docs, copy and simple colour edits.
- **Simulator checks** are included in large-scale app work, such as a multi-screen feature, a navigation overhaul or a substantial persistence or lifecycle change. Run the focused simulator build, test or interactive check when it answers a specific question about that work. On smaller tasks, a simulator build or run requires a direct user request, including a compile-only simulator build or a test that uses the simulator. Suggest one when it would answer an important question, such as whether a clipped button is visible at large text sizes.
- **Other app builds, device runs and explicitly starting a CI build** require a direct user request.
- **Reporting.** Before an Xcode check, state what it will verify, whether it boots a simulator, and the expected elapsed time if known. Afterward, report the result, elapsed time and any remaining gap. If permission or tooling is missing, including on Linux for iOS checks, continue with available checks. Report the outstanding check as unverified and give the exact command or reproduction steps. Follow tighter session instructions when given.

**Run on a simulator (see the build rule):** use `simslim` for interactive app verification. It slims the simulator's background daemons and drives the app with `xcodebuildmcp`. Do not use the desktop simulator panel for verification.

**Build for the simulator (see the build rule):**
```bash
xcodebuild build -project studyApp.xcodeproj -scheme studyApp -destination 'generic/platform=iOS Simulator'
```

**Build on-device (when the user asks):**
Find the phone and copy its identifier (phone must be unlocked, plugged in or on same Wi-Fi, and trusted)
```bash
xcrun devicectl list devices

# 2. set variables for the rest of the steps (UDID is the iPhone 16)
UDID=00000000-0000000000000000
BUNDLE_ID=personal.studyBud

# 3. build for the phone into a local ./build folder (run from the repo root)
xcodebuild build -project studyApp.xcodeproj -scheme studyApp -destination "id=$UDID" -derivedDataPath build -allowProvisioningUpdates

# 4. install
xcrun devicectl device install app --device $UDID build/Build/Products/Debug-iphoneos/studyApp.app

# 5. launch & stream logs
xcrun devicectl device process launch --device $UDID --console $BUNDLE_ID
```


**Run app tests (see the build rule):**
```bash
xcodebuild test -project studyApp.xcodeproj -scheme studyApp
```
*later,we'll update this to only include core tests. UI tests are effectivley useless, except for specific flows.*

**UI tests.** Never write or edit UI tests (`studyAppUITests/`) unless the user explicitly asks. They are reserved for end-to-end testing later in the dev cycle. Cover logic with Swift Testing unit tests in `studyAppTests/`, and use `simslim` for authorized interactive UI checks.
---

## Architecture Overview

SwiftUI iOS app — social study tracking, focus timer, and group collaboration. MVVM with SwiftData for persistence (migration in progress from JSON/Stores).

**Layers:**
- `App/` — entry point (`StudyAppApp.swift`) and tab navigation (`MainTabView.swift`)
- `Models/` — SwiftData `@Model final class` definitions; pure data only
- `ViewModels/` — `@Observable final class`; business logic and form state
- `Views/` — SwiftUI views organized by feature (Social, Focus, Groups, Settings, Profile)

See [AppOverview.md](docs/AppOverview.md) for full folder structure.

---

## Key Architectural Decisions

### MVVM + SwiftData Pattern

```swift
// ViewModel — business logic, no SwiftUI import
@Observable
final class SubjectsEditorVM {
    var newSubjectName: String = ""
    var newSubjectCode: String = ""

    var canAddSubject: Bool { !newSubjectName.isEmpty && !newSubjectCode.isEmpty }

    // ModelContext passed at call site, not stored — keeps VM easy to init and test
    func addSubject(context: ModelContext) {
        guard canAddSubject else { return }
        context.insert(Subject(name: newSubjectName, code: newSubjectCode.uppercased()))
        newSubjectName = ""
        newSubjectCode = ""
    }
}

// View — display + call VM methods
struct SubjectsEditor: View {
    @Query var subjects: [Subject]
    @Environment(\.modelContext) var modelContext
    @State private var vm = SubjectsEditorVM()

    var body: some View {
        // ...
        Button("Add") { vm.addSubject(context: modelContext) }
            .disabled(!vm.canAddSubject)
    }
}
```

### SwiftData Relationships

Use `@Relationship` on the owning side:

```swift
// Subject owns its sessions — nullify so deleting a subject preserves session history
@Relationship(deleteRule: .nullify, inverse: \StudySession.subject)
var sessions: [StudySession]

// Session owns its breaks and location — cascade deletes them with the session
@Relationship(deleteRule: .cascade) var breaks: [StudyBreak]
@Relationship(deleteRule: .cascade) var location: SessionLocation?
```

- `deleteRule: .cascade` — Owned on this side, if this get's deleted, the other side gets deleted too
- `deleteRule: .nullify` — "I reference this; if it's deleted, set my reference to nil"
- `inverse:` — makes the relationship bidirectional (navigate from either end); without it, the back-reference doesn't exist

---

## Layer Rules

**Models (`@Model final class`):**
- Pure data definitions only — no business logic, no `import SwiftUI`, no `import os`, no logging
- `@Relationship` with explicit `deleteRule` on every relationship property
- Non-optional arrays default to `[]`; use `subjectName: String?` for denormalization when a foreign reference might be deleted

**ViewModels (`@Observable final class`):**
- No `import SwiftUI` — ViewModels don't know they're powering UI
- Hold form/transient state as plain `var` properties — `@Observable` handles change tracking (no `@Published`, no `@State`)
- Methods do not take parameters the VM already owns — if `selectedSubject` lives on the VM, `startSession()` reads it directly rather than accepting it as a param
- Accept `ModelContext` as a call-site parameter, not stored in init

**Views:**
- `@State` for transient UI state, `@Query` for live database reads
- Pass `modelContext` to VM methods at the call site
- Previews use `.modelContainer(for: Model.self, inMemory: true)`
- Decompose long `body` with `private var` computed properties for layout; extract to `private struct` when the component animates independently or is reused

**Developer-Only Views:**
- Views that exist purely for debugging/inspecting app state (not part of any real user flow) live under `Views/Dev/`
- Mark every dev-only type, and every dev-only control placed inline in a real screen (e.g. a button on `SettingsView`), with a DocC callout instead of a `// DEV ONLY` line comment:
  `/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.`
  For an inline control, put it on the `private var` or `private struct` that builds it.
- Example: `Views/Dev/DebugDataView.swift` / `DebugModelListView.swift` — lists every registered SwiftData model with live counts, and lets you inspect or delete individual/all records. Linked from a toolbar button on `SettingsView`.
- Focus Design Lab: `Views/Dev/DesignLab/` holds cosmetic study/focus screen experiments, opened from the first row of `DebugDataView` (`FocusLabListView`). Each design is a case in `FocusLabDesign` and a folder under `Designs/`; they run on the mock `FocusLabSession` (`ViewModels/Dev/`), never on SwiftData. Every focus screen, real or lab, conforms to `FocusPagerScreen` (`Views/Focus/Pager/`, not dev-only) and is rendered by `FocusPagerScaffold`: the real screen through `FocusSessionContent`, each design through `FocusLabScreen` (`Kit/`), a thin refinement that answers `phase` and `sessionID` from the mock `session`. A screen supplies only its backdrop, timer face, optional overlay, and `header(for:_:)` / `content(for:_:)` switching over `FocusPage`. The scaffold owns the real screen's structure: `FocusPager` over a caller-owned `FocusScreenState` (pages from `FocusPagePolicy.availablePages(for: phase)`, lock, unlock on `sessionID` change), the pinned timer, and a `FocusPageScaffold` per page with the header band and timer gap (the real screen's `FocusPagerLayout` sizing, overridable via `slots(standard:)`) in a `FocusPagerLayout.maxContentWidth` centred column. Designs stay in the lab; to promote one, conform it to `FocusPagerScreen` against `StudyTrackingViewModel` in place of `FocusSessionContent`. Shared clock and helpers also live in `Kit/`. Every design folder has the same layout, described in its `README.md`: `<Name>Design.swift` (the conformance only), `<Name>Backdrop.swift`, `<Name>TrackingPage.swift` and `<Name>FocusPage.swift` (each holding that page's header and body views), `<Name>Kit.swift` (palette, fonts, layout constants, small shared views), plus any design-specific drawing or maths file.

**Dev Menu Coverage** (Debug Data, `Views/Dev/DebugDataView.swift`):
- Every model in `AppSchema.models` is reachable from the dev menu. A model that only exists as part of another, such as `FieldValue`, can be reached through its parent
- Every record opens a detail view, including records hidden from regular app flows or detached from their usual parent
- The detail view shows all relevant saved fields in named sections, plus useful calculated values such as a session's active time. Empty values show as "—" instead of being hidden
- Related records appear in the detail view and can be opened from there
- Low-value technical details, such as full IDs, go in a small "Technical" section at the bottom
- Viewing is required. Add editing only where it helps with testing
- Adding, changing or removing a model or field includes updating the dev menu in the same PR

---

## Common Tasks

### Adding a New Model

1. Create in `Models/` as `@Model final class`
2. Add to `AppSchema.models` in `App/AppSchema.swift`
3. Default all properties; use `@Attribute(.unique)` on ID fields
4. Add it to the dev menu (see Dev Menu Coverage)

### Previews with SwiftData

```swift
#Preview {
    SubjectsEditor()
        .modelContainer(for: Subject.self, inMemory: true)
}
```

### Filtering with @Query

```swift
@Query(filter: #Predicate<Subject> { $0.name.contains("Math") }, sort: \Subject.createdAt)
var mathSubjects: [Subject]
```

Filter at the database level — don't fetch everything and filter in Swift.

Further, check for a SwiftData migration schema. One will be added before public release, however if there is not one yet, do not worry about it, just note that a reinstall will be needed if you're making changes to models.

If you have made changes, then we might need to add a migration schema. Check if there is already one as a WIP, and add to it. We will be following the UAT version, as that's the first 'public' version. Dev will follow seeding & deleting/re-installing as needed.

---

## Code Style

- Comments only for non-obvious *why* — never for *what* the code does
- No docstrings; if the method name needs explanation, rename it. The exceptions are DocC written by the `xc-documentation` skill and the dev-only callout above
- `guard condition else { return }` is a standalone statement — never `if guard`
- `final class` for all models and ViewModels
- SwiftData auto-saves on context transitions, but call `try? modelContext.save()` explicitly after inserts/deletes to be safe

---

## Debugging SwiftData

**Data not persisting:** add `Text("Count: \(allItems.count)")` via a temp `@Query` — if always 0, save isn't being called.

**Changes not showing in UI:** confirm the view uses `@Query`, not a stored array.

**Two parts of app see different data:** multiple `modelContext`s exist — ensure only one per app lifecycle (provided by `.modelContainer` at root).

---

## Current Maintenance Notes

- Unit tests cover app navigation state, session timing, the Focus pager, StudyItems and SwiftData integrity. Session tests use isolated containers and an injected clock; persistence tests also refetch through fresh contexts and reopen a disk store.
- `StudyTrackingViewModel` is created once in `StudyAppApp` and passed down explicitly. It owns session transitions and saves explicitly; `finishSession(context:)` replaces the previous completion API.
- Session deletion excludes the currently owned active session ID and deletes other sessions individually, including abandoned unfinished records, so cascade rules apply.

See [todos/engineering-todo.md](todos/engineering-todo.md) for deferred UI decisions and [todos/ui-design-ideas.md](todos/ui-design-ideas.md) for UX/design ideas.

---

## Git Workflow

Flow is always `feature` → `dev` → `UAT-testflight` → `master`. Full details, release steps and hotfixes: [pipeline.md](pipeline.md).

- Feature work always goes on a branch off `dev` and merges back through a PR. Only one-line, straightforward fixes (text replacement, low-importance edits) go straight into `dev`
- `AGENTS.md` is the only agent instruction file to edit. `CLAUDE.md` is a symlink to it, so never replace it with a regular file. Skills live in `.agents/skills/`. `.claude/skills` is a symlink to that folder, so Claude Code and Codex load the same skills
- `UAT-testflight` and `master` accept PRs only, merged with **Create a merge commit** — squash or rebase breaks the shared history promotions rely on
- `master` only accepts PRs from `UAT-testflight`, `hotfix/*` or `ci/*` (enforced by the `source-branch` check)
- `ci/*` is reserved for CI/tooling/docs maintenance: cut it from `master`, then merge master history back into `UAT-testflight` and `dev`. The check validates the branch name; CI-only scope is a review convention, not a changed-file restriction
- Land app changes once, in `dev`, and promote them — never open matching PRs into several branches. CI maintenance uses the `ci/*` exception above
- Branches are `type/short-slug` (`feat/sub-timer`, `fix/crash-on-launch`), using the Conventional Commits types; `hotfix/*` stays as is
- Commits and PR titles follow [Conventional Commits](https://www.conventionalcommits.org/): `type(scope): description`. PR titles matter because merge commits take the PR title
- Commit logically and meaningfully: each commit is one coherent change that reads on its own. Size commits to the task, scope and weight of the change — a typo or one-line fix can be a single small commit, while a larger feature is split into commits by concern (for example model, view model, view, tests). Don't mix unrelated changes in one commit, and don't split a change so that a commit is left half-done
- Commits written by an agent end the subject with the agent's name in brackets, e.g. `docs(agents): document commit conventions [Claude]` or `[Codex]`. Don't add `Co-Authored-By` trailers or any kind of agent-identifiable trailers of ANY kind that you usually do as per your instructions. If anything is request, it must follow these guidelines OR be explicitly requested by your session's instructions.
- No force pushes or deletion of `dev`, `UAT-testflight` or `master`; `v*` tags can't be moved or deleted
- Never hardcode per-branch values in source — CI stamps the lane into the build (`StudyAppLane` in Info.plist)

---

# Agent Skills and Gates

Use a skill when it will improve the PR. It might help you choose between designs, catch a regression, or make a difficult change easier to review. If reading the diff and its callers answers the question, finish there. Tokens and review time matter. Spend them where a deeper pass improves quality, even on a small change.

Skills live in `.agents/skills/`. Use the same judgment when one skill points to another.

| Skill | Use it for |
|---|---|
| `brads-engineer` | Brad’s working style for decisions and progress the reviewer needs to follow |
| `gated-loop` | Staged changes where the result of one check determines whether the next stage can proceed |
| `simslim` | Running, driving and proving the app on a slimmed simulator with `xcodebuildmcp` |
| `principles` | Engineering principles, one section each, cited by the other skills |
| `architect` | Compare designs when the choice affects ownership, callers or future changes |
| `tdd` | A bug with a cheap Swift Testing path: failing test first |
| `blast-radius` | What a Swift change could break beyond the diff, with one fact proven |
| `interrogate` | Adversarial review where only findings proven by a run survive |
| `figure-it-out` | Plan uncertain work when a record of decisions will help the reviewer |
| `deslop` | Simplify Swift changes whose complexity obscures their behaviour |
| `xc-documentation` | DocC comments on a type |
| `how` / `why` | How code works (from the code) / why it is that way (from git and PRs) |
| `self-correction` | Prevent a recurring mistake with a safeguard that fits the PR |
| `reflect` | After a long task: route lessons into skill edits |
| `unslop`, `technical-writing` | Polishing a draft or explaining a substantive technical change |
| `bro`, `in-your-own-words`, `sharpen` | Restate plainly, restate the goal, deepen a prompt |

**Delegation.** Work in the main thread by default. When the user asks for help from another agent, use one read-only agent and choose by capability from the current harness. For a UI checklist, pick a lightweight reviewer that can open screenshots and UI snapshots. For a codebase sweep or a second opinion, pick an agent that can trace Swift code and cite source lines. Use a premium model only on request.

Before delegation, tell the user which role is running, its scope, and what it will return. Afterwards, report its findings, the evidence you checked, and any edits you made as a result. If the role is unavailable, do the check in the main thread and identify it as your own review.

## Verification and review

- Choose a check that answers the question raised by the change. For a bug, establish the cause and consider a focused regression test.
- Follow the build rule in Quick Start. For an authorized interactive check, use `simslim` to inspect the affected flow.
- Judge review comments on their merits and keep fixes within the scope of the PR.

## Rules and what enforces them

| Rule | Enforced by |
|---|---|
| ViewModels don't import SwiftUI | SwiftLint `no_swiftui_in_viewmodels` |
| Models don't import SwiftUI or `os` | SwiftLint `no_swiftui_in_models` |
| PR titles follow Conventional Commits | `.github/workflows/pr-title.yml` |
| `master` only takes PRs from allowed branches | `source-branch` check |

Add a row whenever `self-correction` turns a rule into a check. A rule with no enforcement stays in prose above.

---

# General Behavioural Guidelines

## 1. Think Before Coding

Before implementing: state assumptions explicitly, surface tradeoffs, push back when a simpler approach exists. If something is unclear, name it and ask.

## 2. Simplicity First

Minimum code that solves the problem. No speculative features, no single-use abstractions, no error handling for impossible scenarios. If you write 200 lines and it could be 50, rewrite it.

## 3. Surgical Changes

Touch only what the task requires. Don't improve adjacent code. Match existing style. When your changes orphan imports or functions, remove them — but don't touch pre-existing dead code unless asked.

## 4. Goal-Driven Execution

Transform tasks into verifiable goals before starting. For staged work that needs checkpoints, state a brief plan with a check for each stage:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
```

---

# CI/CD Pipeline

[pipeline.md](pipeline.md) owns the Xcode Cloud workflow table, branch map,
rulesets, versioning and release steps. Update that source instead of copying
workflow tables here. Promotion PRs into `UAT-testflight` and `master` use the
checklists in `.github/PULL_REQUEST_TEMPLATE/`.

- The lane rows describe automatic builds; eligible PRs from any head branch can also request a PR build. Triggers and requirements are in the [GitHub Actions workflow table](.github/workflows/README.md).
- Build number = Xcode Cloud counter − `ci_scripts/build_number_offset`; when bumping `MARKETING_VERSION`, set the offset in the same commit
- `ci_scripts/` must exist on every branch that builds — Xcode Cloud reads it from the branch being built
- Keep `.swiftlint.yml` and `.github/workflows/swiftlint.yml` aligned across `master`, `UAT-testflight` and `dev`. CI explicitly requires the config; validate the PR merge result with SwiftLint 0.65.1 before merging.
- Request an internal TestFlight build by putting `/testflight` on its own line in the PR description or in a collaborator comment. See [PR builds](pipeline.md#pr-builds) for event behavior and manual start requirements.
- The Settings footer shows `lane · build time (AEST/AEDT) · version (build)`, stamped by CI
- If workflows change, the documents must always be updated. This can also be confirmed with the user before editing, if there was a manual change required.

## Workflow Configuration Decisions

Use [pipeline.md](pipeline.md) and [.github/workflows/README.md](.github/workflows/README.md)
to choose the location and order of workflow changes:

- **`dev`:** app/build changes that follow normal promotion.
- **`master`:** shared CI/tooling/docs or default-branch triggers; use `ci/*` from `master` and merge back per pipeline.md.
- **Xcode Cloud:** remote settings such as triggers, Xcode versions and distribution; change these in App Store Connect. Remote-only changes need no code commit.

State the chosen location (`dev`, `master`, Xcode Cloud, or a combination),
whether a commit is needed, any remote prerequisite and its confirmation
status, and how the change will reach each affected branch. Validate the
relevant trigger/build behavior where possible and distinguish verified
results from pending remote checks.

If remote setup must happen first, draft the dependent edits but leave them
uncommitted until the setup is confirmed. If you cannot verify it, ask for that
specific confirmation. State the chosen target, whether a commit is needed,
and any pending prerequisite. Record confirmed operational changes in pipeline.md.
Edit AGENTS.md only, since CLAUDE.md is a symlink to it. Keep workflow tables and confirmed
operational details in pipeline.md.

---

## TestFlight notes

- Notes are generated from Git commit titles and build metadata; do not maintain release-cycle JSON, manual summaries or promotion entries.
- Use clear commit titles: they appear directly in TestFlight, including merge commits. The generator keeps newest commits and truncates older history to fit.
- Native Xcode Cloud PR builds use their actual target branch. Other builds use the lane defaults in `pipeline.md`; `TESTFLIGHT_TARGET_BRANCH` overrides them.
- Branch containment describes where the commit exists at build time. Do not present it as a reconstructed branch-creation or promotion history.
- Preview with `python3 ci_scripts/testflight_notes.py preview` and verify scripts with `python3 -m unittest discover -s ci_scripts -p 'test_testflight_notes.py'`. These commands do not build the app. `preview` only prints the notes; `--fetch` additionally updates local Git refs and full history.
