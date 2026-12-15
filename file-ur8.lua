--=============================================================
--  ROB RUSH // VENICE  —  CLIENT  v2.3.0  (Delta-safe)
--=============================================================
local VERSION = "2.3.0"

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Tween      = game:GetService("TweenService")
local Lighting   = game:GetService("Lighting")

local LP  = Players.LocalPlayer
local CAM = workspace.CurrentCamera
local VG  = getgenv or function() return _G end

local ACCENT      = Color3.fromRGB(0, 210, 130)
local ACCENT_DIM  = Color3.fromRGB(22, 78, 52)
local BG          = Color3.fromRGB(20, 22, 27)
local ROW         = Color3.fromRGB(32, 35, 42)
local TEXT        = Color3.fromRGB(235, 238, 242)
local MUTED       = Color3.fromRGB(140, 148, 158)

local CONNS = {}
local function conn(c) table.insert(CONNS, c) return c end

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do pcall(function() o[k] = v end) end
	if parent then o.Parent = parent end
	return o
end

local function corner(obj, r)
	new("UICorner", { CornerRadius = UDim.new(0, r or 6) }, obj)
	return obj
end

local function pad(obj, p)
	new("UIPadding", {
		PaddingLeft = UDim.new(0, p), PaddingRight = UDim.new(0, p),
		PaddingTop = UDim.new(0, p), PaddingBottom = UDim.new(0, p),
	}, obj)
	return obj
end

local IS_MOBILE = UIS.TouchEnabled and not UIS.MouseEnabled

local guiInset = Vector2.new(0, 36)
pcall(function()
	local gs = game:GetService("GuiService")
	guiInset = gs:GetGuiInset()
end)

local EXCLUDE = Enum.RaycastFilterType.Blacklist
do
	local ok, e = pcall(function() return Enum.RaycastFilterType.Exclude end)
	if ok and e then EXCLUDE = e end
end

--=============================================================
--  DRAWING WRAPPER (toleran Delta)
--=============================================================
local hasDrawing = false
if type(Drawing) == "table" then
	hasDrawing = pcall(function()
		local t = Drawing.new("Square")
		if not t then error("no square") end
		pcall(function() t:Remove() end)
		return true
	end)
end

local DW = {}
DW.__index = function(t, k)
	local m = rawget(DW, k)
	if m then return m end
	local o = rawget(t, "_o")
	if not o then return nil end
	local ok, v = pcall(function() return o[k] end)
	if ok then return v end
	return nil
end
DW.__newindex = function(t, k, v)
	local o = rawget(t, "_o")
	if not o then return end
	pcall(function() o[k] = v end)
end

function DW:Remove()
	local o = rawget(self, "_o")
	if o then pcall(function() o:Remove() end) end
end

local function dnew(class, props)
	local ok, obj = pcall(Drawing.new, class)
	local t = setmetatable({ _o = (ok and obj) or nil }, DW)
	if props then
		for k, v in pairs(props) do t[k] = v end
	end
	return t
end

--=============================================================
--  GUI
--=============================================================
local parentGui
if gethui then
	local ok, h = pcall(gethui)
	if ok and h then parentGui = h end
end
if not parentGui then
	local ok, c = pcall(function() return game:GetService("CoreGui") end)
	if ok and c then parentGui = c end
end
if not parentGui then parentGui = LP:WaitForChild("PlayerGui") end

local gui = new("ScreenGui", {
	Name = "RR_GUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 999,
}, parentGui)

local toggleBtn = corner(new("TextButton", {
	Name = "Toggle",
	Size = UDim2.fromOffset(54, 54),
	Position = UDim2.new(1, -70, 0.30, 0),
	BackgroundColor3 = BG,
	Text = "RR",
	TextColor3 = ACCENT,
	Font = Enum.Font.GothamBold,
	TextSize = 18,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	ZIndex = 50,
}, gui), 27)
new("UIStroke", { Color = ACCENT, Thickness = 1.5, Transparency = 0.45 }, toggleBtn)

