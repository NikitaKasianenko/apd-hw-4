# Catinder implementation plan

## Design

- Keep the UIKit app lifecycle and use a navigation controller for Discovery and Favorites. Keep the Discovery controller and its state on the stack while Favorites is open so returning does not fetch another cat.
- Give Discovery a main-actor view model that owns the current state (`idle`, `loading`, `loaded`, or `failed`) and receives a `CatService`. Create one fresh `FixtureCatService` for each launch and enable `failFirst` for `CATINDER_SCENARIO=fail-first`. Use the same service for Next and Retry. Guard against overlapping requests and leave navigation available during loading.
- Store the full `[Cat]` in insertion order using `Codable` and `UserDefaults`. Share the store between screens. Ignore duplicate IDs, persist removals immediately, and apply `CATINDER_RESET=1` before showing Discovery.
- Bind the published accessibility identifiers to the corresponding UIKit views. Expose `Cat.id` as the accessibility value of the discovery name and saved row, and use `UIImage(systemName:)` with the fixture's image name.

## Milestones and acceptance criteria

1. **Discovery.** Launch into loading, then show Milo. Next cycles through Luna, Leo, and Milo. In the fail-first scenario, Retry recovers to Milo. In the slow scenario, navigation stays available and request actions cannot start another fetch.
2. **Favorites.** Verify the empty state, duplicate prevention, insertion order, and removal. Returning to Discovery preserves its current state. Relaunch without a reset preserves saved cats and removals.
3. **Tests.** Add unit tests for state transitions and store behavior. Add UI tests for loading, retry, cycling, and favorites across relaunches, using accessibility identifiers and expectations. Run the README command and record the observed local and CI outcomes in `AGENT_WORKLOG.md`.
4. **Optional breed filter.** After the base flows pass, add All, Tabby, and Siamese controls. Persist the filter, restore All on reset, and test each fixture sequence and that filter changes preserve favorites.
