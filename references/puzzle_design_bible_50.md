# Mind Trap — 50 Original Puzzles Design Bible

> **Internal Design Document (Answers & Solutions Kept Separate from Player-Facing UI)**
> - **Difficulty Distribution**: Easy (10: L1–L10), Medium (20: L11–L30), Hard (15: L31–L45), Expert (5: L46–L50).
> - **Total**: 50 Original Puzzles across Lateral Thinking, Logic, Pattern Recognition, Spatial Reasoning, Observation, Memory, Multi-Step Reasoning, Hidden Clues, Object Experimentation, and Unusual Interactions.

---

## EASY (Levels 1–10)

### Level 1 — Sleepy Owl
- **Difficulty**: Easy | **Category**: Lateral Thinking / Move
- **Question**: Wake up the sleepy owl!
- **Visual Scene**: Cozy Study Room (`bg_gameplay_room.png`) with golden morning sunbeams waiting behind closed red window curtains; owl perched on a stand; desk bell and teacup on table.
- **Interactive Objects**: `CurtainLeft` (drag horizontal), `CurtainRight` (drag horizontal), `BellProp` (tap distractor), `CupProp` (tap distractor).
- **Expected Interaction**: Slide curtains apart.
- **Correct Solution**: Drag either or both curtains open (`gap >= 110px`).
- **Why It Works**: Owls are nocturnal sleepers; bright morning sunlight wakes the owl while small noises or cold tea do not.
- **Hints**:
  1. The owl seems very cozy in the dim room.
  2. What usually wakes up a nocturnal creature in the morning?
  3. Look at the window curtains — try sliding them wide open!

### Level 2 — Hidden Key
- **Difficulty**: Easy | **Category**: Hidden Clues / Reveal + Combine
- **Question**: Open the locked treasure box!
- **Visual Scene**: Warm Library Alcove (`bg_library_nook.png`) with an ornate brass-locked chest on the mahogany table, a horseshoe magnet, and a potted succulent.
- **Interactive Objects**: `ChestProp` (target), `PlantProp` (draggable cover), `KeyProp` (hidden underneath plant), `MagnetProp` (draggable distractor).
- **Expected Interaction**: Move cover object, then drag key to lock.
- **Correct Solution**: Drag `PlantProp` aside to uncover `KeyProp`, then drop `KeyProp` onto `ChestProp`.
- **Why It Works**: Brass locks aren't magnetic; the real key is hidden beneath the pot.
- **Hints**:
  1. The key isn't sitting out in the open.
  2. One of the items on the desk might be hiding something underneath.
  3. Slide the potted plant aside, then bring the key to the keyhole!

### Level 3 — Fair Balance
- **Difficulty**: Easy | **Category**: Lateral Thinking / Move Away
- **Question**: Make both sides equal!
- **Visual Scene**: Tinkerer Woodshop (`bg_woodshop.png`) with a brass balance scale tilted left under a heavy red encyclopedia; an apple and feather sit on the bench.
- **Interactive Objects**: `BookProp` (draggable), `AppleProp` (draggable distractor), `FeatherProp` (draggable distractor).
- **Expected Interaction**: Remove the weight instead of adding lighter items.
- **Correct Solution**: Drag `BookProp` off the left pan while leaving the right pan empty (`0 = 0`).
- **Why It Works**: Neither the apple nor feather matches the book, but two empty pans are perfectly equal.
- **Hints**:
  1. Neither the apple nor the feather matches that heavy book.
  2. Equality doesn't always mean adding more weight.
  3. Try taking the heavy book off the left pan so both sides hold nothing!

### Level 4 — Warm Milk
- **Difficulty**: Easy | **Category**: Object Experimentation / Combine
- **Question**: Warm up the glass of cold milk!
- **Visual Scene**: Sunny Kitchen Counter (`bg_kitchen.png`) with warm morning tile light; a frosted milk glass, wooden spoon, ice cube, and lit brass tea candle.
- **Interactive Objects**: `milk_glass` (draggable), `candle` (heat source), `ice_cube` (distractor), `spoon` (tap distractor).
- **Expected Interaction**: Drag milk onto flame source.
- **Correct Solution**: Drop `milk_glass` onto `candle` to warm the milk (`warm` state).
- **Why It Works**: Heat warms cold milk; stirring or ice keeps it cold.
- **Hints**:
  1. Stirring alone won't raise the temperature.
  2. Look for something on the counter that gives off heat.
  3. Drag the cold milk glass over the glowing candle flame!

### Level 5 — Thirsty Sprout
- **Difficulty**: Easy | **Category**: Object Experimentation / Combine
- **Question**: Help the tiny sprout bloom!
- **Visual Scene**: Garden Veranda (`bg_garden.png`) with fresh green sunlight; a drooping terracotta sprout pot, blue watering can, salt shaker, and garden shears.
- **Interactive Objects**: `sprout` (target), `watering_can` (draggable), `salt_shaker` (wrong), `shears` (wrong).
- **Expected Interaction**: Water the plant.
- **Correct Solution**: Drag `watering_can` onto `sprout` to bloom the flower.
- **Why It Works**: Water nourishes a dry seedling, whereas salt or shears harm it.
- **Hints**:
  1. The soil in the pot looks completely dry.
  2. Pick the tool that gives plants what they need to grow.
  3. Drag the blue watering can onto the sprout pot!

### Level 6 — Broken Gear
- **Difficulty**: Easy | **Category**: Spatial Reasoning / Rotate
- **Question**: Align the golden gear with the UP arrow!
- **Visual Scene**: Tinkerer Woodshop (`bg_woodshop.png`) with warm overhead lamp; a clockwork plate with an UP indicator arrow and a notched brass gear tilted at `270°`.
- **Interactive Objects**: `gear_main` (tap-to-rotate by `90°`), `arrow_sign` (visual guide).
- **Expected Interaction**: Rotate gear until notch points straight up.
- **Correct Solution**: Tap `gear_main` once (`270° -> 0°`).
- **Why It Works**: Mechanical rotation aligns the red keyway tooth with the upward guide mark.
- **Hints**:
  1. Notice the red tooth notch on the brass gear.
  2. Tapping the gear turns it clockwise in quarter-turns.
  3. Rotate the gear until its red notch points straight up toward the arrow!

### Level 7 — Firefly Jar
- **Difficulty**: Easy | **Category**: Observation / Multi-Tap
- **Question**: Tap ONLY the 3 glowing fireflies!
- **Visual Scene**: Twilight Garden (`bg_garden.png` with dusk glow) with 3 green-glowing fireflies and 2 red-striped hornets hovering above the table.
- **Interactive Objects**: `firefly_1`, `firefly_2`, `firefly_3` (tap goals), `hornet_1`, `hornet_2` (tap penalties).
- **Expected Interaction**: Selective tapping using visual color/glow cues.
- **Correct Solution**: Tap all 3 glowing fireflies without tapping hornets.
- **Why It Works**: Fireflies glow warm green-yellow; hornets have red warning stripes.
- **Hints**:
  1. Look closely at which insects are glowing softly.
  2. Avoid anything with angry red stripes!
  3. Tap the three green-glowing fireflies to complete the set!