local aimBtn = corner(new("TextButton", {
	Name = "AimBtn",
	Size = UDim2.fromOffset(54, 54),
	Position = UDim2.new(1, -70, 0.30, 66),
	BackgroundColor3 = BG,
	Text = "AIM",
	TextColor3 = ACCENT,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	ZIndex = 50,
}, gui), 27)
new("UIStroke", { Color = ACCENT, Thickness = 1.5, Transparency = 0.45 }, aimBtn)

local PANEL_W = math.floor(math.min(300, math.max((CAM.ViewportSize.X or 720) * 0.86, 220)))
local PANEL_X = 12

local panel = corner(new("Frame", {
	Name = "Panel",
	Size = UDim2.new(0, PANEL_W, 0.60, 0),
	Position = UDim2.new(0, PANEL_X, 0.12, 0),
	BackgroundColor3 = BG,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 40,
}, gui), 12)
new("UIStroke", { Color = Color3.fromRGB(48, 52, 60), Thickness = 1 }, panel)

local header = new("Frame", {
	Name = "Header",
	Size = UDim2.new(1, 0, 0, 40),
	BackgroundColor3 = Color3.fromRGB(26, 29, 35),
	BorderSizePixel = 0,
	ZIndex = 41,
}, panel)
corner(header, 12)
new("Frame", {
	Size = UDim2.new(1, 0, 0, 14),
	Position = UDim2.new(0, 0, 1, -14),
	BackgroundColor3 = header.BackgroundColor3,
	BorderSizePixel = 0,
	ZIndex = 41,
}, header)

new("TextLabel", {
	Size = UDim2.new(1, -46, 1, 0),
	Position = UDim2.fromOffset(12, 0),
	BackgroundTransparency = 1,
	Text = "ROB RUSH // VENICE",
	TextColor3 = TEXT,
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextXAlignment = Enum.TextXAlignment.Left,
	ZIndex = 42,
}, header)

local closeBtn = new("TextButton", {
	Size = UDim2.fromOffset(32, 32),
	Position = UDim2.new(1, -38, 0, 4),
	BackgroundColor3 = Color3.fromRGB(46, 50, 58),
	Text = "×",
	TextColor3 = TEXT,
	TextSize = 20,
	Font = Enum.Font.GothamBold,
	AutoButtonColor = false,
	BorderSizePixel = 0,
	ZIndex = 42,
}, header)
corner(closeBtn, 8)

local body = new("ScrollingFrame", {
	Name = "Body",
	Size = UDim2.new(1, 0, 1, -40),
	Position = UDim2.fromOffset(0, 40),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollBarThickness = 4,
	ScrollBarImageColor3 = ACCENT,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ZIndex = 41,
}, panel)
pad(body, 10)
new("UIListLayout", {
	Padding = UDim.new(0, 5),
	SortOrder = Enum.SortOrder.LayoutOrder,
}, body)

--=============================================================
--  WIDGETS
--=============================================================
local order = 0
local function nextOrder() order = order + 1 return order end

local function section(name)
	return new("TextLabel", {
		Size = UDim2.new(1, 0, 0, 20),
		BackgroundTransparency = 1,
		Text = string.upper(name),
		TextColor3 = MUTED,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		LayoutOrder = nextOrder(),
	}, body)
end

