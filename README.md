# HOW TO FISH — Android 3D prototype

A Godot 4.3 mobile-oriented first-person fishing action prototype. This is an original implementation and does not contain proprietary assets or source code from any commercial game.

## Current playable slice
- First-person movement, mouse look, jump and sprint.
- Procedurally created island, ocean, sun, sky and HUD.
- Physics fish with random struggling impulses.
- Shoot/knockback interaction and nearby fish sale for cash.
- Mobile-friendly Compatibility renderer baseline.

## Run
Open this folder in Godot 4.3+ and press F6/F5. Desktop controls:
- WASD: move
- Mouse: look
- Shift: sprint
- Space: jump
- F: hit/launch a physics object
- E: sell the nearest fish

## Android
Open Project > Export, install Android export templates and configure the Android SDK/JDK. An Android export preset and CI build workflow are included. A successful CI build will publish the APK as a workflow artifact.

## Roadmap
This is the first playable foundation, not yet the full five-island game. Fishing rod/line, boat buoyancy, boss AI, quests, inventory, shop, casino, cooking and complete touch HUD are subsequent milestones.
