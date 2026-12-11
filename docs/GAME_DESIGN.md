# Game design

The Unremembered is a low-poly isometric god game about changing the material and natural rules of a living world. The player is already divine when they arrive. Direct manipulation is the core gameplay from the first interaction. Villagers, civilisations and history give those changes consequences over time.

The [supplied design brief](DESIGN_BRIEF.md) contains the full plan, examples, acceptance criteria and future expansions. This document records the current interpretation for implementation.

## Avatar and world

- The player awakens near the site of a starfall and a divine anchor. Use a visible humanoid with camera-relative WASD movement under a fixed, elevated orthographic camera.
- Make the landscape block-based, deterministic, and editable in all three dimensions. Local terrain gives the player hills, a river, trees and a crater to explore.
- Keep the avatar immortal in the foundational game. Divine actions need no mana or worship. Movement and meditation experiences can still respond to world conditions.
- The first playable scenario opens directly in the basin. The starfall introduction, more detailed avatar, and meaningful anchors belong to later passes.

## Direct manipulation

Use one interaction grammar for every scale. Select a target, choose a verb and optional domain, review the preview, and resolve the planned change immediately or as a Great Work. The design verbs are Create, Destroy, Replace, Move, Copy, Reshape, Raise/Lower, Infuse, Influence and Restore. Point, brush and box come first. Line, connected region, surface and entity selection follow.

Brush settings may grow to include falloff, intensity, filters and more shapes. Results need legible previews and recoverable history. Choose work duration based on scope, complexity, world conditions, mastery and anchors once those inputs exist.

## Domains, meditation and consequences

Domains describe ways to affect the world. Earth, Water, Flame, Storm and Life/Nature are the initial concepts. Definitions describe compatible targets and reusable effects. Discovery and mastery should reward experimentation and unlock increasingly sophisticated interactions.

World time continues independently of avatar input. During meditation the world runs faster while the avatar withdraws from active control. Long projects should visibly change the landscape as they progress. Waking pauses the project and preserves completed changes. New activity in the region can invalidate outstanding work.

Environmental systems should feed into independent villagers and settlements. Villagers gather, grow food, work, build, age, remember notable events and react to divine activity. Settlement and technology development follow local resources, knowledge and needs, with a pre-industrial ceiling for the first release. Major events enter the World Chronicle.

## First release loop

Awaken, explore, manipulate, discover, influence, undertake a Great Work, observe the consequences, then return to direct control. The first milestone is a good feel for changing one block or reshaping a region. The [roadmap](ROADMAP.md) records which supporting systems are ready.