local function toggleRow(label, default, callback)
	local row = corner(new("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = ROW,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Text = "",
		LayoutOrder = nextOrder(),
	}, body), 7)

	local txt = new("TextLabel", {
		Size = UDim2.new(1, -44, 1, 0),
		Position = UDim2.fromOffset(10, 0),
		BackgroundTransparency = 1,
		Text = label,
		TextColor3 = TEXT,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)

	local pill = corner(new("Frame", {
		Size = UDim2.fromOffset(22, 12),
		Position = UDim2.new(1, -32, 0.5, -6),
		BackgroundColor3 = Color3.fromRGB(58, 62, 70),
		BorderSizePixel = 0,
	}, row), 6)

	local state = default and true or false

	local function paint()
		row.BackgroundColor3 = state and ACCENT_DIM or ROW
		txt.TextColor3 = state and ACCENT or TEXT
		pill.BackgroundColor3 = state and ACCENT or Color3.fromRGB(58, 62, 70)
	end

	local function set(v)
		state = v and true or false
		paint()
		if callback then task.spawn(callback, state) end
	end

	row.MouseButton1Click:Connect(function() set(not state) end)
	paint()
	return { set = set, get = function() return state end }
end

local function sliderRow(label, min, max, default, suffix, callback)
	local wrap = corner(new("Frame", {
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundColor3 = ROW,
		BorderSizePixel = 0,
		LayoutOrder = nextOrder(),
	}, body), 7)

	local txt = new("TextLabel", {
		Size = UDim2.new(1, -20, 0, 18),
		Position = UDim2.fromOffset(10, 4),
		BackgroundTransparency = 1,
		Text = label,
		TextColor3 = TEXT,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, wrap)

	local track = corner(new("Frame", {
		Size = UDim2.new(1, -20, 0, 6),
		Position = UDim2.new(0, 10, 1, -14),
		BackgroundColor3 = Color3.fromRGB(52, 56, 64),
		BorderSizePixel = 0,
	}, wrap), 3)

	local fill = corner(new("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = ACCENT,
		BorderSizePixel = 0,
	}, track), 3)

	local value = default
	local dragging = false

	local function paint()
		fill.Size = UDim2.new((value - min) / (max - min), 0, 1, 0)
		txt.Text = label .. "  " .. math.floor(value + 0.5) .. (suffix or "")
	end

	local function apply(x)
		local frac = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		value = math.floor(min + (max - min) * frac + 0.5)
		paint()
		if callback then callback(value) end
	end

	track.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			apply(i.Position.X)
		end
	end)
	conn(UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			apply(i.Position.X)
		end
	end))
	conn(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))

	paint()
	return { get = function() return value end }
end

local function keybindRow(label, defaultKey, callback)
	local row = corner(new("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = ROW,
		AutoButtonColor = false,
		BorderSizePixel = 0,
		Text = "",
		LayoutOrder = nextOrder(),
	}, body), 7)

	new("TextLabel", {
		Size = UDim2.new(1, -70, 1, 0),
		Position = UDim2.fromOffset(10, 0),
		BackgroundTransparency = 1,
		Text = label,
		TextColor3 = TEXT,
		Font = Enum.Font.Gotham,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, row)

	local val = corner(new("TextLabel", {
		Size = UDim2.fromOffset(56, 22),
		Position = UDim2.new(1, -64, 0.5, -11),
		BackgroundColor3 = ACCENT_DIM,
		Text = defaultKey.Name,
		TextColor3 = ACCENT,
		Font = Enum.Font.GothamBold,
		TextSize = 11,
		BorderSizePixel = 0,
	}, row), 6)

	local state = defaultKey
	local capturing = false

	row.MouseButton1Click:Connect(function()
		if capturing then return end
		capturing = true
		val.Text = "..."
		local c
		c = UIS.InputBegan:Connect(function(i, gp)
			if gp then return end
			if i.KeyCode == Enum.KeyCode.Unknown then return end
			capturing = false
			c:Disconnect()
			state = i.KeyCode
			val.Text = state.Name
			if callback then callback(state) end
		end)
	end)

	return { get = function() return state end }
end

--=============================================================
--  DRAGGING
--=============================================================
local function draggable(frame, handle, clampToScreen)
	local drag, startPos, startIn, moved = false, nil, nil, false

	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag, startPos, startIn, moved = true, frame.Position, i.Position, false
		end
	end)

	conn(UIS.InputChanged:Connect(function(i)
		if not drag then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			local d = i.Position - startIn
			if math.abs(d.X) > 4 or math.abs(d.Y) > 4 then moved = true end
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
				startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))

	conn(UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag = false
			if clampToScreen then
				local vp = CAM.ViewportSize
				local abs = frame.AbsolutePosition
				local size = frame.AbsoluteSize
				frame.Position = UDim2.fromOffset(
					math.clamp(abs.X, 0, math.max(vp.X - size.X, 0)),
					math.clamp(abs.Y, 0, math.max(vp.Y - size.Y, 0)))
			end
		end
	end))

	return function() return moved end
