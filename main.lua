-- Variable-Width Kerning  (Gen 1 recomp tile font)
-- ============================================================================
-- The GameBoy tile font is monospaced: every glyph advances a flat 8px, so
-- skinny letters like "i" and "l" (one pixel of ink) waste most of their cell.
-- This mod gives a handful of glyphs a custom advance -- and, where the ink
-- sits off-centre, a small draw offset so the reclaimed space is balanced
-- rather than dumped on one side.  The result reads like a proper
-- variable-width font and saves a lot of horizontal room in every text box,
-- menu and battle line.
--
-- Pure engine hook, no assets.  It wraps two Font functions:
--   * Font.advanceOf(code) -- the glyph's width, used by BOTH drawing and
--     line-wrapping, so wrapping stays correct.
--   * Font.drawCode(code,x,y) -- where the glyph is drawn, for the re-centering.
-- Both wraps are idempotent (they stash the originals), so re-enabling the mod
-- or stacking it alongside another that does the same never compounds.
--
-- Works on the vanilla tile font (Red / Blue / Yellow).  It has no effect while
-- a TrueType font is active.  Needs the engine_internals permission to require
-- the Font module.
--
-- Glyph codes are the game's own font codes (main page, base 0x80): A-Z start
-- at 0x80, a-z at 0xA0, with space/punctuation as noted below.
-- ============================================================================

-- Horizontal space each listed glyph takes, in pixels (the default is 8).
local GLYPH_ADVANCE = {
  [0xA8] = 3,  -- i
  [0xAB] = 3,  -- l
  [0xA9] = 6,  -- j
  [0x7F] = 6,  -- space
  [0xE8] = 4,  -- .
  [0xE0] = 6,  -- '
  [0xF4] = 4,  -- ,
  [0xB3] = 7,  -- t
  [0xB4] = 7,  -- u
  [0xB5] = 7,  -- v
  [0xA7] = 7,  -- h
  [0xAD] = 7,  -- n
  [0xB8] = 7,  -- y
  [0xBC] = 7,  -- 'l ligature
}

-- Draw offset (px, negative = left) to re-centre a glyph whose ink sits toward
-- the right of its cell, once its advance has been trimmed.
local GLYPH_XSHIFT = {
  [0xA8] = -2,  -- i
  [0xAB] = -2,  -- l
  [0xA9] = -1,  -- j
  [0xAD] = -1,  -- n
}

return function(mod)
  local ok, Font = pcall(require, "src.render.Font")
  if not (ok and Font and (Font.advanceOf or Font._origAdvanceOf)) then
    mod.log:warn("Font module unavailable; kerning not applied")
    return
  end

  -- glyph widths (also drives line-wrap)
  Font._origAdvanceOf = Font._origAdvanceOf or Font.advanceOf
  local baseAdvance = Font._origAdvanceOf
  Font.advanceOf = function(code)
    return GLYPH_ADVANCE[code] or baseAdvance(code)
  end

  -- glyph positions, so trimmed glyphs stay centred
  if Font.drawCode and next(GLYPH_XSHIFT) then
    Font._origDrawCode = Font._origDrawCode or Font.drawCode
    local baseDraw = Font._origDrawCode
    Font.drawCode = function(code, x, y)
      local dx = GLYPH_XSHIFT[code]
      return baseDraw(code, dx and (x + dx) or x, y)
    end
  end

  mod.log:info("variable-width kerning applied")
end
