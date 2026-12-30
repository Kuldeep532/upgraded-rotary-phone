# Jungle Survivor — Power, Survival and Sacrifice Standard

## Design principle

A power is one tool, not a universal answer. Every player must be able to survive, make progress and help others through observation, equipment, route planning, teamwork and resource management, whether they have superpowers or not.

This standard extends the existing player-first adventure design. It does not replace the established story, characters, powers or mission catalogue.

## Water and environmental survival

Water missions must have a clear purpose. Swimming is not a compulsory ritual and must never be inserted only to inconvenience a powered character.

Use water when the objective genuinely requires it:
- a marked, supervised swim route is an optional traversal challenge;
- an underwater search or cave route has a story-relevant objective and a safe return plan;
- a flood changes the available routes and requires evacuation, a raft, a bridge, a marked crossing or rescue equipment;
- a lost object or supply cache is reachable only through a designed water section;
- a rescue requires the player to choose between a safe bank-based rescue method and a properly prepared, explicitly marked game route.

Never imply that a superpower makes unknown or dangerous water safe. Teleportation and flight must not bypass every water objective: destinations can be blocked, submerged, unstable, unmarked or unsuitable for landing. If a power is unavailable, the mission must offer a legible equipment-based route.

Water gameplay should distinguish shallow, swim-depth and underwater areas. Where the game models swimming, provide readable state feedback for breath/air, stamina, current strength, exit direction and nearby safe points. Do not create an unavoidable drowning trap. The player must be able to identify the next safe action through accessible spoken and on-screen guidance.

## Survival without powers

Every mission must be completable by a no-power survivor using appropriate game systems. Powered characters must also sometimes rely on ordinary tools.

Situational equipment and skills include:
- rope, rescue line, climbing grips and marked ladders;
- life jacket, flotation aid, raft and safe-bank rescue equipment;
- first-aid kit, rescue blanket and transport crate;
- water flask, purifier, food portions and shelter;
- map, compass, field guide, radio and portable scanner;
- repair kit, bridge materials, vehicle or ranger transport;
- cover, observation, stealth, teamwork and route planning.

Equipment must have a clear use, readable availability and a fair way to obtain or replenish it. A mission must not silently require an item that the player had no reasonable opportunity to collect.

## Power restrictions that create decisions

Powers should be contextual rather than universally available:
- Guardian Teleport works only at approved marked crossings or rescue points. It cannot skip ordinary objectives, sealed spaces, underwater passages or team objectives.
- Guardian Flight works only where there is a valid, safe landing or rescue platform. It is not an automatic mission completion.
- Web and movement powers can be restricted by the environment, a mission device, a cooldown or a temporary energy drain.
- When a power is unavailable, explain why and immediately make the equipment-based alternative clear.
- A power restriction must never leave a player permanently stuck. Provide a safe route, checkpoint or recovery action that preserves mission progress.

## Sacrifice and meaningful consequences

The game should teach that gaining something can require giving something up. Consequences must be understandable, proportionate and connected to the player's decision.

### 1. Temporary energy sacrifice

A high-impact rescue or protective action may consume the relevant power charge or temporarily disable that ability. State the cost before confirmation. Show the remaining cooldown or recovery condition. Other movement and survival options remain available.

### 2. Resource sacrifice

A player may choose to give away a scarce supply, such as a clean-water flask, medical kit or emergency battery, to help a person or teammate. Explain what the player gives up and what alternative remains. Never consume a unique mandatory mission item without a replacement route.

### 3. Optional permanent sacrifice story

A rare, clearly labelled story decision may offer permanent retirement of one eligible, player-selected extra power in exchange for resolving a major crisis or gaining another meaningful story outcome.

Rules:
- This choice is optional, never required to finish the main campaign.
- Explain the exact power, what will be lost, what is gained and whether recovery is possible.
- Require a separate confirmation; never trigger permanent loss from a normal action button or a mistaken tap.
- Never remove a character's defining identity, Niharika's exclusive protector role, or another player's assigned ability.
- Never take away a power belonging to another account or teammate.
- Offer a non-sacrifice route with a genuine challenge, such as using equipment, spending resources, solving a route puzzle or coordinating help.
- Keep a save/checkpoint before the decision so the player can understand and review the choice without losing unrelated progress.

The game must not use surprise deletion, hidden costs, coercive countdowns or irreversible punishment as a substitute for meaningful storytelling.

## Learning outcomes

A mission should reward good judgement, not merely power use. A player can earn full-quality completion through a clever non-powered solution. Power use should be valuable when it fits the situation, and choosing not to use a power should never be treated as failure.

Possible lessons include:
- strength does not replace preparation;
- rescue is more important than speed;
- protect resources because someone else may need them;
- ask for help when a task exceeds the available equipment;
- accept a limitation and find another route;
- sometimes helping someone else matters more than keeping every advantage.

## Keep learning woven into the adventure

Do not create a separate compulsory training mode, lecture screen or long explanation sequence. The player should discover the lesson while completing the existing adventure.

Preserve the current mission structure:
- scene-level tips explain the practical lesson after a decision;
- optional field challenges and world activities add discovery without blocking the main objective;
- safer and riskier choices have understandable outcomes;
- a player can use a power or an ordinary tool when it fits the situation.

Where a mission already has a useful lesson, show a short, plain-language recap on its existing completion result. Do not add duplicate lesson screens to every scene. The recap should name the decision or skill learned, not lecture the player, and should never replace the story or action.

The eight existing campaign chapters, Endless Adventure, character roles, companion relationships and action missions remain intact. This is a supporting layer, not a genre change: Jungle Survivor remains a superhero-powered adventure with meaningful survival and learning.

## Accessibility and clarity

Every power restriction, resource cost, hazard, route change and sacrifice choice must be available in plain language to screen readers and visually. Use concise action labels, announce state changes, preserve focus, and provide an accessible confirmation with clear cancel and confirm actions. Do not rely on colour, animation or sound alone.

## Existing repository behaviour to preserve

The current procedural adventure source already includes optional supervised swimming and a dry route around the pool, plus safe-bank rescue choices for dangerous water. Keep that player choice. Do not convert every water scene into mandatory swimming.

The existing design also has marked-route teleportation, marked elevated flight, cooldowns and mission restrictions. Preserve those boundaries. This document sets the intended standard for extending them; it does not claim that every breath, stamina, equipment or permanent-sacrifice mechanic described here is already implemented in the running game.

## Completion criteria for implementation

A feature is complete only when:
1. it is connected to actual gameplay and not just described in a menu or document;
2. both powered and no-power paths can complete the relevant objective;
3. the player is told the reason for a restriction and the available alternative;
4. resources and power states persist correctly across checkpoints and relaunches;
5. sacrifice confirmation and cancellation work with touch and screen readers;
6. no mission can soft-lock because a power, item or route became unavailable;
7. the feature has been reviewed in solo and team contexts where applicable.

Do not claim release readiness until these behaviours have been tested in the actual Godot game.