end

local toggleMoved = draggable(toggleBtn, toggleBtn, true)
draggable(panel, header, true)

--=============================================================
--  OPEN / CLOSE
--=============================================================
local isOpen = true

local function setOpen(open)
	isOpen = open
	if open then
		panel.Visible = true
		panel.Position = UDim2.new(0, PANEL_X - PANEL_W - 20, 0.12, 0)
		Tween:Create(panel, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = UDim2.new(0, PANEL_X, 0.12, 0) }):Play()
	else
		local t = Tween:Create(panel, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = UDim2.new(0, PANEL_X - PANEL_W - 20, 0.12, 0) })
		t:Play()
		t.Completed:Once(function()
			if not isOpen then panel.Visible = false end
		end)
	end
	toggleBtn.BackgroundColor3 = open and ACCENT_DIM or BG
end

toggleBtn.MouseButton1Click:Connect(function()
	if toggleMoved() then return end
	setOpen(not isOpen)
end)
closeBtn.MouseButton1Click:Connect(function() setOpen(false) end)

--=============================================================
--  SHARED
--=============================================================
local function passTeam(plr, useTeam)
	if plr == LP then return false end
	if useTeam and plr.Team and LP.Team and plr.Team == LP.Team then return false end
	return true
end

local function screenOf(worldPos)
	local sp, on = CAM:WorldToViewportPoint(worldPos)
	if not on then return nil end
	return Vector2.new(sp.X, sp.Y)
end

local function canSee(from, to, char)
	local params = RaycastParams.new()
	params.FilterType = EXCLUDE
	params.IgnoreWater = true
	local ignore = {}
	if LP.Character then table.insert(ignore, LP.Character) end
	if char then table.insert(ignore, char) end
	params.FilterDescendantsInstances = ignore
	return workspace:Raycast(from, to - from, params) == nil
end

local CORNERS = {
	Vector3.new(-0.5, -0.5, -0.5), Vector3.new(0.5, -0.5, -0.5),
	Vector3.new(-0.5, 0.5, -0.5),  Vector3.new(0.5, 0.5, -0.5),
	Vector3.new(-0.5, -0.5, 0.5),  Vector3.new(0.5, -0.5, 0.5),
	Vector3.new(-0.5, 0.5, 0.5),   Vector3.new(0.5, 0.5, 0.5),
}

-- Bounding box asli model, diproyeksikan ke layar.
local function boxOf(char)
	local ok, cf, size = pcall(function() return char:GetBoundingBox() end)
	if not ok or not cf or not size then return nil end

	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	local hit = false

	for _, c in ipairs(CORNERS) do
		local world = cf * Vector3.new(size.X * c.X, size.Y * c.Y, size.Z * c.Z)
		local sp, on = CAM:WorldToViewportPoint(world)
		if on then
			hit = true
			if sp.X < minX then minX = sp.X end
			if sp.X > maxX then maxX = sp.X end
			if sp.Y < minY then minY = sp.Y end
			if sp.Y > maxY then maxY = sp.Y end
		end
	end

	if not hit then return nil end
	if maxX - minX < 1 or maxY - minY < 1 then return nil end
	return minX, minY, maxX, maxY
end

--=============================================================
--  ESP
--=============================================================
local ESP = {
	enabled = false,
	box = true, skel = false, name = false, health = false,
	tracer = false, chams = true, team = true, maxDist = 2800,
}

local cache = {}

