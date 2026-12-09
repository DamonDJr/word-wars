extends RefCounted
class_name Keyboard
## The on-screen keyboard's shape, kept apart from its painting.
##
## Only the layout lives here — where the keys are and what they say. `game.gd`
## draws them, because drawing needs its fonts and panel helpers, and hit-tests
## them, because tapping a key is the same kind of event as clicking a menu
## button. Splitting it this way means the row arrangement can be argued about
## without touching a single draw call.
##
## QWERTY rather than alphabetical. Alphabetical looks tidier and is slower for
## everybody who has ever used a phone, and this is a game about typing fast.

const ROWS := ["qwertyuiop", "asdfghjkl", "zxcvbnm"]
## The number row, raised only for typing a room code. 2 to 9, because the code
## alphabet leaves out 0 and 1 — they read as O and I — so a key for either
## would be a key that can only ever be wrong.
const DIGITS := "23456789"

## The two shapes this keyboard comes in.
##
## FULL is the phone's: ten keys across the whole width, and the only thing that
## fits on glass you hold in one hand. SPLIT is for a tablet, where the full
## width is a foot of glass and the middle of it is not reachable by either
## thumb — the halves hang off the two edges where the hands already are, and
## the space between them goes to the game instead.
##
## WINGS is for a regular-class screen held *wide* — the open Duo, an iPad on its
## side — and it is SPLIT's halves lifted out of a bottom bar and put in the two
## lower corners, each with a FIRE bar of its own under it. The reason is arithmetic about
## the one dimension that is scarce there: a 1.42:1 panel is 900 design units
## tall, and a keyboard across the bottom takes 400 of them, which leaves a
## board of about 430 — cells of 36 units, against 50 for the same board with its
## keys out at the sides. Thumbs on a wide device are at the left and right edges
## in any case; the middle of the glass is not where they are.
enum Form { FULL, SPLIT, WINGS }

## How much of the width each wing's top row takes. The staggered rows under it
## reach half a key further in (see `SPLIT_ROWS`). Less than SPLIT's 0.42 because
## the board stands in the lake between the wings, and a board is six columns wide.
const WING_HALF := 0.31
## The narrowest a wing is allowed to be squeezed to when a fold takes room out of
## the middle. 0.25 of a 1280-wide glass is a key 0.27in across: smaller than a
## phone's, and the floor — below it the keys stop being keys.
const WING_HALF_MIN := 0.25
## A wing's key height as a fraction of the viewport's height, and the bounds on
## it. The keyboard in landscape is a corner, not a floor, so its keys are what a
## thumb needs and nothing more: about 0.9cm on the open Duo.
const WING_KEY_H_FRAC := 0.087
const WING_KEY_H_MIN := 58.0
const WING_KEY_H_MAX := 86.0

## SPLIT's rows, as [left half, right half]: the whole keyboard cut down the
## middle, with every letter where it stands on FULL. That includes the stagger,
## so A sits half a key right of Q and Z a key and a half, the way it does on
## every phone.
##
## G and V are in both halves. On a staggered keyboard they are the two letters
## that straddle the cut: G runs from half a key left of the seam to half a key
## right of it, and so does V. Wherever the cut goes, one thumb has to reach
## across for them. iOS's split keyboard gives each thumb its own copy, and so
## does this one. T and Y, H and B are not doubled because each sits wholly on
## one side.
##
## This used to be a different shape: each half's rows pushed flat against its
## outer edge with no stagger, ASDFG directly under QWERT and HJKL directly under
## UIOP. It read tidier and typed worse. Every thumb that learnt to type on a
## phone aims at the staggered key, so D was aimed for half a key right of where
## it was drawn, and G and H, the two keys furthest from either thumb, were each
## where only one thumb could reach them.
const SPLIT_ROWS := [["qwert", "yuiop"], ["asdfg", "ghjkl"], ["zxcv", "vbnm"]]

