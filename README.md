# Variable-Width Kerning

Turns the Gen 1 recomp's monospaced tile font into a variable-width one.

THIS WAS MAINLY CREATED TO SUPPORT OTHER MODS THAT CHANGE TEXT.
The purpose of this mod is to conserve space when displaying text in
bryanthaboi's Gen 1 Recomp so that each line can house a little more text. 
Using this alone without any mods that require it will simply result in
less random s p a c e s  b e t w e e n  l e t t e r s and more space
at the end of a line. 

Every glyph in the GameBoy font normally advances a flat 8 pixels, so a
one-pixel-wide `i` takes exactly as much room as a `w`. This mod trims the
advance of the skinny glyphs (and nudges a few so the saved space is balanced
on both sides), which reads much cleaner and reclaims a lot of horizontal space
in dialogue, menus and battle text.

## What it changes

| Glyphs | Advance (was 8) | Extra |
|---|---|---|
| `i` `l` | 3 | drawn 2px left |
| `j` | 6 | drawn 1px left |
| `n` | 7 | drawn 1px left |
| `t` `u` `v` `h` `y` `'l` | 7 | — |
| space `'` | 6 | — |
| `.` `,` | 4 | — |

All the values live in the `GLYPH_ADVANCE` / `GLYPH_XSHIFT` tables at the top of
`main.lua`, keyed by glyph code — easy to tune or extend to more letters.

## Notes

- Works on the vanilla tile font (Red / Blue / Yellow). It has **no effect while
  a TrueType font is active.**
- Pure engine hook — ships no art or ROM-derived content. It wraps
  `Font.advanceOf` (glyph width, which also drives line-wrapping) and
  `Font.drawCode` (glyph position). Both wraps are idempotent.
- Requires the `engine_internals` permission (to access the Font module).

## Install

Drag `variable_width_kerning.zip` into the game, or drop this folder under
`mods/`. It's enabled by default.