local JOINTS = {
	{ "head", "torso" },
	{ "torso", "luarm" }, { "torso", "ruarm" },
	{ "torso", "luleg" }, { "torso", "ruleg" },
	{ "luarm", "llarm" }, { "ruarm", "rlarm" },
	{ "luleg", "llleg" }, { "ruleg", "rlleg" },
}

local NAMES = {
	head  = { "Head" },
	torso = { "UpperTorso", "Torso" },
	luarm = { "LeftUpperArm", "Left Arm" },
	ruarm = { "RightUpperArm", "Right Arm" },
	llarm = { "LeftLowerArm", "Left Arm" },
	rlarm = { "RightLowerArm", "Right Arm" },
	luleg = { "LeftUpperLeg", "Left Leg" },
	ruleg = { "RightUpperLeg", "Right Leg" },
	llleg = { "LeftLowerLeg", "Left Leg" },
	rlleg = { "RightLowerLeg", "Right Leg" },
}

local function findPart(char, key)
	for _, n in ipairs(NAMES[key]) do
		local p = char:FindFirstChild(n, true)
		if p and p:IsA("BasePart") then return p end
	end
end

local function makeDraw()
	local d = {}
	d.box    = dnew("Square", { Thickness = 1, Filled = false, Color = ACCENT })
	d.hpBg   = dnew("Square", { Filled = true, Color = Color3.fromRGB(20, 20, 20) })
	d.hpFill = dnew("Square", { Filled = true, Color = Color3.fromRGB(60, 230, 120) })
	d.tracer = dnew("Line", { Thickness = 1, Color = ACCENT, Transparency = 0.55 })
	d.label  = dnew("Text", { Center = true, Outline = true, Size = 13, Color = Color3.new(1, 1, 1) })
	d.lines  = {}
	for i = 1, #JOINTS do
		d.lines[i] = dnew("Line", { Thickness = 1, Color = ACCENT })
	end
	return d
end

local function hideDraw(d)
	d.box.Visible = false
	d.hpBg.Visible = false
	d.hpFill.Visible = false
	d.tracer.Visible = false
	d.label.Visible = false
	for _, l in ipairs(d.lines) do l.Visible = false end
end

local function removeDraw(d)
	d.box:Remove(); d.hpBg:Remove(); d.hpFill:Remove(); d.tracer:Remove(); d.label:Remove()
	for _, l in ipairs(d.lines) do l:Remove() end
end

local function setHighlight(char, on)
	local h = char:FindFirstChild("RR_HL")
	if on then
		if not h then
			h = new("Highlight", { Name = "RR_HL" })
			h.Adornee = char
			h.Parent = char
		end
		pcall(function()
			h.FillColor = ACCENT
			h.FillTransparency = 0.72
			h.OutlineColor = Color3.new(1, 1, 1)
			h.OutlineTransparency = 0.35
			h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			h.Adornee = char
		end)
	elseif h then
		h:Destroy()
	end
end

local function clearHighlight(char)
	if char and char:FindFirstChild("RR_HL") then setHighlight(char, false) end
end

