# Relay Forge
An original 2D Godot 4.8 salvage-drone crafting puzzle. Design an ordered modular machine instead of directing it manually. Recover three salvage from each of three channels in at most four sorties. A and C have hardness 1, B has hardness 2. Each sortie starts at A with power 1.

- Click module cards (or keys 1–4) to append to the chain; click a fitted slot to remove it; Clear empties it.
- ROUTE advances the active channel (A→B→C→A).
- BOOST increases the power of the next EXTRACT by one.
- FORK also extracts at the next channel on the next EXTRACT.
- EXTRACT collects up to its power, provided power meets the channel's hardness. BOOST and FORK reset after Extract; route remains until the sortie ends.
- Fit at most 5 parts and 7 power; the chain runs left-to-right when you click Launch or Space. Unused modifiers do nothing. All actual salvage remains between sorties.
- R/Restart resets the contract. No time pressure between launches.

Try the same parts in different orders: ROUTE, BOOST, FORK, EXTRACT collects B and C; EXTRACT, ROUTE, BOOST, FORK collects only A. Both fit 7 power.
A winning recipe: launch ROUTE→BOOST→FORK→EXTRACT twice for full B/C; then launch BOOST→EXTRACT→EXTRACT for full A. (A successful extract collects by its power.)

Open project.godot in Godot 4.8 and press F5. Web export: serve its extracted folder via a local static server (e.g. python -m http.server 8000). Linux export: run the provided executable. No additional art or audio assets; all artwork is original Godot procedural drawing. Godot's own notices are in GODOT_NOTICES.txt.
