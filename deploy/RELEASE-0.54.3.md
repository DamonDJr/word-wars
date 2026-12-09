# Word Wars 0.54.3: App Store review copy

The split keyboard, laid out the way iOS lays out its own. On the iPhone Duo
the split keys had no stagger and only one G and one V, so typing on them felt
clumsy next to the system keyboard. Now each half is the full keyboard cut down
the middle, as iOS cuts it, with G and V on both halves.

The split keys are what an iPad gets by default too, so this reaches iPad
players as well as the Duo. On a phone the keyboard is unchanged.

The App Store marketing version is yours to pick; **1.7.2** follows 1.7.1.

Checked against App Store Connect on 9 December 2026:

| | Binary | Listing | State |
|---|---|---|---|
| Previous | `0.54.2` build 4 | **1.7.1** | `READY_FOR_SALE`, created 11 November |
| This one | `0.54.3` build 1 | **1.7.2**, suggested | `VALID`, uploaded 9 December from `crossplay` at `dece9c0` |

0.54.2 can take no more builds now that 1.7.1 is approved, which is why this is
0.54.3 rather than 0.54.2 build 5.

## What this release covers

| Change | Who gets it | Kind |
|---|---|---|
| The split keys are staggered like a full keyboard, with G and V on both halves | iPhone Duo, iPad, with "Split keyboard" on (the default) | improvement |
| CLR and DEL are narrower, with a wider gap before Z and M | the same | improvement |
| The learnt aim is kept apart for each way the device is held | everyone; a phone's existing aim is kept | improvement |

**The cut.** The middle row of a keyboard is staggered half a key to the right
and the bottom row a key and a half, so a cut down the middle splits G and V.
iOS puts them on both halves rather than make one thumb reach across, and so
does this. Each copy lights and pops on its own. The two halves mirror each
other, and FIRE under each half is as wide as its keys.

**CLR and DEL.** They take iOS's proportions for shift and backspace: 1.1 keys
wide, with the gap before Z and M wider than between letters. A thumb that falls
short of Z lands in the gap and types Z, where before it could land on CLR and
wipe the word.

**The aim.** The keyboard learns where each thumb lands. That was
one average across every way the device is held, which is wrong for all of
them on a Duo. It is now kept apart for the phone keyboard (which keeps what has
already been learnt), the split keys held wide, the split keys held tall, and
the full keyboard held like a laptop. A new one takes about eight words to
start helping.

**The cost.** Keys keep their size. On the Duo held wide and flat the board is
about 9% narrower (411 design units to 372), the same height. Held like a book,
and on the iPad, the board does not move. iOS also pulls both halves in from
the edges of the glass; that is not copied, because it would cost a third of
the board.

## Check on a device, from TestFlight build 1

- Duo open flat, held wide: the rows staggered like the iOS split keyboard, G
  and V on both halves. Each lights alone when pressed.
- Type a few words reaching for Z and M: the near edge of each types the letter,
  not CLR or DEL.
- Duo held like a book, and the cover display turned sideways: the same cut,
  in the corners.
- iPad held upright: the same cut, nothing over the board.
- A phone: the keyboard is as it was, and typing feels as it did.

## What's New in This Version

> Paste into App Store Connect, What's New. Limit is 4000 characters.

```
The split keyboard on iPhone Duo and iPad is now laid out like the one
built into iOS: the rows are staggered like a full keyboard, and G and V
are on both halves, so either thumb can reach them.

The keyboard also learns your aim separately for each way you hold the
device.
```

## App Review Notes

> Paste into App Store Connect, App Review Information, Notes.

```
WHAT CHANGED

The game's own split keyboard, used on iPhone Duo and on iPad, now
follows the layout of the iOS split keyboard: each half is the full
keyboard cut down the middle, so the rows are staggered, and G and V
appear on both halves. On an iPhone the keyboard is unchanged.

HOW TO SEE THE CHANGES

On an iPad held upright, or on an iPhone Duo open flat and held
sideways: play any match. The split keyboard is on by default; it can be
turned off in SETTINGS.
```

## How it was built

```bash
RUNNER=xcode-27 XCODE=27.1 tools/ship-ios-crossplay.sh
```

Build 1 is commit `dece9c0` on `crossplay`, built by CI run 48305292251 on
GitHub's `xcode-27` image, the same runner and Xcode as 0.54.2. The IPA reads
`DTXcodeBuild 27A9275` and `DTSDKName iphoneos27.1`. It is processed and valid,
and export compliance is already answered (exempt).