local function updateOne(plr, d)
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")

	if not char or not hum or not hrp or hum.Health <= 0 or not passTeam(plr, ESP.team) then
		hideDraw(d)
		clearHighlight(char)
		return
	end

	local dist = (hrp.Position - CAM.CFrame.Position).Magnitude
	if dist > ESP.maxDist then
		hideDraw(d)
		clearHighlight(char)
		return
	end

	if ESP.chams then setHighlight(char, true) else clearHighlight(char) end

	local x1, y1, x2, y2 = boxOf(char)
	if not x1 then hideDraw(d); return end

	local padPx = math.clamp((y2 - y1) * 0.06, 1, 6)
	x1, y1 = x1 - padPx, y1 - padPx
	x2, y2 = x2 + padPx, y2 + padPx

	local w, h = x2 - x1, y2 - y1
	local cx = x1 + w / 2

	d.box.Visible = ESP.box
	d.box.Position = Vector2.new(x1, y1)
	d.box.Size = Vector2.new(w, h)

	if ESP.health then
		local frac = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
		d.hpBg.Visible = true
		d.hpBg.Position = Vector2.new(x1 - 5, y1)
		d.hpBg.Size = Vector2.new(3, h)
		d.hpFill.Visible = true
		d.hpFill.Position = Vector2.new(x1 - 5, y1 + h * (1 - frac))
		d.hpFill.Size = Vector2.new(3, math.max(h * frac, 1))
	else
		d.hpBg.Visible = false
		d.hpFill.Visible = false
	end

	if ESP.tracer then
		local vp = CAM.ViewportSize
		d.tracer.Visible = true
		d.tracer.From = Vector2.new(vp.X / 2, vp.Y)
		d.tracer.To = Vector2.new(cx, y1)
	else
		d.tracer.Visible = false
	end

	if ESP.name then
		d.label.Visible = true
		d.label.Text = string.format("%s [%dm]", plr.Name, math.floor(dist))
		d.label.Position = Vector2.new(cx, y1 - 16)
	else
		d.label.Visible = false
	end

	for i, pair in ipairs(JOINTS) do
		local line = d.lines[i]
		if ESP.skel then
			local a = findPart(char, pair[1])
			local b = findPart(char, pair[2])
			if a and b then
				local pa, oa = CAM:WorldToViewportPoint(a.Position)
				local pb, ob = CAM:WorldToViewportPoint(b.Position)
				line.Visible = oa and ob
				line.From = Vector2.new(pa.X, pa.Y)
				line.To = Vector2.new(pb.X, pb.Y)
			else
				line.Visible = false
			end
		else
			line.Visible = false
		end
	end
end

local function setESP(on)
	ESP.enabled = on
	if not on then
		for _, d in pairs(cache) do hideDraw(d) end
		for _, plr in ipairs(Players:GetPlayers()) do clearHighlight(plr.Character) end
	end
end

conn(Players.PlayerRemoving:Connect(function(plr)
	local d = cache[plr]
	if d then removeDraw(d); cache[plr] = nil end
end))

--=============================================================
--  FOV RING (segmen garis, Circle Delta nggak nurut Radius)
--=============================================================
local RING_SEGS = 44
local ringLines = {}
if hasDrawing then
	for i = 1, RING_SEGS do
		ringLines[i] = dnew("Line", { Thickness = 1, Color = ACCENT, Transparency = 0.8, Visible = false })
	end
end

local function drawRing(center, radius, visible)
	for i = 1, RING_SEGS do
		local l = ringLines[i]
		if not l then break end
		if visible then
			local a1 = (i - 1) / RING_SEGS * math.pi * 2
			local a2 = i / RING_SEGS * math.pi * 2
			l.From = Vector2.new(center.X + math.cos(a1) * radius, center.Y + math.sin(a1) * radius)
			l.To = Vector2.new(center.X + math.cos(a2) * radius, center.Y + math.sin(a2) * radius)
			l.Visible = true
		else
			l.Visible = false
		end
	end
end

--=============================================================
--  AIMBOT / SILENT  (FOV & aim dikunci di tengah layar)
--=============================================================
local AIM = {
	enabled = false,
	silent = false,
	fov = 140,
	smooth = 6,
	maxDist = 1200,
	wallCheck = false,
	teamCheck = true,
	ring = true,
	moveCursor = not IS_MOBILE,
	key = Enum.KeyCode.E,
	toggleMode = false,
}

local aimHeld, aimLatched = false, false
local silentTargetPos = nil
local sticky = nil

local function centerPoint()
	local vp = CAM.ViewportSize
	return Vector2.new(vp.X / 2, vp.Y / 2)
end

