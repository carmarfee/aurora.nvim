-- 选择雨声采样
local function track(level)
  if level > 3 then
    return "storm.wav"
  end
  return "rain.wav"
end

local level = 5
local file = track(level)
print("Play " .. file)
