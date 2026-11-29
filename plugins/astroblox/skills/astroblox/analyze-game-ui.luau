-- AstroBlox: read-only analysis of the open place for interface design. Changes nothing.
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")

local function hex(c)
	return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
end
local function bump(t, k, w)
	t[k] = (t[k] or 0) + (w or 1)
end
local function top(t, n)
	local arr = {}
	for k, v in pairs(t) do
		table.insert(arr, { k, v })
	end
	table.sort(arr, function(a, b)
		return a[2] > b[2]
	end)
	local out = {}
	for i = 1, math.min(n, #arr) do
		table.insert(out, arr[i][1])
	end
	return out
end
local function fontName(d)
	local ok, family = pcall(function()
		return d.FontFace.Family
	end)
	if ok and type(family) == "string" then
		return string.match(family, "([%w]+)%.json$") or family
	end
	return tostring(d.Font)
end

local fonts, colors, strokes, corners = {}, {}, {}, {}
local screens, images, visited = {}, 0, 0

-- 1. Existing interfaces in StarterGui.
for _, gui in ipairs(StarterGui:GetChildren()) do
	if gui:IsA("ScreenGui") then
		local info = { name = gui.Name, elements = 0, astroblox = gui:GetAttribute("AstroBloxKind") ~= nil, enabled = gui.Enabled }
		for _, d in ipairs(gui:GetDescendants()) do
			if d:IsA("GuiObject") then
				info.elements = info.elements + 1
				local area = math.max(1, d.AbsoluteSize.X * d.AbsoluteSize.Y)
				if d.BackgroundTransparency < 0.9 then
					bump(colors, hex(d.BackgroundColor3), area)
				end
				if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
					bump(fonts, fontName(d))
					bump(colors, hex(d.TextColor3), 200)
				elseif d:IsA("ImageLabel") or d:IsA("ImageButton") then
					images = images + 1
				end
			elseif d:IsA("UIStroke") then
				bump(strokes, tostring(math.floor(d.Thickness * 2 + 0.5) / 2))
				bump(colors, hex(d.Color), 300)
			elseif d:IsA("UICorner") then
				bump(corners, d.CornerRadius.Scale > 0 and "round" or tostring(d.CornerRadius.Offset))
			end
			visited = visited + 1
			if visited % 2000 == 0 then
				task.wait()
			end
		end
		table.insert(screens, info)
	end
end

-- 2. Scripts: currencies next to leaderstats, products and passes, game systems.
local currencies, products, systems = {}, {}, {}
local SYSTEMS = {
	pets = { "pet" },
	eggs = { "egg", "hatch" },
	rebirth = { "rebirth" },
	trading = { "trade" },
	quests = { "quest", "mission" },
	codes = { "redeem", "promocode" },
	season = { "season", "battlepass" },
	inventory = { "inventory" },
	shop = { "shop", "store" },
	upgrades = { "upgrade" },
	combat = { "damage", "weapon", "sword" },
	obby = { "checkpoint", "stage" },
	tycoon = { "tycoon", "dropper" },
	clicker = { "click" },
}
local function product(id, kind)
	if not products[id] then
		products[id] = kind
	end
end
local scanned = 0
local all = game:GetDescendants()
for i, s in ipairs(all) do
	if i % 5000 == 0 then
		task.wait()
	end
	if s:IsA("LuaSourceContainer") and scanned < 500 then
		local ok, src = pcall(function()
			return s.Source
		end)
		if ok and type(src) == "string" and #src < 400000 then
			scanned = scanned + 1
			if string.find(src, "leaderstats", 1, true) then
				for name in string.gmatch(src, '%.Name%s*=%s*"([^"]+)"') do
					if name ~= "leaderstats" and #name <= 24 then
						bump(currencies, name)
					end
				end
			end
			for id in string.gmatch(src, "PromptProductPurchase%s*%(%s*[%w_%.]+%s*,%s*(%d+)") do
				product(id, "product")
			end
			for id in string.gmatch(src, "PromptGamePassPurchase%s*%(%s*[%w_%.]+%s*,%s*(%d+)") do
				product(id, "gamepass")
			end
			for id in string.gmatch(src, "UserOwnsGamePassAsync%s*%(%s*[%w_%.]+%s*,%s*(%d+)") do
				product(id, "gamepass")
			end
			for id in string.gmatch(src, "[Pp]roduct[%w_]*%s*[=:]%s*(%d%d%d%d%d%d+)") do
				product(id, "product")
			end
			for id in string.gmatch(src, "[Gg]ame[Pp]ass[%w_]*%s*[=:]%s*(%d%d%d%d%d+)") do
				product(id, "gamepass")
			end
			local lower = string.lower(src)
			for system, words in pairs(SYSTEMS) do
				for _, w in ipairs(words) do
					if string.find(lower, w, 1, true) then
						bump(systems, system)
						break
					end
				end
			end
		end
	end
end

local productList = {}
for id, kind in pairs(products) do
	if #productList < 30 then
		table.insert(productList, { id = tonumber(id), kind = kind })
	end
end

-- 3. Mood: lighting and the top-level map.
local map = {}
for _, c in ipairs(workspace:GetChildren()) do
	if #map < 30 and not c:IsA("Camera") and not c:IsA("Terrain") then
		table.insert(map, c.Name)
	end
end

return HttpService:JSONEncode({
	place = game.Name,
	placeId = game.PlaceId,
	existingUi = screens,
	fonts = top(fonts, 5),
	palette = top(colors, 8),
	strokeThickness = top(strokes, 3),
	corners = top(corners, 3),
	uiImages = images,
	currencies = top(currencies, 6),
	products = productList,
	systems = top(systems, 10),
	lighting = {
		clockTime = Lighting.ClockTime,
		ambient = hex(Lighting.Ambient),
		outdoorAmbient = hex(Lighting.OutdoorAmbient),
		sky = Lighting:FindFirstChildOfClass("Sky") ~= nil,
	},
	map = map,
	scriptsScanned = scanned,
})