local silentHookInstalled = false
local function installSilentHook()
	if silentHookInstalled then return true end
	if type(hookmetamethod) ~= "function" or type(getnamecallmethod) ~= "function" then
		return false
	end
	local ok, old = pcall(hookmetamethod, game, "__namecall", function(self, ...)
		if silentTargetPos then
			local method = getnamecallmethod()
			if method == "ScreenPointToRay" or method == "ViewportPointToRay" then
				local isCam = false
				pcall(function() isCam = (self == CAM) or self:IsA("Camera") end)
				if isCam then
					local origin = CAM.CFrame.Position
					local dir = silentTargetPos - origin
					if dir.Magnitude > 0.05 then
						local okRay, ray = pcall(Ray.new, origin, dir.Unit * 5000)
						if okRay then return ray end
					end
				end
			end
		end
		return old(self, ...)
	end)
	if ok then silentHookInstalled = true end
	return ok
end

local function targetOf(plr, origin, center)
	local char = plr.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not hum or not hrp or hum.Health <= 0 then return nil end

	local head = char:FindFirstChild("Head")
	local pos = head and head.Position or (hrp.Position + Vector3.new(0, 1.5, 0))
	if (pos - origin).Magnitude > AIM.maxDist then return nil end

	local sp = screenOf(pos)
	if not sp then return nil end

	local score = (sp - center).Magnitude
	if score > AIM.fov then return nil end
	if AIM.wallCheck and not canSee(origin, pos, char) then return nil end

	return { plr = plr, char = char, pos = pos, score = score }
end

local function getBestTarget(center)
	local origin = CAM.CFrame.Position

	-- pertahankan target lama kalau masih valid, biar nggak kedip-kedip
	if sticky then
		local keep = targetOf(sticky, origin, center)
		if keep then return keep end
		sticky = nil
	end

	local best = nil
	for _, plr in ipairs(Players:GetPlayers()) do
		if passTeam(plr, AIM.teamCheck) then
			local t = targetOf(plr, origin, center)
			if t and (not best or t.score < best.score) then best = t end
		end
	end

	if best then sticky = best.plr end
	return best
end

local function applyAim(pos)
	local goal = CFrame.lookAt(CAM.CFrame.Position, pos)
	if AIM.smooth <= 1 then
		CAM.CFrame = goal
	else
		CAM.CFrame = CAM.CFrame:Lerp(goal, math.clamp(1 / AIM.smooth, 0.05, 1))
	end
end

--=============================================================
--  LOOP
--=============================================================
local espAcc = 0

RunService:BindToRenderStep("RR_Loop", Enum.RenderPriority.Camera.Value + 1, function(dt)
	local center = centerPoint()

	local active = AIM.enabled and (aimHeld or aimLatched)
	local target = active and getBestTarget(center) or nil
	if not active then sticky = nil end

	silentTargetPos = (target and AIM.silent) and target.pos or nil

	if target then
		if AIM.silent and not IS_MOBILE then
			if AIM.moveCursor and type(mousemoveabs) == "function" then
				local sp = screenOf(target.pos)
				if sp then pcall(mousemoveabs, sp.X + guiInset.X, sp.Y + guiInset.Y) end
			end
		else
			applyAim(target.pos)
		end
	end

	drawRing(center, AIM.fov, AIM.enabled and AIM.ring and hasDrawing)

	if not ESP.enabled or not hasDrawing then return end
	espAcc = espAcc + dt
	if espAcc < 1 / 30 then return end
	espAcc = 0
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			local d = cache[plr]
			if not d then d = makeDraw(); cache[plr] = d end
			pcall(updateOne, plr, d)
		end
	end
end)

--=============================================================
--  INPUT
--=============================================================
conn(UIS.InputBegan:Connect(function(i, gp)
	if gp then return end
	if i.KeyCode == AIM.key then
		if AIM.toggleMode then aimLatched = not aimLatched else aimHeld = true end
	end
	if i.KeyCode == Enum.KeyCode.RightControl or i.KeyCode == Enum.KeyCode.RightShift then
		setOpen(not isOpen)
	end
end))

