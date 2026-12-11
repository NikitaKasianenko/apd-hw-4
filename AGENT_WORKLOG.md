# Agent worklog

Tool used: Codex (coding assistant). Each entry summarizes the request, what I did, and what Codex contributed.

---

## Entry 1: Understanding the assignment and planning the work

### Tool/agent task

I asked Codex to explain the HW4 template and grading contract and to use my HW2 and HW3 repositories as examples of how to organize the work.

### Output reviewed

Codex explained the required Discovery and Favorites flows, the offline fixture, the accessibility identifiers, and the optional breed filter. It drafted `PLAN.md` around the starter's UIKit lifecycle.

### Accepted/rejected/revised decision

I worked through the assignment in stages. I started by getting the template running in Xcode, then moved through Discovery, Favorites, and the breed bonus one at a time. The plan uses programmatic UIKit and keeps the starter's scene setup.

### Verification command/result

I used `TASKS_AND_GRADES.md` as the reference for the app behavior. I ran the starter after setting up the simulator as described in Entry 2.

### Artifact links

[Assignment contract](TASKS_AND_GRADES.md) · [Implementation plan](PLAN.md)

---

## Entry 2: Running the starter and investigating the simulator error

### Tool/agent task

I cloned my HW4 repository, created an iPhone 17 simulator with the installed iOS 26.3 runtime, and ran the README command in Terminal. When Xcode reported that it could not find the destination, I shared the output, including the list that showed my iPhone 17 as available.

### Output reviewed

Codex identified the mismatch in the log. The destination requested `OS:latest`, while the listed iPhone 17 was running iOS 26.3.1. Codex reran the test action using the simulator's UUID.

### Accepted/rejected/revised decision

I continued with the simulator I had already created. I opened `Catinder.xcodeproj` in Xcode, ran the app, and confirmed that the starter launched before moving on to Discovery.

### Verification command/result

My README command failed during destination selection. Codex ran the following local variant with Xcode 27.2 and got `TEST SUCCEEDED` (2 starter tests, 0 failures). The later local runs used the same destination.

```sh
xcodebuild -project Catinder.xcodeproj -scheme Catinder \
  -destination 'platform=iOS Simulator,id=19B3DF6C-9FBA-4D03-9186-9FE9326A1DFF' \
  -destination-timeout 15 -derivedDataPath /tmp/catinder-derived \
  -parallel-testing-enabled NO test
```

### Artifact links

[README and required test command](README.md) · [Xcode project](Catinder.xcodeproj/project.pbxproj)

---

## Entry 3: Discovery implementation and line-by-line walkthrough

### Tool/agent task

After running the starter, I asked to move on to Discovery. Codex implemented the first screen and its UI tests. I then asked for a detailed, line-by-line explanation of the actual source files.

### Output reviewed

The walkthrough followed app startup from `CatinderApp` to `SceneDelegate`, then traced the Next button through `requestCat()`, `Task` and `await`, the state change, and `render(_:)`. We went over how the fixture's index cycles through Milo, Luna, and Leo, why Retry uses the existing service, and how tests read `cat.name` through its accessibility value.

### Accepted/rejected/revised decision

I asked follow-up questions to connect the code to what happens on screen. I focused on when `.loading` is assigned, how the guard blocks a second request, and how the result updates the screen. I then asked to continue with Favorites.

### Verification command/result

Codex ran the local command in Entry 2. `TEST SUCCEEDED` with 5 tests, including loading, the fixture sequence, and recovery after a first-request error.

### Artifact links

[Scene setup](Catinder/SceneDelegate.swift) · [Discovery view model](Catinder/DiscoveryViewModel.swift) · [Discovery screen](Catinder/DiscoveryViewController.swift) · [Discovery UI tests](CatinderUITests/DiscoveryUITests.swift)

---

## Entry 4: Favorites, persistence, and a test failure

### Tool/agent task

I asked to continue with the second screen. Codex implemented saving and removal, navigation back to the current cat, and persistence between launches. It also added unit and UI tests for these flows.

### Output reviewed

The walkthrough showed how the Save button passes the current cat to `FavoritesStore`, how the store prevents duplicate IDs and writes the ordered array to `UserDefaults`, and how `FavoritesViewController` refreshes after removal. Codex also explained how to check duplicate saves, ordering, and persistence in Xcode.

### Accepted/rejected/revised decision

I confirmed that I understood the Favorites walkthrough before moving on to the bonus. During automated verification, Codex found that the two synchronous main-actor store tests crashed when releasing a store instance. Codex changed those test methods to `async throws`, following the starter test's asynchronous entry point, and reran the tests.

### Verification command/result

The first run passed all 6 UI tests. After the test change, the focused unit run passed all 3 unit tests, and the complete local run reported `TEST SUCCEEDED` with 9 tests and 0 failures. The UI tests terminate and relaunch the app to check that a saved cat remains and a removed cat stays removed.

### Artifact links

[Favorites store](Catinder/FavoritesStore.swift) · [Favorites screen](Catinder/FavoritesViewController.swift) · [Store tests](CatinderTests/FavoritesStoreTests.swift) · [Favorites UI tests](CatinderUITests/FavoritesUITests.swift)

---

## Entry 5: Breed filtering and a course-material cross-check

### Tool/agent task

I asked to move on to the breed bonus. Codex implemented All, Tabby, and Siamese, plus persistence of the active filter. I also supplied the course's UI Basics lecture and asked whether our implementation followed the approach shown there.

### Output reviewed

Codex explained how the active breed is passed to the same fixture for the initial request, Next, and Retry. The lecture comparison matched the code to the slides on programmatic UIKit, view hierarchy, and Auto Layout. The project examples were the nested stack views in Favorites and the Discovery constraints relative to the safe area.

### Accepted/rejected/revised decision

I used the lecture comparison to connect the UIKit concepts to specific files in the project. The implementation kept its code-based layout. Codex disabled the filter buttons while a request is pending to keep requests from overlapping, and kept Favorites navigation available during loading.

### Verification command/result

The complete local run reported `TEST SUCCEEDED` on Xcode 27.2 and iPhone 17 (iOS 26.3.1), with 11 tests passed (8 UI and 3 unit). The bonus tests cover independent breed sequences, Retry with the saved filter, reset to All, and preserving favorites when switching filters. The required Xcode 26.3 and GitHub Actions verification remain pending.

### Artifact links

[Breed selection and requests](Catinder/DiscoveryViewModel.swift#L45) · [Breed controls](Catinder/DiscoveryViewController.swift#L114) · [Bonus UI tests](CatinderUITests/DiscoveryUITests.swift)