### Level 8 — Odd Shell Out
- **Difficulty**: Easy | **Category**: Observation / Pattern Recognition
- **Question**: Tap the seashell that doesn't belong!
- **Visual Scene**: Coastal Boardwalk Picnic (`bg_beach.png`) with 4 pastel shells on the sunlit boards: three show `4` pearls each, one shows `5` pearls.
- **Interactive Objects**: `shell_1` (`4`), `shell_2` (`4`), `shell_3` (`5` — solution), `shell_4` (`4`).
- **Expected Interaction**: Count details carefully and tap the outlier.
- **Correct Solution**: Tap `shell_3`.
- **Why It Works**: Three shells match identically with 4 pearls; `shell_3` breaks the pattern with 5.
- **Hints**:
  1. All four are seashells, so look at their small markings.
  2. Try counting the tiny pearls tucked inside each shell.
  3. Tap the one shell that holds a different number of pearls!

### Level 9 — Paint Mix
- **Difficulty**: Easy | **Category**: Object Experimentation / Multi-Step Combine
- **Question**: Mix green paint for the frog sketch!
- **Visual Scene**: Art Studio (`bg_art_studio.png`) with an empty mixing bowl, Blue, Yellow, Red, and White paint tubes, and an uncolored frog card.
- **Interactive Objects**: `palette` (target), `tube_blue` (draggable), `tube_yellow` (draggable), `tube_red` (wrong), `tube_white` (wrong).
- **Expected Interaction**: Combine primary colors in two steps.
- **Correct Solution**: Drop `tube_blue` into `palette`, then drop `tube_yellow` into `palette` (or vice versa — support either order!).
- **Why It Works**: Blue + Yellow pigments mix into Green!
- **Hints**:
  1. Look at the tubes — there is no pre-made green tube!
  2. Which two primary colors blend together to make green?
  3. Drop both the Blue and Yellow paint tubes into the mixing bowl!

### Level 10 — Quiet the Clock
- **Difficulty**: Easy | **Category**: Unusual Interaction / Hold
- **Question**: Silence the ringing alarm without breaking it!
- **Visual Scene**: Cozy Music Parlor (`bg_music_parlor.png`) with a vibrating brass alarm clock, toy mallet, scissors, and large top snooze button.
- **Interactive Objects**: `snooze_btn` (hold 1.0s), `alarm_clock` (tap warning), `mallet` (wrong), `scissors` (wrong).
- **Expected Interaction**: Long-press/hold instead of quick tapping or smashing.
- **Correct Solution**: Press and hold `snooze_btn` for 1.0 second until it clicks off.
- **Why It Works**: Quick taps bounce off; holding engages the mechanical snooze latch gently.
- **Hints**:
  1. Using a hammer or scissors would damage the clock!
  2. Tapping quickly isn't enough to latch the snooze button.
  3. Press and HOLD the snooze button on top for a full second!

---

## MEDIUM (Levels 11–30)

### Level 11 — Musical Pipes
- **Difficulty**: Medium | **Category**: Pattern Recognition / Sequence
- **Question**: Play the organ pipes from HIGHEST pitch to LOWEST pitch!
- **Visual Scene**: Music Parlor (`bg_music_parlor.png`) with 4 brass organ pipes of clearly distinct lengths (`XL`, `M`, `S`, `L`) arranged out of order.
- **Interactive Objects**: `pipe_s`, `pipe_m`, `pipe_l`, `pipe_xl` (sequence tap).
- **Expected Interaction**: Apply acoustic length-to-pitch reasoning in sequence.
- **Correct Solution**: Tap `pipe_s -> pipe_m -> pipe_l -> pipe_xl` (shortest to longest).
- **Why It Works**: Shorter air columns vibrate faster and produce higher musical pitches.
- **Hints**:
  1. Think about how wind instruments make high vs. low notes.
  2. Shorter pipes vibrate faster than long pipes.
  3. Tap the shortest pipe first and work up to the longest!

### Level 12 — Detective's Map
- **Difficulty**: Medium | **Category**: Hidden Clues / Lens Hover + Dials
- **Question**: Use the lens to uncover the 3-digit secret code!
- **Visual Scene**: Study Room (`bg_gameplay_room.png`) with a dusty treasure map, brass magnifying glass, and 3 rotating number dials (`dial_1`, `dial_2`, `dial_3`).
- **Interactive Objects**: `magnifier` (draggable hover-reveal tool), `clue_a` (`4`), `clue_b` (`2`), `clue_c` (`7`), `dial_1`, `dial_2`, `dial_3` (cycle `0–9`).
- **Expected Interaction**: Sweep lens over map to read hidden digits, then set dials.
- **Correct Solution**: Reveal `4`, `2`, `7` on the map using `magnifier`, then set `dial_1=4`, `dial_2=2`, `dial_3=7`.
- **Why It Works**: Invisible faint ink appears under the magnifier lens (`reveal_on_hover_tool_id`).
- **Hints**:
  1. The map looks blank until you inspect it closely.
  2. Drag the magnifying glass slowly across the parchment map.
  3. Read the three revealed digits from left to right and dial them in!

