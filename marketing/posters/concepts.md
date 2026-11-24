# Khazana conceptual posters: prompt sheet

Campaign for the **offline app**. Five posters, one idea each: a photoreal miniature metaphor in
the middle, a short headline split on either side of it, a one-line sub, and a small footer.

**How to use this sheet**

1. Open ChatGPT (image) or Adobe Firefly (Text to Image, Photo mode, 4:5).
2. Paste the **Prompt** for a poster. Generate 3–4 times and keep the best.
3. If it adds text, logos or extra objects, send the **Fix-up** line as a follow-up edit.
4. Save as `heroes/01.png` … `heroes/05.png` (at least 1080×1350; larger is better).
5. Run `npm run posters` in `marketing/`. The headline, footer and Khazana mark are added by code.

**Rules for every image**

- 4:5 portrait. The object sits in the **middle third**, with clear space to its left and right
  for the headline.
- **No text, letters, numbers, logos or watermarks** anywhere. The code adds all type.
- Colours: emerald green (#1F5C46), warm gold or brass (#CFA552), warm neutral skin, wood or
  stone. No blue or purple props and no neon.
- Light: one soft key light, low-key and moody, deep shadows. It should look like a macro product
  shot, not a 3D render.

Fix-up line (use when needed):
> Remove all text, letters, numbers and logos. Keep everything else exactly the same.

---

## 01 · Private, offline: "Your money. / Stays home."

**Idea:** your money lives in a tiny safe you hold in your own hand. A cut cable shows it is not
online.

**Prompt**
> Ultra-realistic macro product photograph, 4:5 portrait. A miniature emerald-green steel safe,
> the size of a matchbox, with a polished brass dial and a small brass padlock, resting in the
> centre of an open human palm. The palm fills the frame, with visible skin texture and lines,
> lit warm. Beside the safe, a thin black cable lies snipped cleanly in two, its copper ends
> exposed. Dark, low-key background. Soft top-left key light, shallow depth of field (100 mm macro,
> f/4), crisp focus on the safe's dial. Wide empty areas of palm to the left and right of the safe.
> Premium advertising photography, cinematic colour grade in emerald and gold tones. No text, no
> letters, no logos.

**Fallback** (if the hand looks wrong)
> Same miniature emerald safe with brass dial and padlock on a dark walnut desk, beside a snipped
> black cable. Macro photograph, low-key, warm, 4:5, no text.

**Good result:** the safe is clearly tiny and clearly locked, the cut cable is readable at phone
size, and the hand has five fingers.

---

## 02 · Budgets: "Find the leak. / Fix it."

**Idea:** a cracked piggy bank leaking coins, sealed by a small gold clamp. The money stops.

**Prompt**
> Ultra-realistic macro product photograph, 4:5 portrait. A terracotta piggy bank on a dark slate
> surface, with a jagged crack along its side. Gold Indian rupee coins are spilling out of the
> crack, but a small polished brass pipe clamp is tightened around the crack and the last coin is
> frozen mid-fall, just at the edge. A few coins lie scattered below. Dark background with a faint
> emerald-green rim light behind the pig. Soft overhead key light, shallow depth of field, crisp
> focus on the clamp. Empty dark space to the left and right of the piggy bank. Premium advertising
> photography. No text, no letters, no logos, no numbers on the coins.

**Fallback**
> A cracked terracotta piggy bank with a tiny brass clamp sealing the crack, coins below, macro
> photograph on dark slate, low-key, emerald rim light, 4:5, no text.

**Good result:** you can see the crack and the clamp at a glance, and the coins look like coins,
not blobs.

---

## 03 · SIPs: "Small steps. / Tall tree."

**Idea:** steady small coins grow into a tree.

**Prompt**
> Ultra-realistic macro photograph, 4:5 portrait. A clear glass jar on a wooden windowsill,
> holding a neat stack of gold coins. A young green sapling with five fresh leaves grows straight
> up out of the top coin, with its fine roots wrapped around the coin stack inside the jar. Soft
> warm morning sunlight from the left, a dark green blurred background, dust motes in the light.
> Shallow depth of field, crisp focus on the leaves and top coin. Empty space to the left and right
> of the jar. Premium advertising photography, emerald and gold colour grade. No text, no letters,
> no logos, no numbers.

**Fallback**
> A sapling growing out of a stack of gold coins on dark wood, macro photograph, warm side light,
> 4:5, no text.

**Good result:** the roots visibly hold the coins, and the jar doesn't reflect a messy room.

---

## 04 · Split bills: "Split it. / Fairly."

**Idea:** one dosa, cut into exactly equal pieces with precision tools. Fair shares.

**Prompt**
> Ultra-realistic overhead food photograph, 4:5 portrait. A single golden crispy masala dosa on a
> round stainless-steel plate, cut cleanly into four exactly equal pieces with perfectly straight
> gaps between them. A small brass engineer's caliper and a brass ruler rest on the plate edge, as
> if the dosa was measured. Small steel bowls of coconut chutney and sambar at the edges. Dark
> slate table, soft directional light from top-left, deep shadows. Plate centred with empty table
> space left and right. Premium food advertising photography, warm gold tones. No text, no
> letters, no logos, no numbers or markings on the ruler.

**Fallback**
> One dosa cut into four equal pieces on a steel plate with a brass caliper beside it, overhead,
> dark slate, 4:5, no text.

**Good result:** the four pieces are visibly equal. If the tool writes numbers on the ruler, use
the fix-up line.

---

## 05 · Net worth: "Know your / number."

**Idea:** a small lighthouse cuts through a pile of receipts. Clarity over clutter.

**Prompt**
> Ultra-realistic miniature diorama photograph, 4:5 portrait. A tiny brass-and-white lighthouse,
> about 10 cm tall, standing on top of a heap of crumpled paper receipts that looks like a rocky
> shore. Its lamp is lit, sending a warm golden beam diagonally across the dark scene through a
> light haze. Deep emerald-to-black dusk background. Macro lens, shallow depth of field, crisp
> focus on the lamp. Empty dark space to the left and right of the lighthouse. Cinematic,
> premium advertising photography, emerald and gold colour grade. No text, no letters, no logos,
> no readable writing on the receipts.

**Fallback**
> Miniature lighthouse on a pile of crumpled white receipts, golden beam through haze, dark
> emerald background, macro, 4:5, no text.

**Good result:** the beam is the brightest thing in the frame, and the receipts are blank or
blurred.

---

## Copy (what the code adds)

| # | Left / top | Right / bottom | Sub |
|---|---|---|---|
| 01 | Your money. | Stays home. | No cloud. No server. Encrypted on your phone. |
| 02 | Find the leak. | Fix it. | Budgets that warn you before the month runs out. |
| 03 | Small steps. | Tall tree. | Track every SIP and see where it's heading. |
| 04 | Split it. | Fairly. | Who owes what, settled in one tap. |
| 05 | Know your | number. | Everything you own and owe, on one screen. |

Top tags: Private · Offline · Free
Footer: DESIGNED (Khazana campaign) · FREE (No ads, no paywall) · GET IT (Google Play) ·
SAVE (For later)

Headline positions are set per poster in `posters.config.mjs`. After you drop in your images,
tell me if a headline sits on top of the object and I'll move it.
