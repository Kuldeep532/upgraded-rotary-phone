# Optional Hindu Wedding System

## Player experience
- The feature is optional and appears inside Profile and Settings.
- Only signed-in player accounts can send or accept proposals.
- A proposal is a private in-game request; the recipient must accept it themselves.
- A scheduled wedding is created only after acceptance.
- Starting the ceremony sends invitations to every player with a fresh online-presence heartbeat, regardless of team membership.
- Invited players can view the ceremony and send one blessing per wedding.
- The ceremony has seven sequential stages: welcome, varamala, sacred fire and prayers, saptapadi, mutual vows, guest blessings, and closing.
- The server only marks the ceremony complete after all seven stages and at least 60 seconds.
- The feature is a fictional in-game celebration, not a legal marriage, relationship service, or real-world commitment. It does not ask players for phone numbers, addresses, photos, or off-game contact details. No private chat or matchmaking is included.

## Accessibility and all-player comfort
- Controls use descriptive labels and normal focusable buttons.
- Wedding is optional; solo play, story, missions, team play and companions remain available.
- The ceremony copy is family-friendly and avoids adult content.
- Players can decline a proposal without penalty.

## Current implementation boundary
- The online proposal, consent, ceremony state, presence, invitations and blessings are backed by the Supabase function.
- The current game UI provides the ceremony stages as accessible text and buttons. A bespoke animated mandap, character outfits, fire/ritual animations, live guest seating, and audio/visual wedding presentation still need a separate art-and-gameplay pass.
- Online invitations reach players whose game has refreshed presence within 90 seconds. This requires the online game to keep sending presence heartbeats; currently the HUD sends them while the wedding panel is active, so invitations are not yet guaranteed to reach every player elsewhere in the game. A global heartbeat in the main online session is still needed.
- The initial wedding between specific named characters has not been seeded. Both actual player accounts must be identified and consented to; no deceased or absent person is silently treated as having accepted a proposal.
