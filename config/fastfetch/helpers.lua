-- ~/.config/fastfetch/helpers.lua
-- Pomocnicze funkcje do configu fastfetch (sandbox Lua nie ma os/io/utf8)

local esc = string.char(27)

local function hexrgb(h)
    h = h:gsub("^#", "")
    return tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16)
end

-- dzieli string na znaki UTF-8 (bez biblioteki utf8)
local function chars(s)
    local out, i, n = {}, 1, #s
    while i <= n do
        local b = s:byte(i)
        local len = 1
        if b >= 240 then len = 4
        elseif b >= 224 then len = 3
        elseif b >= 192 then len = 2 end
        out[#out + 1] = s:sub(i, i + len - 1)
        i = i + len
    end
    return out
end

-- tekst z gradientem między dowolną liczbą kolorów (np. {"#b3554a", "#d6b36a"})
function ff_gradient(text, stops, bold)
    local cols = {}
    for _, h in ipairs(stops) do
        local r, g, b = hexrgb(h)
        cols[#cols + 1] = { r, g, b }
    end
    if #cols == 1 then cols[2] = cols[1] end

    local cs = chars(text)
    local n = #cs
    local out = {}

    for i, ch in ipairs(cs) do
        local t = (n > 1) and ((i - 1) / (n - 1)) or 0
        local pos = t * (#cols - 1)
        local idx = math.floor(pos) + 1
        if idx > #cols - 1 then idx = #cols - 1 end
        local f = pos - (idx - 1)
        local a, b = cols[idx], cols[idx + 1]

        local r = math.floor(a[1] + (b[1] - a[1]) * f + 0.5)
        local g = math.floor(a[2] + (b[2] - a[2]) * f + 0.5)
        local bl = math.floor(a[3] + (b[3] - a[3]) * f + 0.5)

        out[#out + 1] = esc .. (bold and "[1;38;2;" or "[38;2;")
            .. r .. ";" .. g .. ";" .. bl .. "m" .. ch
    end

    return table.concat(out) .. esc .. "[0m"
end

-- pozioma linia z gradientem (domyślnie znak ─)
function ff_rule(width, stops, char)
    return ff_gradient(string.rep(char or "─", width), stops, false)
end