## CLR and DEL in the split forms, in key pitches (a key plus one gap). They
## follow iOS's split shift and backspace: a tenth wider than a letter's pitch,
## standing off Z and M by most of a key's gap rather than by one.
##
## FULL's are half a letter wider than a letter and sit one gap from Z. In a
## split that puts CLR right where a thumb reaching for Z lands when it falls
## short, and CLR loses the whole word. The gap this leaves belongs to Z and M
## in `_key_at`, like any other gap, and Z and M get the dictionary's lean in it
## when they can continue the word.
const SPLIT_ACT_PITCH := 1.1

## Everything is derived from these, so the whole keyboard resizes by changing
## two numbers rather than by moving thirty rectangles.
##
## Written for a screen exactly as tall as the design space assumes. Anything
## shorter gets them multiplied by `ui_scale` — see below.
const KEY_H := 92.0
const GAP := 7.0
const SIDE := 10.0
const ACTION_H := 96.0

## The design space's short axis. It is 720 in both orientations — 720x1440 on a
## phone, 1280x720 on a desktop — so one number covers both.
const SHORT_AXIS := 720.0
## How far the vertical compensation below is allowed to run. The shortest phone
## anyone still plays this on needs 1.125, so the cap sits just above that; a
## tablet asks for 1.39 and gets this instead, which is what keeps the keyboard
## from taking half the height of an iPad.
const MAX_SCALE := 1.15

## There was a second way of sizing this keyboard here, and it is worth saying
## what it was and why it is gone.
##
## A design unit is 0.55pt on an iPhone and 0.82pt on an iPad, and `kw` is
## derived from the viewport width, which is 40% wider on the tablet. So the one
## layout below produces a 35pt key on a phone and a 74pt key on an iPad —
## three and a half times the area. That looked like an unfair advantage in a
## game scored on words per minute, so the tablet was given keys measured in
## points instead: the phone's numbers, written down, reproduced at the same
## physical size on every device.
##
## It was the right answer to the wrong question. Nobody plays this game against
## an iPad; the daily board is a race against a clock, and the leaderboard it
## feeds is not a fight somebody can lose *to* a tablet owner in any sense they
## would notice. What players did notice is the thing the fairness argument cost
## them: a phone-sized keyboard stranded in the middle of a foot of glass, keys a
## third of the width of the ones iOS puts on the same device, and no reason
## visible from the outside for either. The split form came off worst — its whole
## purpose is halves far enough apart to need two thumbs, and phone-sized halves
## on a tablet are two small keyboards with a lake between them.
##
## So both forms are proportional again, and the tablet's extra glass goes to the
## keys. If the fairness question ever comes back it comes back as a scoring
## question — what a leaderboard compares — rather than as a layout one.


## How much bigger than its written size the keyboard has to be drawn here.
##
## `expand` stretching pins one axis of the design space to the screen and lets
## the other overflow, and which axis it picks depends on the phone's shape. A
## 19.5:9 phone is taller than the 2:1 design space, so the *width* is pinned and
## a unit is 1/720th of the screen. A 16:9 phone is shorter, so the *height* is
## pinned instead — the viewport comes out 810 units across rather than 720, and
## every unit in it is 12% smaller than the one this file was measured in.
##
## Horizontal measurements do not care, because they are all derived from
## `size.x` and so track the screen by construction. Vertical ones are written as
## constants and do care: left alone, `KEY_H` means a 50pt key on a modern phone
## and a 42pt key on an older, smaller one — the keyboard quietly shrinks on
## exactly the handset whose owner has the least room to spare, while their thumb
## stays the size it always was. This is that difference, so the constants above
## can be multiplied back up to the size they were meant to be.
static func ui_scale(size: Vector2) -> float:
	return clampf(minf(size.x, size.y) / SHORT_AXIS, 1.0, MAX_SCALE)