### Level 13 — Sunbeam Relay
- **Difficulty**: Medium | **Category**: Spatial Reasoning / Rotate
- **Question**: Align both mirrors to bounce starlight into the crystal!
- **Visual Scene**: Attic Observatory (`bg_observatory.png`) with a starlight emitter on top-left, Mirror 1 (top-right), Mirror 2 (bottom-right), and Crystal Core (bottom-left).
- **Interactive Objects**: `mirror_1` (rotates in `45°` steps, target `135°`), `mirror_2` (rotates in `45°` steps, target `45°`), `crystal_core`.
- **Expected Interaction**: Orient both angled mirrors so beam reflects cleanly.
- **Correct Solution**: Rotate `mirror_1` to `135°` (`\`) and `mirror_2` to `45°` (`/`).
- **Why It Works**: Horizontal beam hits `\` downwards, then `/` reflects it left into the crystal.
- **Hints**:
  1. Follow the path from the top-left beam to the bottom-left crystal.
  2. Each mirror turns in 45-degree increments when tapped.
  3. Angle the top-right mirror to bounce down, and the bottom-right mirror to bounce left!

### Level 14 — Snack Thief
- **Difficulty**: Medium | **Category**: Observation / Reveal + Tap
- **Question**: Who secretly ate the chocolate cookie?
- **Visual Scene**: Sunny Kitchen (`bg_kitchen.png`) with 3 suspects (`Toy Robot`, `Garden Gnome`, `Plush Bear`), an empty cookie jar, and a cloth napkin covering the bear's plate.
- **Interactive Objects**: `napkin` (draggable cover), `crumbs` (hidden under napkin), `bear` (suspect), `robot` (suspect), `gnome` (suspect).
- **Expected Interaction**: Investigate evidence before accusing.
- **Correct Solution**: Drag `napkin` away to reveal `crumbs` near `bear`, then tap `bear`.
- **Why It Works**: Guessing blindly triggers wrong feedback; uncovering the napkin proves the bear hid the crumbs.
- **Hints**:
  1. Don't guess blindly — look for physical evidence on the counter.
  2. One suspect is hiding something under a cloth napkin.
  3. Slide the napkin aside to spot the cookie crumbs, then tap the culprit!

### Level 15 — Short Circuit
- **Difficulty**: Medium | **Category**: Object Experimentation / Connect
- **Question**: Power the green LED safely without blowing the fuse!
- **Visual Scene**: Science Lab (`bg_science_lab.png`) with a Battery `+`, Broken Fuse, Safe Resistor, Green LED, and Power Switch.
- **Interactive Objects**: `battery`, `fuse` (bad path), `resistor`, `led`, `power_switch`.
- **Expected Interaction**: Wire safe path and switch on.
- **Correct Solution**: Connect `battery -> resistor -> led` and tap `power_switch` (avoiding `fuse`).
- **Why It Works**: Routing through the intact resistor completes a safe circuit.
- **Hints**:
  1. Look closely at the fuse — its filament is snapped!
  2. Current needs an unbroken, safe path through the resistor.
  3. Wire Battery → Resistor → LED, then tap the Power Switch!

### Level 16 — Memory Tiles
- **Difficulty**: Medium | **Category**: Memory / Sequence
- **Question**: Tap Blue, then Gold, then Green after they hide!
- **Visual Scene**: Art Studio (`bg_art_studio.png`) with 4 paint tiles (`Red`, `Gold`, `Blue`, `Green`) that display their colors for 3.0 seconds before flipping face-down.
- **Interactive Objects**: `tile_blue`, `tile_gold`, `tile_green`, `tile_red` (memory-hidden).
- **Expected Interaction**: Memorize positions during preview, then tap in prompt order.
- **Correct Solution**: Wait for flip (or memorize), then tap `tile_blue -> tile_gold -> tile_green`.
- **Why It Works**: Short-term spatial memory recalls which tile held each color.
- **Hints**:
  1. Watch carefully during the first 3 seconds before the tiles turn over!
  2. Remember the order asked in the banner: Blue, Gold, Green.
  3. Tap the Restart button if you want another peek at the starting colors!

### Level 17 — Bookworm's Shelf
- **Difficulty**: Medium | **Category**: Logical Reasoning / Arrange
- **Question**: Shelf the books from OLDEST to NEWEST!
- **Visual Scene**: Library Alcove (`bg_library_nook.png`) with 3 slots (`Oldest`, `Middle`, `Newest`) and 3 colorful books marked `1998`, `1985`, `1992`.
- **Interactive Objects**: `book_1985`, `book_1992`, `book_1998` (draggable), `slot_1`, `slot_2`, `slot_3`.
- **Expected Interaction**: Chronological sorting into slots.
- **Correct Solution**: Place `book_1985 -> slot_1`, `book_1992 -> slot_2`, `book_1998 -> slot_3`.
- **Why It Works**: `1985 < 1992 < 1998` arranges the volumes chronologically.
- **Hints**:
  1. Check the publication year printed on each book cover.
  2. Earlier years belong on the left; later years on the right.
  3. Order them 1985, then 1992, then 1998!

### Level 18 — Shadow Match
- **Difficulty**: Medium | **Category**: Spatial Reasoning / Rotate + Arrange
- **Question**: Rotate and fit each wooden block into its shadow!
- **Visual Scene**: Attic Observatory (`bg_observatory.png`) with 3 dark shadow slots (`Square`, `Star`, `Crescent`) and 3 wooden shapes (`Crescent` rotated `180°`).
- **Interactive Objects**: `shape_sq`, `shape_star`, `shape_crescent` (rotatable + draggable), 3 shadow slots.
- **Expected Interaction**: Rotate tilted shape to match orientation, then drop all 3 into matching slots.
- **Correct Solution**: Rotate `shape_crescent` to `0°`, and place all 3 shapes in their matching slots.
- **Why It Works**: Spatial orientation must match the silhouette before snapping cleanly.
- **Hints**:
  1. Two shapes already face the right way, but one is upside down!
  2. Tap the Crescent block to rotate it before dropping it.
  3. Match Square → Square, Star → Star, and upright Crescent → Crescent!

### Level 19 — Safe Crossing
- **Difficulty**: Medium | **Category**: Multi-Step / Move + Draw Path
- **Question**: Guide the ladybug across to the daisy safely!
- **Visual Scene**: Garden Veranda (`bg_garden.png`) with a Ladybug (left), Daisy (right), wide Mud Puddle in the middle, and a large dry Oak Leaf nearby.
- **Interactive Objects**: `ladybug` (path start), `daisy` (path end), `puddle` (avoid hazard), `oak_leaf` (draggable bridge).
- **Expected Interaction**: Build a bridge first, then draw a path.
- **Correct Solution**: Step 0: Drag `oak_leaf` onto `puddle` (`bridged`); Step 1: Draw path from `ladybug` across the leaf to `daisy`.
- **Why It Works**: Drawing straight across hits the mud; placing the leaf creates a safe crossing.
- **Hints**:
  1. The mud puddle blocks a direct path right down the middle.
  2. Look for something sturdy and dry on the garden table.
  3. Drag the oak leaf over the puddle first, then draw your path across it!

### Level 20 — Salty Float
- **Difficulty**: Medium | **Category**: Object Experimentation / Multi-Step
- **Question**: Make the sunken egg float to the top!
- **Visual Scene**: Science Lab (`bg_science_lab.png`) with a tall water beaker (egg at bottom), Salt Jar, Stirring Spoon, Glass Marble, and Ice Cube.
- **Interactive Objects**: `beaker` (target), `salt_jar`, `spoon`, `marble` (wrong), `ice_cube` (wrong).
- **Expected Interaction**: Increase water density by adding and dissolving salt.
- **Correct Solution**: Step 0: Drop `salt_jar` onto `beaker`; Step 1: Drop/tap `spoon` onto `beaker` to dissolve salt -> egg floats!
- **Why It Works**: Salty water is denser than fresh water, giving the egg buoyancy.
- **Hints**:
  1. Adding a heavy marble won't lift the egg.
  2. How can you make the water itself denser so the egg rises?
  3. Pour the salt jar into the beaker, then stir with the spoon!

### Level 21 — Locked Diary
- **Difficulty**: Medium | **Category**: Hidden Clues / Multi-Step + Dials
- **Question**: Unlock Leo's 3-color gem diary!
- **Visual Scene**: Study Room (`bg_gameplay_room.png`) with a locked diary having 3 color gem dials, a coffee mug, a closed book, and a pencil cup.
- **Interactive Objects**: `mug` (covers `clue_red`), `cup` (covers `clue_gold`), `book` (tap/slide reveals `clue_blue`), `gem_1`, `gem_2`, `gem_3` (cycle `Red/Blue/Gold/Green`).
- **Expected Interaction**: Uncover all 3 color clues around the desk, then match gem dials.
- **Correct Solution**: Move `mug` & `cup` and open/move `book` to read `1=Red, 2=Blue, 3=Gold`, then set `gem_1=Red`, `gem_2=Blue`, `gem_3=Gold`.
- **Why It Works**: Environmental clues hidden around the study encode the 3-gem lock.
- **Hints**:
  1. Check under and behind the clutter on Leo's desk.
  2. Drag the mug, the book, and the pencil cup out of the way.
  3. Match the three gem dials to Red, Blue, and Gold!

### Level 22 — Balance the Potion
- **Difficulty**: Medium | **Category**: Logical Reasoning / Weights
- **Question**: Balance the left 10g weight using two potion flasks!
- **Visual Scene**: Science Lab (`bg_science_lab.png`) with a scale showing `10g` fixed on left, 2 right-pan slots, and 4 flasks (`2g`, `3g`, `5g`, `7g`).
- **Interactive Objects**: `flask_2`, `flask_3`, `flask_5`, `flask_7` (draggable weights), `right_slot_1`, `right_slot_2`.
- **Expected Interaction**: Arithmetic weight matching.
- **Correct Solution**: Place `flask_3` (`3g`) and `flask_7` (`7g`) in the two right-pan slots (`3 + 7 = 10`).
- **Why It Works**: Among `{2, 3, 5, 7}`, only `3 + 7` sums to `10` with two distinct flasks.
- **Hints**:
  1. The left pan holds exactly 10 grams.
  2. You have two slots on the right pan — pick two flasks whose weights add to 10!
  3. Combine the 3g and 7g flasks on the right side!

### Level 23 — Midnight Lighthouse
- **Difficulty**: Medium | **Category**: Pattern Recognition / Connect
- **Question**: Link the buoys to the lighthouse in 1 → 2 → 3 → 4 star order!
- **Visual Scene**: Coastal Boardwalk (`bg_beach.png` at twilight) with 3 numbered star buoys (`1★`, `2★`, `3★`), a decoy rock (`0★`), and a Lighthouse (`4★`).
- **Interactive Objects**: `buoy_1`, `buoy_2`, `buoy_3`, `lighthouse`, `rock_0` (connectable nodes).
- **Expected Interaction**: Wire nodes sequentially without connecting the decoy rock.
- **Correct Solution**: Connect `buoy_1 -> buoy_2`, `buoy_2 -> buoy_3`, `buoy_3 -> lighthouse`.
- **Why It Works**: Progressive star count guides the beacon route safely past the rock.
- **Hints**:
  1. Leave the 0-star rock unconnected!
  2. Start from the 1-star buoy and climb upward.
  3. Connect 1★ → 2★ → 3★ → Lighthouse (4★)!

### Level 24 — Melt the Frost
- **Difficulty**: Medium | **Category**: Object Experimentation / Multi-Step
- **Question**: Free the strawberry frozen inside the ice block!
- **Visual Scene**: Sunny Kitchen (`bg_kitchen.png`) with a frozen ice block containing a strawberry, cold kettle on a burner knob, toy fan, and hammer.
- **Interactive Objects**: `burner_knob` (tap to turn stove ON), `kettle` (draggable), `ice_block` (target), `fan` (wrong), `hammer` (wrong).
- **Expected Interaction**: Boil water first, then pour onto ice.
- **Correct Solution**: Step 0: Tap `burner_knob` to heat `kettle`; Step 1: Drag hot `kettle` onto `ice_block` to melt it.
- **Why It Works**: Cold water from an unheated kettle won't melt solid ice quickly; heating it first melts the ice safely.
- **Hints**:
  1. The hammer could crush the berry, and the fan only blows cold air!
  2. The kettle is cold right now — look at the stove knob beside it.
  3. Tap the burner knob to heat the kettle, then pour it onto the ice block!

### Level 25 — Pattern Bridge
- **Difficulty**: Medium | **Category**: Pattern Recognition / Arrange
- **Question**: Fill the 2 missing tiles to complete the mosaic!
- **Visual Scene**: Art Studio (`bg_art_studio.png`) showing a 5-tile pattern bar `[Red-Tri] [Blue-Sq] [Gold-Cir] [ ? ] [ ? ]` and 3 spare tiles (`Red-Tri`, `Blue-Sq`, `Green-Star`).
- **Interactive Objects**: `slot_4`, `slot_5`, `spare_red_tri`, `spare_blue_sq`, `spare_green_star`.
- **Expected Interaction**: Deduce repeating 3-item cycle `[R-Tri, B-Sq, G-Cir]`.
- **Correct Solution**: Drop `spare_red_tri` into `slot_4` and `spare_blue_sq` into `slot_5`.
- **Why It Works**: The repeating 3-cycle continues with item 1 (Red Triangle) and item 2 (Blue Square).
- **Hints**:
  1. Look at the first three tiles as a repeating rhythm.
  2. Red Triangle → Blue Square → Gold Circle repeats from the start!
  3. Place Red Triangle in slot 4 and Blue Square in slot 5!

### Level 26 — Upside-Down Note
- **Difficulty**: Medium | **Category**: Lateral Thinking / Rotate + Dials
- **Question**: Read the receipt properly and enter the true total!
- **Visual Scene**: Study Room (`bg_gameplay_room.png`) with a café receipt sitting upside down (`180°`) showing `"06"`, with a tiny `"TOP ^"` arrow, plus 2 digit dials (`0–9`).
- **Interactive Objects**: `receipt_note` (tap-to-rotate `180°`), `dial_tens`, `dial_ones`.
- **Expected Interaction**: Flip receipt right-side-up to read `"90"` instead of `"06"`.
- **Correct Solution**: Rotate `receipt_note` (`180° -> 0°`) so `"06"` reads `"90"`, then set `dial_tens=9`, `dial_ones=0`.
- **Why It Works**: Rotationally symmetric digits `6` and `9` flip values when upside down; the `"TOP ^"` mark proves it was inverted.
- **Hints**:
  1. Look at the tiny "TOP" arrow printed at the bottom of the paper!
  2. Tap the receipt note to flip it right-side-up.
  3. Upside-down "06" becomes "90" — enter 9 and 0 on the dials!

### Level 27 — Silent Metronome
- **Difficulty**: Medium | **Category**: Memory / Sequence
- **Question**: Repeat the 4-beat bell flash pattern!
- **Visual Scene**: Music Parlor (`bg_music_parlor.png`) with 3 brass desk bells (`Left`, `Center`, `Right`) that flash in a 4-beat pattern (`Left -> Right -> Center -> Left`) at start.
- **Interactive Objects**: `bell_left`, `bell_center`, `bell_right` (sequence tap after memory flash).
- **Expected Interaction**: Watch 4-step flash, then replay exact rhythm order.
- **Correct Solution**: Tap `bell_left -> bell_right -> bell_center -> bell_left`.
- **Why It Works**: Visual sequence memory across 4 beats with a repeat element (`Left` twice).
- **Hints**:
  1. Watch the glowing flashes carefully right when the level starts.
  2. Notice the first and last beats use the same bell!
  3. Tap Left → Right → Center → Left!

### Level 28 — Two-Key Vault
- **Difficulty**: Medium | **Category**: Multi-Step / Reveal + Rotate + Combine
- **Question**: Open the twin-lock workshop vault!
- **Visual Scene**: Tinkerer Woodshop (`bg_woodshop.png`) with a twin-lock safe (`Silver Lock` + `Gold Lock`), a Silver Key on the bench, and a latched Toolbox with a rusty Valve (`90°`).
- **Interactive Objects**: `silver_key`, `vault`, `valve` (rotate to `0°`), `toolbox`, `gold_key` (hidden inside `toolbox` until valve turns).
- **Expected Interaction**: Use Silver Key, rotate valve to unlock toolbox, retrieve Gold Key, unlock Gold Lock.
- **Correct Solution**: Drop `silver_key` on `vault`; rotate `valve` to `0°` revealing `gold_key`; drop `gold_key` on `vault`.
- **Why It Works**: Multi-step mechanical gating combines key-finding, rotation, and twin unlocks.
- **Hints**:
  1. You already have the Silver Key — start with that lock!
  2. The Gold Key is locked inside the toolbox with the rusty wheel valve.
  3. Turn the valve upright to reveal the Gold Key, then use it on the vault!

### Level 29 — Constellation Map
- **Difficulty**: Medium | **Category**: Observation / Draw Path
- **Question**: Trace the Big Dipper stars in one smooth stroke!
- **Visual Scene**: Attic Observatory (`bg_observatory.png`) with 5 bright golden stars forming a dipper ladle, 2 dim decoy stars, and a red shooting meteor in the middle.
- **Interactive Objects**: `star_1` (start), `star_2`, `star_3`, `star_4` (waypoints), `star_5` (end), `meteor` (avoid).
- **Expected Interaction**: Draw continuous path passing all 5 bright stars while dodging meteor.
- **Correct Solution**: Draw one stroke from `star_1` through `star_2`, `star_3`, `star_4` to `star_5` without hitting `meteor`.
- **Why It Works**: Combines star-chart observation with continuous path drawing.
- **Hints**:
  1. Connect the 5 bright golden stars, ignoring the dim blue ones.
  2. Steer clear of the red meteor!
  3. Draw one unbroken line from the handle tip through all 5 golden stars!

### Level 30 — Magnet Fishing
- **Difficulty**: Medium | **Category**: Object Experimentation / Combine + Reveal
- **Question**: Rescue the brass compass from the deep tidepool!
- **Visual Scene**: Coastal Boardwalk (`bg_beach.png`) with a deep tidepool holding a sunk compass, a wooden rod, coil of string, and a horseshoe magnet.
- **Interactive Objects**: `tidepool` (target), `string`, `magnet`, `rod` (combine parts), `compass` (hidden/revealed on rescue).
- **Expected Interaction**: Craft a magnet fishing line, then dip it into the tidepool.
- **Correct Solution**: Step 0: Combine `string` + `magnet` -> `"magnet_line"`; Step 1: Drop `magnet` onto `tidepool` to pull out the compass!
- **Why It Works**: The pool is too deep to reach; attaching string lowers the magnet down.
- **Hints**:
  1. Your hand can't reach the bottom of the deep tidepool.
  2. How can you lower the magnet all the way down?
  3. Tie the string onto the magnet first, then drop the magnet into the tidepool!

---

## HARD (Levels 31–45)

### Level 31 — Alchemist's Scale
- **Difficulty**: Hard | **Category**: Logical Deduction / Experiment
- **Question**: Find the ONE heavier gold coin and place it on the pedestal!
- **Visual Scene**: Science Lab (`bg_science_lab.png`) with 3 identical coins (`Coin A`, `Coin B`, `Coin C`), a live 2-pan comparison scale, and a Golden Pedestal slot.
- **Interactive Objects**: `coin_a` (`weight=1`), `coin_b` (`weight=1`), `coin_c` (`weight=2`), `pan_left`, `pan_right`, `pedestal` (target slot).
- **Expected Interaction**: Experiment on the balance scale to identify the heavy counterfeit/pure coin, then place it on pedestal.
- **Correct Solution**: Weigh coins on the live scale to discover `coin_c` tips down against `coin_a`/`coin_b`, then drop `coin_c` onto `pedestal`.
- **Why It Works**: Only empirical weighing distinguishes identical-looking weights without guessing.
- **Hints**:
  1. All three coins look identical — don't guess!
  2. Place any two coins on the left and right scale pans to compare them.
  3. Once you see which coin tilts the scale down, place it on the Golden Pedestal!

### Level 32 — Three Switches
- **Difficulty**: Hard | **Category**: Logical Deduction / Coupled State
- **Question**: Turn ON only Lamps 1 and 4 (keep 2 and 3 OFF)!
- **Visual Scene**: Tinkerer Woodshop (`bg_woodshop.png`) with 4 numbered lamps (`1, 2, 3, 4` all OFF) and 3 coupled toggle switches (`A: 1&2`, `B: 2&3`, `C: 3&4`).
- **Interactive Objects**: `switch_a`, `switch_b`, `switch_c` (toggles), `lamp_1..4` (state indicators).
- **Expected Interaction**: Deduce XOR parity combination across coupled switches.
- **Correct Solution**: Toggle all three switches (`A`, `B`, `C`, odd number of flips each) -> `[ON, OFF, OFF, ON]`.
- **Why It Works**: `A(1,2) ⊕ B(2,3) ⊕ C(3,4) = (1,4)` because Lamps `2` and `3` are each toggled twice!
- **Hints**:
  1. Flipping a switch twice cancels itself out, so each switch only needs to be ON or OFF once.
  2. Lamps 2 and 3 sit between two switches each!
  3. Activate Switch A, Switch B, AND Switch C so the middle two lamps cancel out!

### Level 33 — Color Filter Prism
- **Difficulty**: Hard | **Category**: Object Experimentation / Optics
- **Question**: Shine PURPLE light onto the hidden canvas!
- **Visual Scene**: Art Studio (`bg_art_studio.png`) with a white spotlight beam passing through 2 filter slots (`Slot 1`, `Slot 2`) toward a blank canvas, plus Red, Blue, Yellow, and Green lenses.
- **Interactive Objects**: `lens_red`, `lens_blue`, `lens_yellow`, `lens_green` (draggable), `filter_slot_1`, `filter_slot_2`.
- **Expected Interaction**: Combine additive/filter color pair in beam slots.
- **Correct Solution**: Place `lens_red` and `lens_blue` in the two filter slots (either order) to cast Purple light and reveal the painting!
- **Why It Works**: Red + Blue combine to produce Purple light.
- **Hints**:
  1. There is no purple glass lens on the table.
  2. The spotlight passes through TWO filter slots in sequence!
  3. Place the Red lens and Blue lens into the two filter slots together!

### Level 34 — Clockmaker's Riddle
- **Difficulty**: Hard | **Category**: Logical Reasoning / Rotate
- **Question**: Set the clock to 3 hours after a quarter to six!
- **Visual Scene**: Music Parlor (`bg_music_parlor.png`) with an ornate wall clock face (`12, 3, 6, 9` markers), rotatable Hour Hand (`30°` steps) and Minute Hand (`90°` steps).
- **Interactive Objects**: `hour_hand` (starts `12:00`, target `240°` = `8`), `minute_hand` (starts `12:00`, target `270°` = `45`).
- **Expected Interaction**: Solve time riddle (`5:45 + 3h = 8:45`) and rotate both hands accurately.
- **Correct Solution**: Rotate `hour_hand` to `8` (`240°`) and `minute_hand` to `9` (`270°` = `:45`).
- **Why It Works**: "Quarter to six" is `5:45`, not `6:15`; adding 3 hours yields `8:45`.
- **Hints**:
  1. First work out what time "a quarter to six" means (15 minutes BEFORE 6).
  2. Add 3 hours to 5:45!
  3. Point the Hour hand to 8 and the Minute hand to 9 (45 minutes)!

### Level 35 — Encrypted Book
- **Difficulty**: Hard | **Category**: Hidden Clues / Lens + Sequence
- **Question**: Unlock the tome by tapping the 4 seals in numeric order!
- **Visual Scene**: Library Alcove (`bg_library_nook.png`) with a UV Flashlight and a leather tome featuring 4 brass seals (`Owl`, `Moon`, `Key`, `Crown`).
- **Interactive Objects**: `uv_lamp` (hover-reveal tool), `seal_owl` (`2`), `seal_moon` (`4`), `seal_key` (`1`), `seal_crown` (`3`).
- **Expected Interaction**: Scan all 4 seals with UV lamp to discover hidden numbers, then tap `1 -> 2 -> 3 -> 4`.
- **Correct Solution**: Scan seals (`Key=1, Owl=2, Crown=3, Moon=4`), then tap `seal_key -> seal_owl -> seal_crown -> seal_moon`.
- **Why It Works**: UV light reveals invisible ink indices dictating the tap sequence.
- **Hints**:
  1. Each brass seal has a hidden number beside it that only UV light shows.
  2. Drag the UV flashlight over all four seals to read their numbers 1–4.
  3. Tap them in order: Key (1) → Owl (2) → Crown (3) → Moon (4)!

### Level 36 — Mint Tea Ceremony
- **Difficulty**: Hard | **Category**: Multi-Step Reasoning / Process Order
- **Question**: Brew mint tea in the proper culinary order!
- **Visual Scene**: Sunny Kitchen (`bg_kitchen.png`) with an empty ceramic Teacup, Tea Bag, Hot Kettle, Fresh Mint Sprig, and Ice Cube.
- **Interactive Objects**: `teacup`, `tea_bag`, `kettle`, `mint`, `ice_cube` (wrong).
- **Expected Interaction**: Dry tea bag in cup -> pour hot water -> steep/garnish mint.
- **Correct Solution**: Step 0: Drop `tea_bag` into `teacup`; Step 1: Drop `kettle` onto `teacup`; Step 2: Drop `mint` onto `teacup`.
- **Why It Works**: Pouring water before the bag splashes; adding mint last preserves aroma!
- **Hints**:
  1. Never add ice to hot brewed tea!
  2. Put the dry tea bag in the cup before pouring hot water over it.
  3. Order: Tea Bag → Hot Kettle → Fresh Mint!

### Level 37 — Maze of Mirrors
- **Difficulty**: Hard | **Category**: Spatial Reasoning / Multi-Rotate
- **Question**: Route the laser around the asteroid through all 3 mirrors!
- **Visual Scene**: Attic Observatory (`bg_observatory.png`) with top-left emitter, blocking asteroid in center, 3 mirrors (`M1`, `M2`, `M3`), and top-right Star Core.
- **Interactive Objects**: `mirror_1`, `mirror_2`, `mirror_3` (45° step rotation), `asteroid` (fixed blocker).
- **Expected Interaction**: Align 3 sequential reflection angles simultaneously.
- **Correct Solution**: Rotate `mirror_1=135°` (down), `mirror_2=45°` (right past asteroid), `mirror_3=135°` (up to Star Core).
- **Why It Works**: Forms a clean U-shaped bypass around the central asteroid.
- **Hints**:
  1. The asteroid blocks a straight top-row shot, so bounce the beam under it!
  2. M1 sends the beam down to M2, M2 sends it right under the asteroid to M3, and M3 sends it up!
  3. Match M1 (`\`), M2 (`/`? Wait: down -> right is `\`, up -> right? Let's trace exact vector reflection in code!).
  *(Let's make sure the drawn laser angles match exact optical reflection! Downward ray hitting `\` (`135°` normal) reflects RIGHT! Let's encode exact visual `/` and `\` lines in `PuzzleObjectNode` for `"mirror"` so `45°` = `/` and `135°` = `\` matches real physics!)*

### Level 38 — Memory Melody
- **Difficulty**: Hard | **Category**: Memory / Pattern Sequence
- **Question**: Replay the 5-note xylophone tune from memory!
- **Visual Scene**: Music Parlor (`bg_music_parlor.png`) with 4 colorful xylophone keys (`Green`, `Red`, `Blue`, `Yellow`) that flash and chime a 5-note melody (`Green -> Red -> Blue -> Green -> Yellow`) at start.
- **Interactive Objects**: `xylo_green`, `xylo_red`, `xylo_blue`, `xylo_yellow`.
- **Expected Interaction**: Recall 5-element sequence after 3.5s preview.
- **Correct Solution**: Tap `Green -> Red -> Blue -> Green -> Yellow`.
- **Why It Works**: Longer 5-note audio-visual sequence demands accurate working memory.
- **Hints**:
  1. Hum the 5-color pattern softly as it flashes at the start!
  2. Notice Green appears twice — as note #1 and note #4.
  3. Tap Green → Red → Blue → Green → Yellow!

### Level 39 — Tidepool Crossing
- **Difficulty**: Hard | **Category**: Logical Reasoning / River-Crossing Variant
- **Question**: Ferry the Pelican, Crab, and Pearl safely to the East Reef!
- **Visual Scene**: Coastal Boardwalk (`bg_beach.png` with split West/East reef banks and a gliding wooden Raft).
- **Interactive Objects**: Custom scene `level_39_tidepool_crossing.tscn` extending `BasePuzzle`: `Pelican`, `Crab`, `Pearl`, `Raft` (capacity: 1 passenger + Leo). Rule: `Pelican` eats `Crab` if left alone; `Crab` pinches/steals `Pearl` if left alone!
- **Expected Interaction**: Classic logical state-transition ferrying (7 crossings).
- **Correct Solution**: Carry `Crab` to East -> return empty -> carry `Pelican` to East & bring `Crab` back to West -> carry `Pearl` to East -> return empty -> carry `Crab` to East!
- **Why It Works**: Never leaves incompatible pairs (`Pelican+Crab` or `Crab+Pearl`) unattended on either shore.
- **Hints**:
  1. Both the Pelican-Crab and Crab-Pearl pairs cause trouble if left alone without you!
  2. Which ONE item is safe to bring across first? (The middle one in the chain!)
  3. Take Crab across first, then bring Crab BACK when you bring a second passenger over!

### Level 40 — Tangram Sailboat
- **Difficulty**: Hard | **Category**: Spatial Reasoning / Rotate + Arrange
- **Question**: Build the sailboat by rotating and fitting all 3 pieces!
- **Visual Scene**: Coastal Boardwalk (`bg_beach.png`) with 3 silhouette slots (`Hull`, `Left Sail`, `Right Sail`) and 3 colorful geometric blocks rotated awkwardly.
- **Interactive Objects**: `hull_piece`, `sail_big`, `sail_small` (rotate `90°` + drag), `slot_hull`, `slot_big`, `slot_small`.
- **Expected Interaction**: Orient all 3 shapes to `0°` and place in matching slots.
- **Correct Solution**: Rotate each piece upright (`0°`) and snap all 3 into their corresponding sailboat slots.
- **Why It Works**: Combines mental rotation with spatial slot fitting.
- **Hints**:
  1. Look at the silhouette outlines on the sailboat frame.
  2. Tap each geometric block to rotate it until its angle matches the slot!
  3. Align all three pieces to upright orientation and drag them into place!

### Level 41 — Magic Sum Grid
- **Difficulty**: Hard | **Category**: Pattern Recognition / Logic Grid
- **Question**: Toggle tiles so EVERY row and column has exactly 2 lit tiles!
- **Visual Scene**: Study Room (`bg_gameplay_room.png`) with a `3×3` wooden tile grid where `(0,0)`, `(1,1)`, `(1,2)`, `(2,0)` are locked ON and remaining tiles can be toggled.
- **Interactive Objects**: `cell_0_1`, `cell_0_2`, `cell_1_0`, `cell_2_1`, `cell_2_2` (toggles).
- **Expected Interaction**: Constraint satisfaction across rows and columns.
- **Correct Solution**: Turn ON `cell_0_2` (top-right) and `cell_2_1` (bottom-middle), keeping all other toggled cells OFF!
- **Why It Works**: Row sums `[2,2,2]` and Column sums `[2,2,2]` have a unique valid completion given the locked tiles.
- **Hints**:
  1. Row 2 already has 2 lit tiles — don't turn on the left tile of Row 2!
  2. Look at Column 3: it already has 1 lit tile in Row 2, and Row 1 needs 1 more tile.
  3. Light up ONLY the top-right tile and bottom-middle tile!

### Level 42 — Pure Distillate
- **Difficulty**: Hard | **Category**: Object Experimentation / Multi-Step
- **Question**: Distill pure water into the empty beaker!
- **Visual Scene**: Science Lab (`bg_science_lab.png`) with Saltwater Flask, Empty Beaker, Copper Tube, Bunsen Burner Knob, and Ice Pack.
- **Interactive Objects**: `salt_flask`, `empty_beaker`, `tube` (connects), `burner`, `ice_pack` (cools condenser).
- **Expected Interaction**: Connect glassware -> heat saltwater -> cool steam to condense!
- **Correct Solution**: Step 0: Connect `salt_flask -> empty_beaker`; Step 1: Tap `burner` to boil; Step 2: Drag `ice_pack` onto `empty_beaker`/`tube` to condense pure water!
- **Why It Works**: Evaporation + condensation separates pure water from salt.
- **Hints**:
  1. Heating without connecting the two flasks just lets steam escape!
  2. First connect the two flasks, then light the burner.
  3. Finally, cool the receiving flask with the ice pack so steam condenses into liquid!

### Level 43 — Camouflage Bugs
- **Difficulty**: Hard | **Category**: Observation / Lens + Multi-Tap
- **Question**: Find and tap all 4 camouflaged leaf-bugs!
- **Visual Scene**: Garden Veranda (`bg_garden.png`) with 6 twigs/leaves on the table and a Magnifying Glass. Under normal view they look like leaves/twigs, but dragging the Magnifying Glass reveals tiny eyes on 4 of them!
- **Interactive Objects**: `magnifier` (reveal tool), `bug_1..4` (hidden eyes revealed on hover, tap to collect), `twig_1..2` (plain decoys).
- **Expected Interaction**: Inspect every leaf/twig with the lens before tapping the 4 true bugs.
- **Correct Solution**: Hover `magnifier` to spot the 4 twigs with eyes (`bug_1..4`), tap all 4.
- **Why It Works**: Camouflage defeats blind tapping; close inspection distinguishes mimics from real leaves.
- **Hints**:
  1. Don't guess — two of these are plain twigs!
  2. Use the magnifying glass to check each leaf and twig for tiny eyes.
  3. Tap only the 4 branches where the lens reveals a hidden bug!

### Level 44 — Calm Windmill
- **Difficulty**: Hard | **Category**: Lateral Thinking / Multi-Step
- **Question**: Power the garden lantern on a windless day!
- **Visual Scene**: Garden Veranda (`bg_garden.png`) with a Toy Windmill facing left (away from an open breezy side window on the right), an unlinked Garden Lantern, and a broken battery.
- **Interactive Objects**: `windmill` (rotatable `90°` + connectable), `lantern` (connectable), `dead_battery` (distractor), `breeze_window` (visual cue showing air stream).
- **Expected Interaction**: Connect windmill to lantern AND rotate windmill toward the open breezy window.
- **Correct Solution**: Connect `windmill -> lantern`, and rotate `windmill` (`180° -> 0°`) so its blades face the open breeze window!
- **Why It Works**: The battery is dead, but the open window provides steady breeze once the windmill faces it.
- **Hints**:
  1. The battery on the bench is completely drained!
  2. Look at the fluttering curtain/breeze coming from the right-hand side.
  3. Wire the windmill to the lantern and rotate the windmill to face the breeze!

### Level 45 — Domino Chain
- **Difficulty**: Hard | **Category**: Spatial Reasoning / Arrange + Trigger
- **Question**: Complete the bridge and topple Domino 1 to ring the bell!
- **Visual Scene**: Tinkerer Woodshop (`bg_woodshop.png`) with standing Domino 1, Domino 2, `Gap A`, Domino 4, `Gap B`, and a Brass Bell, plus 2 spare dominoes (`Pink`, `Blue` — only order/fit matters, or numbered `3` & `5`!).
- **Interactive Objects**: `dom_3`, `dom_5` (draggable), `slot_3`, `slot_5`, `dom_1` (tap trigger after bridge complete).
- **Expected Interaction**: Place dominoes `3` and `5` in numerical gaps (`1, 2, [3], 4, [5]`), then tap Domino 1!
- **Correct Solution**: Place `dom_3 -> slot_3`, `dom_5 -> slot_5`, then tap `dom_1` to trigger chain reaction!
- **Why It Works**: Tapping Domino 1 before bridging the gaps stops the chain early.
- **Hints**:
  1. Notice the numbers on the standing dominoes: 1, 2, [gap], 4, [gap].
  2. Put the numbered #3 and #5 dominoes into their matching gaps first.
  3. Once all five dominoes stand in line, tap Domino 1 to topple them into the bell!

---

## EXPERT (Levels 46–50)

### Level 46 — Master Clockwork
- **Difficulty**: Expert | **Category**: Multi-Step + Spatial + Reveal
- **Question**: Assemble and synchronize all 3 gears, then pull the crank!
- **Visual Scene**: Tinkerer Woodshop (`bg_woodshop.png`) with 3 gear pegs (`Small`, `Medium`, `Large`), a tarp cloth hiding the Large Gear, 3 rotatable/draggable gears, and a Brass Crank.
- **Interactive Objects**: `tarp` (move away), `gear_s`, `gear_m`, `gear_l` (drag to pegs + rotate), `crank` (tap trigger at final step).
- **Expected Interaction**: Reveal hidden gear -> place all 3 gears in matching size pegs -> rotate all 3 red marks upright (`0°`) -> tap crank.
- **Correct Solution**: Move `tarp` to reveal `gear_l`; place `gear_s -> peg_1`, `gear_m -> peg_2`, `gear_l -> peg_3`; rotate each gear to `0°`; tap `crank`.
- **Why It Works**: Combines hidden discovery, size-slot arrangement, rotational sync, and final actuation.
- **Hints**:
  1. One of the three gears is hidden under the workshop cloth!
  2. Fit Small, Medium, and Large gears onto their matching pegs, then tap each gear until its red mark points UP.
  3. Once all 3 gears are placed and aligned upright, tap the Brass Crank!

### Level 47 — Detective's Alibi
- **Difficulty**: Expert | **Category**: Hidden Clues + Deduction + Dials
- **Question**: Crack the 4-symbol vault using clues around Leo's desk!
- **Visual Scene**: Study Room (`bg_gameplay_room.png`) with a 4-symbol vault (`Triangle/Circle/Star/Moon/Key` cycling dials), a Globe (covers clue 1), a smudge note + Magnifier (clue 2), an upside-down Bookmark (clue 3), and a Clock/Lamp clue (clue 4).
- **Interactive Objects**: `globe` (move -> `"#1: 3 Sides"`), `magnifier` + `smudge_note` (`"#2: Night Crescent"`), `bookmark` (rotate 180° -> `"#3: Unlocks Doors"`), `lamp_tag` (`"#4: 5 Points"`), `dial_1..4`.
- **Expected Interaction**: Gather 4 disparate clues using 3 mechanics (move, lens, rotate), deduce symbols, dial all 4, pull handle.
- **Correct Solution**: Set `dial_1 = Triangle`, `dial_2 = Moon`, `dial_3 = Key`, `dial_4 = Star`, then tap `vault_handle`.
- **Why It Works**: Synthesizes observation, lateral clue inspection, and symbolic deduction.
- **Hints**:
  1. Four separate objects on the desk hold clues for slots 1 through 4!
  2. Move the globe, scan the smudge note with the magnifying glass, and flip the upside-down bookmark.
  3. Set the 4 dials to: Triangle, Moon, Key, Star — then pull the vault handle!

### Level 48 — Triple Circuit Logic
- **Difficulty**: Expert | **Category**: Logical Deduction + Connect + Experiment
- **Question**: Light ONLY Blue & Gold bulbs — keep the Red Alarm OFF!
- **Visual Scene**: Science Lab (`bg_science_lab.png`) with Battery A, Battery B, a Safety Switch, a Splitter, and 3 bulbs (`Blue`, `Red Alarm`, `Gold`). Red Alarm is pre-wired? No: Splitter connects to `Gold` and `Red` if miswired, or only `Battery A -> Switch -> Blue` and `Battery B -> Splitter -> Gold` works without bridging `Red`! Wait: let's make it genuinely logical:
  - `Battery` has 1 output port, `Splitter` has 2 outputs, `Switch` gates power, `Red Alarm` trips if connected OR if `Switch` is flipped before wiring `Breaker`? Even better:
  - `Bat_1`, `Bat_2`, `Switch`, `Breaker` (tap to disconnect Red Alarm line!), `Blue Bulb`, `Gold Bulb`, `Red Alarm`.
  - Step 0: Connect `Bat_1 -> Switch -> Blue` AND `Bat_2 -> Gold`.
  - Meanwhile, a decoy wire/short or tapping `Switch` while `Red_Guard` is `armed` triggers Red Alarm unless you **rotate the Dial Divider away from Red** (`rotate` `divider` from `Red` to `Gold`)!
  That combines **Rotate + Connect + Switch Experiment** cleanly!
- **Expected Interaction**: Wire safe paths, rotate power divider away from Red toward Gold, then flip Switch.
- **Correct Solution**: Rotate `divider` to `0°` (Gold side), connect `bat_1 -> switch -> blue` and `bat_2 -> divider -> gold`, then tap `switch`.
- **Why It Works**: Redirecting the divider isolates the Red Alarm while both target circuits receive power.
- **Hints**:
  1. Look at the power divider — right now it points straight toward the Red Alarm!
  2. Tap the divider to rotate it away from Red, and wire both batteries cleanly.
  3. After wiring Bat1→Switch→Blue and Bat2→Divider→Gold (with Divider rotated up), tap Switch!

### Level 49 — Starlight Astrolabe
- **Difficulty**: Expert | **Category**: Memory + Spatial + Draw Path
- **Question**: Align the Astrolabe and trace the memorized star path!
- **Visual Scene**: Attic Observatory (`bg_observatory.png`) with an Astrolabe ring (`90°` off), 4 compass stars (`North`, `East`, `South`, `West`) flashing a 4-step order (`North -> South -> East -> West`) for 3.5s, and a central Black Hole hazard.
- **Interactive Objects**: `astrolabe_ring` (rotate to `0°`), `star_n`, `star_e`, `star_s`, `star_w`, `black_hole` (avoid).
- **Expected Interaction**: Remember 4-star sequence, align ring first, then draw a curved path visiting all 4 stars in order while skirting the central Black Hole!
- **Correct Solution**: Step 0: Rotate `astrolabe_ring` to `0°`; Step 1: Draw path from `star_n` through `star_s` and `star_e` to `star_w` avoiding `black_hole`.
- **Why It Works**: Tests short-term memory, spatial alignment, and obstacle-avoiding path control together.
- **Hints**:
  1. Watch the 4 stars flash at the start, and remember you must avoid the center Black Hole!
  2. Before drawing, tap the outer Astrolabe Ring to align its red mark to North (UP).
  3. Rotate the ring UP, then draw a curved path connecting North → South → East → West around the center!

### Level 50 — The Grand Mind Trap
- **Difficulty**: Expert | **Category**: Multi-Step Synthesis Finale
- **Question**: Open Leo's Ultimate Mind Trap Box!
- **Visual Scene**: Cozy Study Room (`bg_gameplay_room.png`) with an ornate Grand Puzzle Box featuring a front digit dial (`0–9`), side gear (`270°`), power port, plus a Rubik's Cube hiding a UV Flashlight, hidden UV math equation (`"3 + 4 = ?"`), and a Battery.
- **Interactive Objects**: `rubiks_cube` (move aside), `uv_torch` (hidden under cube -> hover over `box_lid` reveals `"3 + 4 = ?"`), `side_gear` (rotate to `0°`), `front_dial` (set to `7`), `battery` (connect to `puzzle_box`), `open_btn` (hold 1.0s at final step).
- **Expected Interaction**: 4-stage finale uniting Reveal + UV Lens + Rotate + Dial + Connect + Hold.
- **Correct Solution**:
  1. Move `rubiks_cube` aside to uncover `uv_torch`.
  2. Drag `uv_torch` over the box lid to reveal `"3 + 4 = ?"`.
  3. Rotate `side_gear` to `0°` and set `front_dial` to `7`.
  4. Connect `battery -> puzzle_box` and hold `open_btn` for 1.0s!
- **Why It Works**: Synthesizes every core Mind Trap skill into one cohesive mechanical box puzzle.
- **Hints**:
  1. Look under the Rubik's Cube on the desk — something useful is hidden there!
  2. Scan the puzzle box lid with the UV flashlight, set the front dial to that sum, and align the side gear upright.
  3. Connect the Battery to the Box's port, then PRESS AND HOLD the center button to unlock!
