# Khazana launch film — plan and storyboard

Made with the `/brag` method (github.com/sandhoshsivanM/brag, `skills/brag-slim`):
inspect the project, plan on the music's beat grid, build, check stills, render.

## Angle

Most finance apps want your bank login; Khazana never asks. Then the proof, shown
in the real app doing real things: the new chart board, the wallet, quick add,
editable recurring rules, import, the health score, and the vault. It ends on the
truth that makes it unusual: it is free, private and yours.

- **Hook:** "Most finance apps want your bank login. / This one never asks."
- **Tone:** polished, Apple-style restraint: black stage, one light, big two-tone
  type, slow 3D drift on the devices, cuts on the downbeat.
- **Identity:** Zentra dark tokens, Anek Latin, the Khazana mark built piece by piece.
- **Share line:** "A finance app that never asks for your bank login. Free, every feature."

## What makes it look professional (and what the old ad got wrong)

| Old ad | Launch film |
|---|---|
| Static phone PNGs | Real interactions captured from the app at a true 60fps (`scripts/capture-flows.mjs`) |
| Linear slides, judder | 60fps, one set of soft ease-out curves, no linear motion, hard cuts on downbeats |
| Gradient blobs, slide-deck text | One pool of light on near-black, headlines that rise out of a mask word by word |
| Silent | Licensed track on a 110 BPM grid, synthesised UI sounds placed on the recorded taps, −14 LUFS master |

## Music and timing

"Happy Beats / Business Moves Vol. 12" by Sascha Ende (CC BY 4.0). 110 BPM, a bar
is 2.18s (130.9 frames at 60fps). The track opens quietly and drops at 8.74s; it
starts 2 bars before the drop, so the drop lands on the logo. Every scene is a whole
number of bars.

## Storyboard — YouTube, 16:9, 4K60, 23 bars + 1s tail ≈ 51s

| Bars | Scene | On screen | Copy |
|---|---|---|---|
| 0–2 | Hook | Type only | Most finance apps want your bank login. / This one never asks. |
| 2–4 | Reveal | Mark assembles on the drop, wordmark, tagline | KHAZANA · Your wealth. Your vault. |
| 4–5 | Free | Type + three chips | Free. Every feature. For everyone. · No Pro tier · No ads · No account |
| 5–7 | Chart board (new) | Phone, dashboard scrolling through the chart cards | A different chart for every card. |
| 7–8 | Wallet (new) | Phone close-up, two card swipes | Your accounts, stacked like cards. |
| 8–10 | Quick add | "spent 450 on groceries at bigbasket" typed, parsed, saved | Write it like a text. |
| 10–12 | Recurring (new) | Desktop window: Netflix rule edited 649 → 499, Update rule | Bills that repeat. Now editable. |
| 12–14 | Import | Zerodha picked, a holdings CSV dropped and imported | Bring your history. |
| 14–16 | Score + safety net | Two phones | Know where you stand. |
| 16–18 | Privacy | Ghost mode hides amounts; the vault locks and unlocks | One tap hides every amount. / Locked with AES-256. |
| 18–19 | Desktop | Dashboard in a window | Also on the big screen. |
| 19–21 | Everything | Camera pulls back from a wall of 16 more screens | And everything else. (Goals, Budgets, Tax, Reports…) |
| 21–23 | CTA | Mark, type, URL | Free. Private. Yours. · khazana-app.netlify.app |

## Storyboard — Reel/Short, 9:16, 1080×1920 60fps, 10 bars + 1s ≈ 23s

Hook (2) → Reveal (1) → Chart board (1) → Wallet (1) → Quick add (2) → Score (1) →
Lock (1) → CTA (1).

## Honesty notes

- All figures come from the app's built-in sample data (Settings → Load sample data);
  no personal data appears.
- The broker CSV in the import scene is an illustrative demo file (six NSE symbols
  the sample vault doesn't hold).
- The "52×" insight card that the sample data produces is kept out of frame.
- Claims on screen are ones the code backs: AES-256-GCM vault with PBKDF2 PIN,
  no account, no server, Pro removed, files parsed on the device.