## Every measurement the layout is built out of, worked out once.
##
## `keys` and `emote_rect` both need the key width and the top of the letter
## rows, and both used to derive them from scratch. Two copies of the same four
## lines is two chances for the emote key to end up describing a keyboard that is
## not the one being drawn, which is the one bug the key cannot afford: it sits
## directly above P and is hit-tested first.
##
## `form` only changes one number, the key width, and only because the two forms
## divide the screen differently — see `SPLIT_HALF`. Everything else, including
## the height, is shared: SPLIT is narrower than FULL, not shorter.
static func _metrics(size: Vector2, bottom: float,
		form := Form.FULL, half := WING_HALF, stretch := 1.0) -> Dictionary:
	if form == Form.WINGS:
		return _wing_metrics(size, bottom, half, stretch)
	var s := ui_scale(size)
	var gap: float = GAP * s
	var key_h: float = KEY_H * s * stretch
	var action_h: float = ACTION_H * s * stretch
	# SIDE stays unscaled. It is a margin against the edge of the glass rather
	# than a finger-sized quantity, and the pixel it is worth either way is not
	# one anybody is aiming at.
	var wide: float = size.x - SIDE * 2.0
	var kw: float = _key_w(wide, gap, form)

	return {
		"gap": gap, "key_h": key_h, "action_h": action_h, "wide": wide,
		"kw": kw,
		# The two ends of the bottom row, at iOS's proportion for shift and
		# backspace: half a letter wider than a letter. In FULL that lets the
		# seven centred letters leave exactly one gap either side. The split
		# forms size theirs differently: see `SPLIT_ACT_PITCH`.
		"act_w": (kw * 3.0 + gap) * 0.5,
		"top": bottom - action_h - gap - float(ROWS.size()) * (key_h + gap),
	}


## How much of the usable width one half of a split keyboard takes.
##
## The number that makes SPLIT a different shape rather than FULL with a seam in
## it. FULL divides the width by ten because ten is the longest row; dividing by
## five for a half would give each cluster the entire width back and the two
## halves would meet in the middle, which is FULL with extra steps.
##
## 0.42 leaves a sixth of the screen between the clusters. That is wide enough
## that neither thumb can reach across it — which is the whole point of the form,
## and also what makes the dead-zone rule in `_key_at` worth having — while still
## handing each half keys about four fifths the width of FULL's. The staggered
## rows under the top one reach half a key further in than this, so between them
## the gap is narrower. That is allowed, and it is what the gap is for.
const SPLIT_HALF := 0.42


## Ten to a row is the widest row in FULL, so it sets the key width and every
## other row is centred against it. Rows of differing key sizes read as broken.
static func _key_w(wide: float, gap: float, form: int) -> float:
	if form == Form.SPLIT:
		return (wide * SPLIT_HALF - gap * 4.0) / 5.0
	return (wide - gap * 9.0) / 10.0


## One key's width, for a caller that needs the measurement without the layout.
##
## `_key_at` is the one: in SPLIT it refuses taps more than a key's width from
## any key, so the lake between the halves stops typing letters, and it has to
## ask for that distance in the same units the rectangles came back in.
static func key_width(size: Vector2, form := Form.FULL, half := WING_HALF) -> float:
	if form == Form.WINGS:
		return float(_wing_metrics(size, 0.0, half)["kw"])
	return _key_w(size.x - SIDE * 2.0, GAP * ui_scale(size), form)


