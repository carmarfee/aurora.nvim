-- The night palette is also the starting point for every other variant.
local base = {
  bg = "#201F37",
  text = "#E7E0FF",
  keyword = "#CD9CFF",
  func = "#62E6FA",
  type = "#FFA5D9",
  string = "#77F2BE",
  number = "#FFC079",
  comment = "#ABA5CF",
  accent = "#B19BFF",
  line = "#35315A",
  bar = "#2C2A4B",
  punctuation = "#C2B5ED",
  selection = "#4B4673",
  error = "#FF889F",
  inlay = "#A4B6D8",
  border = "#776FA6",
  diff_add = "#19433F",
  diff_delete = "#4B293F",
  diff_change = "#2A375D",
  diff_text = "#485686",
}

-- Tune the three backgrounds and the color shared by comments and line numbers.
local variants = {
  night = {},
  deep = { bg = "#1A1633", line = "#342963", bar = "#2A234E", comment = "#A59CCB" },
  mist = { bg = "#26283B", line = "#353950", bar = "#2E3147", comment = "#B1ADD3" },
}

-- Look up terminal indexes by role, even when two roles share an RGB color.
local indexed = {
  bg = 235,
  text = 189,
  keyword = 183,
  func = 81,
  type = 218,
  string = 121,
  number = 216,
  comment = 146,
  accent = 141,
  line = 238,
  bar = 236,
  punctuation = 147,
  selection = 60,
  error = 211,
  inlay = 153,
  border = 103,
  diff_add = 23,
  diff_delete = 52,
  diff_change = 17,
  diff_text = 60,
}

-- Approximate literal RGB overrides with the xterm cube and grayscale ramp.
-- Indexes 0-15 are defined by the user's terminal, so don't guess those.
local function nearest(hex)
  local r, g, b = tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
  local best, distance = nil, math.huge
  local function consider(i, red, green, blue)
    local d = (red - r) ^ 2 + (green - g) ^ 2 + (blue - b) ^ 2
    if d < distance then
      best, distance = i, d
    end
  end
  local steps = { 0, 95, 135, 175, 215, 255 }
  for n = 0, 215 do
    consider(16 + n, steps[math.floor(n / 36) + 1], steps[math.floor(n / 6) % 6 + 1], steps[n % 6 + 1])
  end
  for n = 0, 23 do
    local gray = 8 + n * 10
    consider(232 + n, gray, gray, gray)
  end
  return best
end

return { base = base, variants = variants, indexed = indexed, nearest = nearest }