conn(UIS.InputEnded:Connect(function(i)
	if i.KeyCode == AIM.key then aimHeld = false end
end))

aimBtn.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		aimHeld = true
	end
end)
aimBtn.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		aimHeld = false
	end
end)

--=============================================================
--  SECTIONS
--=============================================================
section("ESP")
toggleRow("Player ESP", false, setESP)
toggleRow("Boxes", true, function(v) ESP.box = v end)
toggleRow("Tracers", false, function(v) ESP.tracer = v end)
toggleRow("Skeleton", false, function(v) ESP.skel = v end)
toggleRow("Names / Distance", false, function(v) ESP.name = v end)
toggleRow("Health", false, function(v) ESP.health = v end)
toggleRow("Chams", true, function(v) ESP.chams = v end)
toggleRow("Team check", true, function(v) ESP.team = v end)
sliderRow("ESP distance", 200, 5000, 2800, " st", function(v) ESP.maxDist = v end)

section("Aimbot")
toggleRow("Aimbot", false, function(v)
	AIM.enabled = v
	sticky = nil
	if not v then aimHeld, aimLatched = false, false end
end)
keybindRow("Aim key", Enum.KeyCode.E, function(k) AIM.key = k end)
toggleRow("Toggle mode", false, function(v) AIM.toggleMode = v; aimLatched = false end)
toggleRow("Silent aim", false, function(v)
	AIM.silent = v
	if v then
		if not installSilentHook() then
			print("[Rob Rush] silent aim tidak didukung executor ini, pakai aim kamera")
		end
	else
		silentTargetPos = nil
	end
end)
toggleRow("Silent: move cursor", not IS_MOBILE, function(v) AIM.moveCursor = v end)
toggleRow("FOV ring", true, function(v) AIM.ring = v end)
toggleRow("Wall check", false, function(v) AIM.wallCheck = v end)
toggleRow("Aim team check", true, function(v) AIM.teamCheck = v end)
sliderRow("FOV", 20, 500, 140, " px", function(v) AIM.fov = v end)
sliderRow("Smoothness", 1, 20, 6, "", function(v) AIM.smooth = v end)
sliderRow("Aim distance", 100, 3000, 1200, " st", function(v) AIM.maxDist = v end)

section("Player")
sliderRow("WalkSpeed", 16, 200, 16, "", function(v)
	local c = LP.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if h then h.WalkSpeed = v end
end)
sliderRow("JumpPower", 50, 300, 50, "", function(v)
	local c = LP.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	if h then h.JumpPower = v; h.UseJumpPower = true end
end)

local infJump = false
toggleRow("Infinite jump", false, function(v) infJump = v end)
conn(UIS.JumpRequest:Connect(function()
	if infJump and LP.Character then
		local h = LP.Character:FindFirstChildOfClass("Humanoid")
		if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end))

local antiAfk = false
toggleRow("Anti-AFK", false, function(v)
	antiAfk = v
	if v then
		task.spawn(function()
			local vu = game:GetService("VirtualUser")
			while antiAfk do
				vu:CaptureController()
				vu:ClickButton2(Vector2.new())
				task.wait(55)
			end
		end)
	end
end)

local fbState = nil
toggleRow("Fullbright", false, function(v)
	if v then
		fbState = {
			Brightness = Lighting.Brightness,
			Ambient = Lighting.Ambient,
			OutdoorAmbient = Lighting.OutdoorAmbient,
			ClockTime = Lighting.ClockTime,
			FogEnd = Lighting.FogEnd,
		}
		Lighting.Brightness = 3
		Lighting.Ambient = Color3.fromRGB(160, 160, 160)
		Lighting.OutdoorAmbient = Color3.fromRGB(160, 160, 160)
		Lighting.ClockTime = 14
		Lighting.FogEnd = 100000
	elseif fbState then
		for k, val in pairs(fbState) do Lighting[k] = val end
		fbState = nil
	end
end)