## Where the keys are, for a keyboard occupying the full width of `size` and
## sitting with its last row at the bottom of `bottom`.
##
## Returns rows of `{"id", "label", "rect"}`. `id` is a single letter for the
## letter keys, or "back" / "clear" / "fire" for the three actions — so the
## caller matches on a string rather than on a position, and the layout stays
## free to move.
##
## An id can appear twice: G and V in the split forms, FIRE held wide. The
## second copy carries a `"slot"` of its own ("g2", "fire2") so the game can
## press and pop the one under the thumb rather than both. Every other key's
## slot is its id; ask with `k.get("slot", k["id"])`. A split form's letters
## also carry `"half"`, 0 for the left and 1 for the right.
##
## DEL used to sit at the bottom left, sharing the action row with FIRE, and it
## was the single most complained-about thing on the screen: every phone keyboard
## anybody has ever used puts backspace at the right end of the bottom letter
## row, and thirty years of that beats whatever this game would prefer. So the
## bottom letter row now flanks ZXCVBNM the way iOS does — CLR where shift is,
## DEL where backspace is — and FIRE, freed of sharing, takes the whole action
## row. Every one of those is a bigger target than it was before.
static func keys(size: Vector2, bottom: float, form := Form.FULL,
		digits := false, half := WING_HALF, stretch := 1.0) -> Array:
	var m := _metrics(size, bottom, form, half, stretch)
	if form == Form.WINGS:
		var wings := _wing_keys(size, m, half)
		if digits:
			wings.append_array(_wing_digit_keys(size, m))
		return wings
	if form == Form.SPLIT:
		var split := _split_keys(size, m)
		if digits:
			split.append_array(_digit_keys(size, m))
		return split

	var out: Array = []
	var gap: float = m["gap"]
	var key_h: float = m["key_h"]
	var kw: float = m["kw"]
	var top: float = m["top"]
	var act_w: float = m["act_w"]
	# The block the ten-key row occupies, and where its left edge falls. CLR,
	# DEL and FIRE are placed against these rather than against the edges of the
	# screen. `kw` is derived from the viewport width, so the block *is* the full
	# width and `block_x` resolves to `SIDE` — the two are the same thing today,
	# and the block is the one that stays true if the ten keys are ever given
	# anything less than the whole of it.
	var block: float = kw * 10.0 + gap * 9.0
	var block_x: float = (size.x - block) * 0.5

	for r in ROWS.size():
		var row: String = ROWS[r]
		var span: float = float(row.length()) * kw + float(row.length() - 1) * gap
		var x: float = block_x + (block - span) * 0.5
		var y: float = top + float(r) * (key_h + gap)
		if r == ROWS.size() - 1:
			out.append({
				"id": "clear", "label": "CLR",
				"rect": Rect2(block_x, y, act_w, key_h),
			})
			out.append({
				"id": "back", "label": "DEL",
				"rect": Rect2(block_x + block - act_w, y, act_w, key_h),
			})
		for i in row.length():
			out.append({
				"id": row[i],
				"label": row[i].to_upper(),
				"rect": Rect2(x + float(i) * (kw + gap), y, kw, key_h),
			})

	# Fire owns the action row outright. It is pressed once per word, more often
	# than any single letter, and it is the press you make in the most hurry.
	var y2: float = top + float(ROWS.size()) * (key_h + gap)
	out.append({
		"id": "fire", "label": "FIRE",
		"rect": Rect2(block_x, y2, block, m["action_h"]),
	})
	if digits:
		out.append_array(_digit_keys(size, m))
	return out


## The number row, one row above the letters and centred, at FULL's key width
## whatever the form — eight keys across the whole glass, so there is no split to
## honour and no thumb that cannot reach. Added on top of the letters rather than
## pushing them down, so a letter key is exactly where it always is.
static func _digit_keys(size: Vector2, m: Dictionary) -> Array:
	var out: Array = []
	var gap: float = m["gap"]
	var key_h: float = m["key_h"]
	var kw: float = _key_w(size.x - SIDE * 2.0, gap, Form.FULL)
	var span: float = float(DIGITS.length()) * kw + float(DIGITS.length() - 1) * gap
	var x: float = (size.x - span) * 0.5
	var y: float = float(m["top"]) - key_h - gap
	for i in DIGITS.length():
		out.append({
			"id": DIGITS[i], "label": DIGITS[i],
			"rect": Rect2(x + float(i) * (kw + gap), y, kw, key_h),
		})
	return out


## SPLIT's keys: two thumb-sized halves pinned to the two edges of the glass.
##
## Each half is a copy of FULL's ten-key block cut at the seam. The left copy
## starts on the left margin and the right copy ends on the right margin, and a
## key is wherever it falls in its copy. So each row keeps FULL's stagger (see
## `SPLIT_ROWS`), and CLR and DEL land on the outer edges of the bottom row,
## where shift and backspace sit on every phone keyboard and the two thumbs are
## already resting. The two halves come out mirror images of each other, which
## is also what puts the lake in the middle of the glass.
##
## FIRE stays one key spanning the whole width rather than becoming a pair, one
## per half. A pair is better for the thumbs and worse for everything else: two
## keys that do the same thing can be pressed at once, and the second press of a
## double-fire lands on an empty line. One wide bar is reachable from either
## side, is where FIRE already is on the phone so the habit transfers intact,
## and cannot be pressed twice.
static func _split_keys(size: Vector2, m: Dictionary) -> Array:
	var out: Array = _split_letters(size, m)
	var y2: float = float(m["top"]) + float(SPLIT_ROWS.size()) \
		* (float(m["key_h"]) + float(m["gap"]))
	out.append({
		"id": "fire", "label": "FIRE",
		"rect": Rect2(SIDE, y2, m["wide"], m["action_h"]),
	})
	return out


## The letters and the two action keys of a split keyboard, without FIRE — which
## is the only thing SPLIT and WINGS disagree about.
static func _split_letters(size: Vector2, m: Dictionary) -> Array:
	var out: Array = []
	var gap: float = m["gap"]
	var key_h: float = m["key_h"]
	var kw: float = m["kw"]
	var act_w: float = SPLIT_ACT_PITCH * (kw + gap)
	var top: float = m["top"]
	# FULL's ten-key block at this key width, and where each half's copy of it
	# starts. Every position below is the one `keys` gives in FULL, measured
	# from one of these two origins instead of from the edge of the glass.
	var block: float = kw * 10.0 + gap * 9.0
	var origin: Array = [SIDE, size.x - SIDE - block]
	var last: int = ROWS.size() - 1

	for r in ROWS.size():
		var row: String = ROWS[r]
		var y: float = top + float(r) * (key_h + gap)
		var span: float = float(row.length()) * kw + float(row.length() - 1) * gap
		var indent: float = (block - span) * 0.5
		if r == last:
			out.append({
				"id": "clear", "label": "CLR", "half": 0,
				"rect": Rect2(origin[0], y, act_w, key_h),
			})
		for h in 2:
			var letters: String = SPLIT_ROWS[r][h]
			for ch in letters:
				var k := {
					"id": ch, "label": ch.to_upper(), "half": h,
					"rect": Rect2(float(origin[h]) + indent + float(row.find(ch)) * (kw + gap),
						y, kw, key_h),
				}
				# The right half's copy of a letter the left half also has.
				if h == 1 and String(SPLIT_ROWS[r][0]).contains(ch):
					k["slot"] = ch + "2"
				out.append(k)
		if r == last:
			out.append({
				"id": "back", "label": "DEL", "half": 1,
				"rect": Rect2(float(origin[1]) + block - act_w, y, act_w, key_h),
			})

	return out


## How far a split half reaches in from its edge of the glass, at its widest
## row. The halves mirror each other, so one number serves both.
static func _half_reach(keys: Array) -> float:
	var reach := 0.0
	for k: Dictionary in keys:
		if int(k.get("half", -1)) == 0:
			reach = maxf(reach, (k["rect"] as Rect2).end.x - SIDE)
	return reach


## Total height, so a caller can work out what is left for everything else.
##
## The emote key is deliberately *not* in here. It sits above the top letter row
## in space the board was already leaving empty, and folding it into the height
## would push `PORTRAIT_BOARD_TOP` down and shrink the playfield on every phone —
## which is a real cost, paid on every screen, for a control used a handful of
## times a match. So it hangs off the top of the band and is hit-tested ahead of
## the keyboard rather than as part of it.
##
## Both forms have three letter rows and one action row, so this is the same sum
## either way — SPLIT is narrower, not shorter, which is why `form` does not
## appear. It is still taken, so that a caller cannot be written that asks about
## the height of one form and is silently answered about the other.
static func height(size: Vector2, form := Form.FULL, digits := false,
		half := WING_HALF, stretch := 1.0) -> float:
	var rows := float(ROWS.size()) + (1.0 if digits else 0.0)
	if form == Form.WINGS:
		# The letter rows, and the row of FIRE bars under them.
		var m := _wing_metrics(size, 0.0, half, stretch)
		return (rows + 1.0) * (float(m["key_h"]) + float(m["gap"]))
	return (rows * (KEY_H * stretch + GAP) + ACTION_H * stretch + GAP) * ui_scale(size)


## The `stretch` that makes a bottom-bar keyboard `want` units tall: how much
## taller than written its keys have to be. Only the keys grow. The gaps stay
## where they are and so does the type on the caps, so a taller keyboard is a
## bigger target rather than a louder one.
##
## For the iPhone Duo held as a laptop, whose lower half lies on the table and is
## all keyboard. The caller decides how far the answer may go either way.
static func stretch_to(size: Vector2, want: float, digits := false) -> float:
	var rows := float(ROWS.size()) + (1.0 if digits else 0.0)
	var s := ui_scale(size)
	var fixed: float = (rows + 1.0) * GAP * s
	return (want - fixed) / ((rows * KEY_H + ACTION_H) * s)


## How much to multiply a type size by so the lettering tracks the keys.
##
## The same number as `ui_scale`, because the keys are again sized by the same
## number. It stays a function of its own so the two stay locked together by
## construction — a cap is a fixed fraction of the key it is printed on, whatever
## decides how big that key is — and so the ten callers that want "as big as the
## keys got" do not have to know which that is.
static func type_scale(size: Vector2, form := Form.FULL, half := WING_HALF) -> float:
	if form == Form.WINGS:
		# A cap is a fixed fraction of its key, and these keys are not the
		# phone's, so the type follows the key rather than the viewport.
		return float(_wing_metrics(size, 0.0, half)["key_h"]) / KEY_H
	return ui_scale(size)


## How tall the emote key is, and how far above the letters it floats.
const EMOTE_H := 54.0
const EMOTE_RISE := 10.0


## The emote key, sitting directly above P.
##
## Above P specifically because it is the far right of the top row: the only
## letter with nothing above it and no neighbour to its right, so a thumb
## overshooting it lands on screen furniture rather than on another letter. It is
## also the corner a right thumb reaches without crossing the board.
##
## Narrower than P on purpose. It is a hold-to-open control, so a stray tap costs
## nothing — but a stray tap that *misses P* costs a letter, and the whole point
## of the last keyboard pass was that letters are the thing you must not miss.
## In SPLIT, P is the last key of the right half's top row and that row is
## aligned to the right margin — so "right-aligned to P" resolves to the margin
## itself, and the rule that put this key in the corner on a phone puts it in
## the same corner on a tablet without being told about halves at all.
static func emote_rect(size: Vector2, bottom: float,
		form := Form.FULL, half := WING_HALF, stretch := 1.0) -> Rect2:
	var m := _metrics(size, bottom, form, half, stretch)
	var s := type_scale(size, form, half)
	var kw: float = m["kw"]
	var w: float = kw * 0.86
	# Right-aligned to P rather than centred on it, so the key and the letter
	# share the edge the thumb is already aiming at.
	var x: float = size.x - SIDE - w
	if form == Form.FULL:
		# Off the left edge of the key block, not of the screen — see `keys`.
		var gap: float = m["gap"]
		var block_x: float = (size.x - (kw * 10.0 + gap * 9.0)) * 0.5
		x = block_x + 9.0 * (kw + gap) + (kw - w)
	return Rect2(x, float(m["top"]) - (EMOTE_H + EMOTE_RISE) * s, w, EMOTE_H * s)


## WINGS' measurements. Its own function because every one of them is derived
## from different things than the bottom-bar forms: the key width from the width
## of a wing rather than of the glass, and the key height from the *height* of the
## viewport rather than from a fixed 92.
static func _wing_metrics(size: Vector2, bottom: float,
		half := WING_HALF, stretch := 1.0) -> Dictionary:
	var gap: float = GAP
	var key_h: float = clampf(size.y * WING_KEY_H_FRAC, WING_KEY_H_MIN, WING_KEY_H_MAX) \
		* stretch
	var kw: float = (size.x * half - SIDE - gap * 4.0) / 5.0
	# Three rows of letters and the FIRE row under them: four rows tall, and `top`
	# is the top of the first letter row.
	var rows := float(ROWS.size()) + 1.0
	return {
		"gap": gap, "key_h": key_h, "action_h": key_h, "wide": size.x - SIDE * 2.0,
		"kw": kw,
		"act_w": (kw * 3.0 + gap) * 0.5,
		"top": bottom - rows * key_h - (rows - 1.0) * gap,
	}


## One wing key's height, for a caller that wants the FIRE bar's thickness — the
## board's bottom edge is measured from the top of it, not from the top of the
## letter rows, because the lake runs down to FIRE and the wings are beside it.
static func wing_key_h(size: Vector2) -> float:
	return float(_wing_metrics(size, 0.0)["key_h"])


## The clear space between the two wings, as (left edge, right edge): where the
## board stands, and where FIRE is.
##
## Measured off the keys themselves, at the widest row of each half. The halves
## are ragged on their inner edge, so a board sized against one row stands on
## the keys of another. The first render of this layout had the board's right
## edge sitting on the Y. The staggered rows (ASDFG, CLR+ZXCV and their mirrors)
## are the widest, half a key wider than QWERT and YUIOP.
static func lake(size: Vector2, half := WING_HALF) -> Vector2:
	var m := _wing_metrics(size, 0.0, half)
	var gap: float = m["gap"]
	var reach := _half_reach(_split_letters(size, m))
	return Vector2(SIDE + reach + gap * 2.0, size.x - SIDE - reach - gap * 2.0)


## WINGS' keys: SPLIT's two halves, and a FIRE bar under each.
##
## One per thumb. The first cut of this layout stood a single FIRE bar between the
## halves, under the board, on the reasoning that two keys that do the same thing
## can be pressed at once and a lone bar cannot. It was the wrong trade: FIRE is
## the press made most often and in the most hurry, and in the middle of a glass
## held in two hands it is further from both thumbs than any letter is. Each bar
## is as wide as the bottom row above it and ends where it does, so it sits
## exactly under the thumb that is already there. Two thumbs landing together is
## handled by the game (`_press_key_input`), which takes the second as the same
## press.
static func _wing_keys(size: Vector2, m: Dictionary, _half := WING_HALF) -> Array:
	var out: Array = _split_letters(size, m)
	var key_h: float = m["key_h"]
	var gap: float = m["gap"]
	var w := _half_reach(out)
	var y: float = float(m["top"]) + float(ROWS.size()) * (key_h + gap)
	out.append({
		"id": "fire", "label": "FIRE",
		"rect": Rect2(SIDE, y, w, key_h),
	})
	out.append({
		"id": "fire", "label": "FIRE", "slot": "fire2",
		"rect": Rect2(size.x - SIDE - w, y, w, key_h),
	})
	return out


## The number row for a wide screen: two fours, one above each wing's top row.
static func _wing_digit_keys(size: Vector2, m: Dictionary) -> Array:
	var out: Array = []
	var gap: float = m["gap"]
	var key_h: float = m["key_h"]
	var kw: float = m["kw"]
	var y: float = float(m["top"]) - key_h - gap
	var half: int = DIGITS.length() / 2
	for i in DIGITS.length():
		var x: float
		if i < half:
			x = SIDE + float(i) * (kw + gap)
		else:
			var j: int = i - half
			x = size.x - SIDE - float(half - j) * kw - float(half - 1 - j) * gap
		out.append({
			"id": DIGITS[i], "label": DIGITS[i],
			"rect": Rect2(x, y, kw, key_h),
		})
	return out
