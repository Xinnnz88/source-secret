-- ============================================================
--  Xinnz Hub  |  WindUI Editional
-- ============================================================
local WindUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"
))()

-- ══════════════════════════════════════════════════════════════════
--  USER LIMIT SYSTEM — Max 50 concurrent users (auto-tracked)
-- ══════════════════════════════════════════════════════════════════

local _BIN_ID    = "69f68c15856a6821899c92e7"   -- your Bin ID
local _API_KEY   = "$2a$10$0rMTdDqOf23MFn4X5xiEguVod8ya.yzU74PWHlN0F.EsiFh7ThyHu"   -- your Master Key here
local _MAX_USERS = 50

local _HS      = game:GetService("HttpService")
local _Players = game:GetService("Players")
local _LP      = _Players.LocalPlayer
local _lpName  = _LP and _LP.Name or ""
local _lpId    = _LP and tostring(_LP.UserId) or "0"
local _BASE    = "https://api.jsonbin.io/v3/b/" .. _BIN_ID

-- ── HTTP helper — uses executor built-in request() ────────────────
local function _http(method, url, headers, body)
    -- Cover all known executor HTTP function names (PC + mobile)
    local fn = request
        or http_request
        or (syn and syn.request)
        or (fluxus and fluxus.request)
        or (comet and comet.request)
    if not fn then return nil end
    local ok, res = pcall(fn, {
        Url     = url,
        Method  = method,
        Headers = headers,
        Body    = body,
    })
    return ok and res or nil
end

-- ── Block screen ─────────────────────────────────────────────────
local function _blockScreen(msg)
    pcall(function()
        local sg  = Instance.new("ScreenGui")
        sg.Name = "XinnzBlock" sg.ResetOnSpawn = false sg.DisplayOrder = 99999
        sg.Parent = _LP:WaitForChild("PlayerGui")
        local bg  = Instance.new("Frame", sg)
        bg.Size = UDim2.fromScale(1,1) bg.BackgroundColor3 = Color3.new(0,0,0) bg.BorderSizePixel = 0
        local lbl = Instance.new("TextLabel", bg)
        lbl.Size = UDim2.fromScale(1,1) lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold lbl.TextSize = 20
        lbl.TextColor3 = Color3.fromRGB(255,60,60) lbl.TextWrapped = true
        lbl.Text = msg
    end)
    error("⛔ [Xinnz Hub] " .. msg, 0)
end

-- ── GET bin ──────────────────────────────────────────────────────
local function _GET()
    local res = _http("GET", _BASE .. "/latest", {
        ["X-Master-Key"] = _API_KEY,
        ["X-Bin-Meta"]   = "false",
    })
    if not res or res.StatusCode ~= 200 then return nil, res and res.StatusCode or 0 end
    local ok, data = pcall(_HS.JSONDecode, _HS, res.Body)
    return ok and data or nil, res.StatusCode
end

-- ── PUT bin ──────────────────────────────────────────────────────
local function _PUT(data)
    _http("PUT", _BASE, {
        ["Content-Type"] = "application/json",
        ["X-Master-Key"] = _API_KEY,
    }, _HS:JSONEncode(data))
end

-- ── Main check ───────────────────────────────────────────────────
do
    local now = os.time()

    local binData, statusCode = _GET()

    if not binData then
        if statusCode == 401 then
            _blockScreen("⛔ XINNZ HUB - INVALID API KEY\n\nCheck _API_KEY in the script.\nStatus: 401 Unauthorized")
        elseif statusCode == 404 then
            _blockScreen("⛔ XINNZ HUB - INVALID BIN ID\n\nCheck _BIN_ID in the script.\nStatus: 404 Not Found")
        else
            _blockScreen("⛔ XINNZ HUB - Failed to connect to server.\n\nStatus: " .. tostring(statusCode) .. "\nMake sure your executor supports HTTP Request.")
        end
    end

    local users = binData.users or {}

    -- Clean up expired sessions (>2 hours without ping)
    local active = {}
    for _, u in ipairs(users) do
        if type(u) == "table" and u.userId and u.last_seen then
            if (now - u.last_seen) < 7200 then
                table.insert(active, u)
            end
        end
    end

    -- Find existing session for this user (reconnect)
    local myEntry = nil
    local others  = {}
    for _, u in ipairs(active) do
        if u.userId == _lpId then
            myEntry = u
        else
            table.insert(others, u)
        end
    end

    -- Check available slots
    if not myEntry and #others >= _MAX_USERS then
        _blockScreen("⛔ XINNZ HUB - SLOTS FULL\n\nMax " .. _MAX_USERS .. " active users.\nAll slots taken (" .. #others .. "/" .. _MAX_USERS .. ").\nTry again later.")
    end

    -- Register / update session
    if not myEntry then
        myEntry = { username = _lpName, userId = _lpId, joined_at = now }
    end
    myEntry.last_seen = now
    table.insert(others, myEntry)
    _PUT({ users = others })

    -- Ping every 5 minutes
    task.spawn(function()
        while task.wait(300) do
            local fresh = _GET()
            if not fresh then continue end
            local fu = fresh.users or {}
            for _, u in ipairs(fu) do
                if u.userId == _lpId then u.last_seen = os.time() break end
            end
            _PUT({ users = fu })
        end
    end)

    -- Remove session on leave
    _LP.AncestryChanged:Connect(function()
        local fresh = _GET()
        if not fresh then return end
        local cleaned = {}
        for _, u in ipairs(fresh.users or {}) do
            if u.userId ~= _lpId then table.insert(cleaned, u) end
        end
        _PUT({ users = cleaned })
    end)

    print(string.format("◆ [Xinnz Hub] '%s' joined. Active: %d/%d", _lpName, #others, _MAX_USERS))
end
-- ══════════════════════════════════════════════════════════════════

-- ── Custom Themes ─────────────────────────────────────────────────────────
WindUI:AddTheme({
    Name        = "Midnight Moon",
    Accent      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#000000"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#06018f"), Transparency = 0 },
    }, { Rotation = 45 }),
    Outline     = Color3.fromHex("#FFFFFF"),
    Text        = Color3.fromHex("#FFFFFF"),
    Placeholder = Color3.fromHex("#7a7a7a"),
    Button      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#304bb8"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#4166fa"), Transparency = 0 },
    }, { Rotation = 45 }),
    Icon        = Color3.fromHex("#4166fa"),
})

WindUI:AddTheme({
    Name        = "Blood Red",
    Accent      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#1a0000"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#8b0000"), Transparency = 0 },
    }, { Rotation = 45 }),
    Outline     = Color3.fromHex("#ff4444"),
    Text        = Color3.fromHex("#FFFFFF"),
    Placeholder = Color3.fromHex("#884444"),
    Button      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#7a0000"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#cc0000"), Transparency = 0 },
    }, { Rotation = 45 }),
    Icon        = Color3.fromHex("#ff3333"),
})

WindUI:AddTheme({
    Name        = "Emerald",
    Accent      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#001a0a"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#00512b"), Transparency = 0 },
    }, { Rotation = 45 }),
    Outline     = Color3.fromHex("#00ff88"),
    Text        = Color3.fromHex("#FFFFFF"),
    Placeholder = Color3.fromHex("#447a5a"),
    Button      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#006633"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#00cc66"), Transparency = 0 },
    }, { Rotation = 45 }),
    Icon        = Color3.fromHex("#00ff88"),
})

WindUI:AddTheme({
    Name        = "Sunset Gold",
    Accent      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#1a0e00"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#8b5e00"), Transparency = 0 },
    }, { Rotation = 45 }),
    Outline     = Color3.fromHex("#ffcc00"),
    Text        = Color3.fromHex("#FFFFFF"),
    Placeholder = Color3.fromHex("#887744"),
    Button      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#cc7700"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#ffaa00"), Transparency = 0 },
    }, { Rotation = 45 }),
    Icon        = Color3.fromHex("#ffcc00"),
})

WindUI:AddTheme({
    Name        = "Cyber Pink",
    Accent      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#1a001a"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#8b0057"), Transparency = 0 },
    }, { Rotation = 45 }),
    Outline     = Color3.fromHex("#ff00aa"),
    Text        = Color3.fromHex("#FFFFFF"),
    Placeholder = Color3.fromHex("#884466"),
    Button      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#990066"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#ff0099"), Transparency = 0 },
    }, { Rotation = 45 }),
    Icon        = Color3.fromHex("#ff00cc"),
})

WindUI:AddTheme({
    Name        = "Arctic Ice",
    Accent      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#001020"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#004080"), Transparency = 0 },
    }, { Rotation = 45 }),
    Outline     = Color3.fromHex("#00ccff"),
    Text        = Color3.fromHex("#e0f4ff"),
    Placeholder = Color3.fromHex("#557799"),
    Button      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#005599"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#0099cc"), Transparency = 0 },
    }, { Rotation = 45 }),
    Icon        = Color3.fromHex("#00ccff"),
})

WindUI:AddTheme({
    Name        = "Toxic Green",
    Accent      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#001400"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#1a5200"), Transparency = 0 },
    }, { Rotation = 45 }),
    Outline     = Color3.fromHex("#aaff00"),
    Text        = Color3.fromHex("#ddffcc"),
    Placeholder = Color3.fromHex("#557744"),
    Button      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#336600"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#88cc00"), Transparency = 0 },
    }, { Rotation = 45 }),
    Icon        = Color3.fromHex("#aaff00"),
})

WindUI:AddTheme({
    Name        = "Royal Purple",
    Accent      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#0d001a"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#4b0082"), Transparency = 0 },
    }, { Rotation = 45 }),
    Outline     = Color3.fromHex("#cc66ff"),
    Text        = Color3.fromHex("#f0e0ff"),
    Placeholder = Color3.fromHex("#775588"),
    Button      = WindUI:Gradient({
        ["0"]   = { Color = Color3.fromHex("#660099"), Transparency = 0 },
        ["100"] = { Color = Color3.fromHex("#aa33ff"), Transparency = 0 },
    }, { Rotation = 45 }),
    Icon        = Color3.fromHex("#cc66ff"),
})

-- ── Services ────────────────────────────────────────────────────────────────
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local Players          = game:GetService("Players")
local HttpService      = game:GetService("HttpService")
local LocalPlayer      = Players.LocalPlayer
local PlayerGui        = LocalPlayer:WaitForChild("PlayerGui")

-- ── Gameplay Paused Suppressor ───────────────────────────────────────────────
-- Roblox shows "Gameplay Paused" when StreamingEnabled loads content.
-- Heavy scans (GetDescendants, clone loops) can trigger this unnecessarily.
-- We watch for it and hide the overlay immediately when it appears.
task.spawn(function()
    -- Watch GameplayPaused property on LocalPlayer
    pcall(function()
        LocalPlayer:GetPropertyChangedSignal("GameplayPaused"):Connect(function()
            if not LocalPlayer.GameplayPaused then return end
            task.defer(function()
                -- Hide any pause overlay in PlayerGui
                pcall(function()
                    for _, gui in ipairs(PlayerGui:GetChildren()) do
                        if gui.Name:lower():find("pause") or gui.Name:lower():find("paused") then
                            gui.Enabled = false
                        end
                    end
                end)
                -- Hide in CoreGui (where Roblox usually puts it)
                pcall(function()
                    local coreGui = game:GetService("CoreGui")
                    for _, obj in ipairs(coreGui:GetDescendants()) do
                        if obj.Name:lower():find("pause") and
                           (obj:IsA("ScreenGui") or obj:IsA("Frame") or obj:IsA("TextLabel")) then
                            obj.Enabled  = false
                            obj.Visible  = false
                        end
                    end
                end)
            end)
        end)
    end)

    -- Fallback: scan every 0.5s and hide any pause overlay that slipped through
    while true do
        task.wait(0.5)
        pcall(function()
            if not LocalPlayer.GameplayPaused then return end
            for _, gui in ipairs(PlayerGui:GetChildren()) do
                if gui.Name:lower():find("pause") or gui.Name:lower():find("paused") then
                    gui.Enabled = false
                end
            end
        end)
    end
end)

-- ── Notify wrapper ──────────────────────────────────────────────────────────
local function XNotify(cfg)
    WindUI:Notify({
        Title    = cfg.Title   or "",
        Content  = cfg.Content or "",
        Duration = cfg.Duration or 4,
        Icon     = cfg.Icon,
    })
end

-- ── Minimal tween helper (used by modal) ───────────────────────────────────
local function tween(inst, props, t, style, dir)
    local ti = TweenInfo.new(t or 0.3,
        style or Enum.EasingStyle.Quart,
        dir   or Enum.EasingDirection.Out)
    TweenService:Create(inst, ti, props):Play()
end

-- ── Standalone Modal system ─────────────────────────────────────────────────
local _modalGui, _modalFrame, _modalTitle, _modalContent
local _modalBar, _modalBarFill, _modalCancelCb
local _modalToken = 0

local function _newF(par, col, trans, size)
    local f = Instance.new("Frame", par)
    f.BackgroundColor3    = col or Color3.new(0.12,0.09,0.22)
    f.BackgroundTransparency = trans or 0
    f.Size = size or UDim2.fromScale(1,1)
    f.BorderSizePixel = 0
    return f
end
local function _corner(p,r) local c=Instance.new("UICorner",p) c.CornerRadius=UDim.new(0,r or 8) return c end
local function _stroke(p,col,th) local s=Instance.new("UIStroke",p) s.Color=col or Color3.new(1,1,1) s.Thickness=th or 1 return s end
local function _pad(p,a) local u=Instance.new("UIPadding",p) local v=UDim.new(0,a or 0) u.PaddingTop=v u.PaddingBottom=v u.PaddingLeft=v u.PaddingRight=v end
local function _list(p,sp) local l=Instance.new("UIListLayout",p) l.Padding=UDim.new(0,sp or 6) l.FillDirection=Enum.FillDirection.Vertical l.SortOrder=Enum.SortOrder.LayoutOrder l.HorizontalAlignment=Enum.HorizontalAlignment.Left return l end
local function _lbl(p,txt,sz,col,bold,wrap)
    local l=Instance.new("TextLabel",p)
    l.BackgroundTransparency=1 l.Text=txt or ""
    l.TextSize=sz or 13 l.TextColor3=col or Color3.new(1,1,1)
    l.Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham
    l.TextWrapped=wrap or false l.Size=UDim2.fromScale(1,0)
    l.AutomaticSize=Enum.AutomaticSize.Y l.TextXAlignment=Enum.TextXAlignment.Left
    l.TextStrokeTransparency=1
    return l
end

local _savedWindOrders = {}
local function XShowModal(cfg)
    _modalToken = _modalToken + 1
    if _modalGui and _modalGui.Parent then pcall(function() _modalGui:Destroy() end) end
    _modalGui = Instance.new("ScreenGui")
    _modalGui.Name="ActualModal" _modalGui.ResetOnSpawn=false
    _modalGui.DisplayOrder=999999 _modalGui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    _modalGui.Parent=PlayerGui
    -- Force all other ScreenGuis below the modal
    _savedWindOrders = {}
    pcall(function()
        for _, gui in ipairs(PlayerGui:GetChildren()) do
            if gui:IsA("ScreenGui") and gui ~= _modalGui then
                _savedWindOrders[gui] = gui.DisplayOrder
                if gui.DisplayOrder > 1000 then
                    gui.DisplayOrder = 999
                end
            end
        end
    end)
    local bd=_newF(_modalGui,Color3.new(0,0,0),1,UDim2.fromScale(1,1))
    tween(bd,{BackgroundTransparency=0.55},0.25)
    _modalFrame=_newF(_modalGui,Color3.fromRGB(18,14,36),1,UDim2.fromOffset(360,0))
    _modalFrame.AutomaticSize=Enum.AutomaticSize.Y
    _modalFrame.AnchorPoint=Vector2.new(0.5,0.5)
    _modalFrame.Position=UDim2.new(0.5,0,0.6,0)
    _corner(_modalFrame,14)
    local st=_stroke(_modalFrame,Color3.fromHex("#4166fa"),1.5)
    _pad(_modalFrame,20)
    _list(_modalFrame,10)
    -- title row
    local tr=_newF(_modalFrame,Color3.new(),1,UDim2.new(1,0,0,28))
    local ic=Instance.new("TextLabel",tr)
    ic.BackgroundTransparency=1 ic.Text=cfg.Icon or "⚙"
    ic.TextSize=18 ic.Size=UDim2.fromOffset(28,28)
    ic.TextColor3=Color3.new(1,1,1) ic.Font=Enum.Font.Gotham
    ic.TextXAlignment=Enum.TextXAlignment.Left
    _modalTitle=_lbl(tr,cfg.Title or "Running…",15,Color3.new(1,1,1),true)
    _modalTitle.Position=UDim2.fromOffset(32,0)
    _modalTitle.Size=UDim2.new(1,-32,1,0)
    -- content
    _modalContent=_lbl(_modalFrame,cfg.Content or "",12,Color3.fromRGB(190,185,215),false,true)
    -- progress bar
    _modalBar=_newF(_modalFrame,Color3.fromRGB(40,35,70),0,UDim2.new(1,0,0,8))
    _corner(_modalBar,4)
    _modalBarFill=_newF(_modalBar,Color3.fromHex("#4166fa"),0,UDim2.new(0,0,1,0))
    _corner(_modalBarFill,4)
    if cfg.Progress then
        _modalBarFill.Size=UDim2.new(math.clamp(cfg.Progress,0,1),0,1,0)
    end
    -- cancel button
    local cb=Instance.new("TextButton",_modalFrame)
    cb.Size=UDim2.new(1,0,0,34) cb.BackgroundColor3=Color3.fromRGB(35,30,60)
    cb.Text="  [X]  Cancel" cb.TextColor3=Color3.fromRGB(160,155,190)
    cb.Font=Enum.Font.GothamMedium cb.TextSize=13 cb.BorderSizePixel=0
    _corner(cb,8)
    cb.MouseButton1Click:Connect(function()
        if _modalCancelCb then pcall(_modalCancelCb) end
        local ok,XCloseModal2=pcall(function() return XCloseModal end)
        if ok and XCloseModal2 then XCloseModal2() end
    end)
    _modalCancelCb=cfg.OnCancel
    tween(_modalFrame,{BackgroundTransparency=0,Position=UDim2.fromScale(0.5,0.5)},0.35,Enum.EasingStyle.Back)
end

function XUpdateModal(cfg)
    pcall(function()
        if _modalTitle   and cfg.Title   then _modalTitle.Text   = cfg.Title   end
        if _modalContent and cfg.Content then _modalContent.Text = cfg.Content end
        if _modalBarFill and cfg.Progress then
            tween(_modalBarFill,{Size=UDim2.new(math.clamp(cfg.Progress,0,1),0,1,0)},0.3)
        end
    end)
end

function XCloseModal()
    pcall(function()
        local _myToken  = _modalToken      -- token when this modal was opened
        local _closingGui = _modalGui      -- reference to the modal being closed
        if _modalFrame then
            tween(_modalFrame,{BackgroundTransparency=1,Position=UDim2.new(0.5,0,0.4,0)},0.25)
        end
        task.delay(0.3,function()
            -- Only destroy if still the same modal (not replaced by a new one)
            if _modalToken == _myToken then
                pcall(function()
                    if _modalGui == _closingGui and _modalGui then _modalGui:Destroy() end
                    _modalGui=nil _modalFrame=nil _modalTitle=nil
                    _modalContent=nil _modalBar=nil _modalBarFill=nil
                end)
                -- Restore DisplayOrder of all GUIs
                pcall(function()
                    for gui, order in pairs(_savedWindOrders) do
                        if gui and gui.Parent then
                            gui.DisplayOrder = order
                        end
                    end
                    _savedWindOrders = {}
                end)
            end
        end)
    end)
end

local function showFeatureModal(title,icon,content,cancelCb)
    XShowModal({Title=title,Icon=icon,Content=content,Progress=0,OnCancel=cancelCb})
end
local function updateFeatureModal(content,progress)
    XUpdateModal({Content=content,Progress=progress})
end
local function closeFeatureModal()
    XCloseModal()
end

-- ── Key System Background Music ─────────────────────────────────────────────
local _keyMusic = Instance.new("Sound")
_keyMusic.Name      = "XinnzKeyMusic"
_keyMusic.SoundId   = "rbxassetid://90521568613709"  -- relaxing ambient lo-fi
_keyMusic.Volume    = 0.35
_keyMusic.Looped    = true
_keyMusic.RollOffMaxDistance = 1e9
_keyMusic.Parent    = game:GetService("SoundService")

-- Fade in music smoothly
task.spawn(function()
    _keyMusic:Play()
    for i = 1, 14 do
        _keyMusic.Volume = (i / 14) * 0.35
        task.wait(0.06)
    end
end)

-- ── WindUI Window ───────────────────────────────────────────────────────────
local Window = WindUI:CreateWindow({
    Title       = "Xinnz Hub",
    Author      = "by Xinnz",
    Icon        = "satellite",
    Folder      = "XinnzHub",
    Theme       = "Midnight Moon",

    Size        = UDim2.fromOffset(620, 420),
    MinSize     = Vector2.new(560, 350),
    MaxSize     = Vector2.new(860, 580),
    Resizable   = true,
    AutoScale   = true,

    Transparent = true,
    Acrylic     = true,
    NewElements = true,

    SideBarWidth     = 200,
    HideSearchBar    = false,
    ScrollBarEnabled = false,

    Topbar = {
        Height      = 48,
        ButtonsType = "Default",
    },

    ToggleKey = Enum.KeyCode.RightControl,

    OpenButton = {
        Title      = "Xinnz Hub",
        Enabled    = true,
        Draggable  = true,
        OnlyMobile = false,
        Scale      = 1.0,
    },

    User = { Enabled = false },

    KeySystem = {
        Key     = { "xinnzkey", "e" },
        Note    = "Enter your key to continue.",
        SaveKey = false,
    },
})

-- Toggle key handled by WindUI OpenButton (ToggleKey = RightControl in CreateWindow)
local _toggleKey = Enum.KeyCode.RightControl
local _keyNames  = {}
for _, kc in ipairs(Enum.KeyCode:GetEnumItems()) do
    _keyNames[kc.Name] = kc
end

-- Declare terrain UI refs here so UI assignment (line ~643) and terrain
-- functions (line ~2000+) share the SAME upvalue (not shadowed locals)

-- ── Tab compat wrapper ──────────────────────────────────────────────────────
-- Real WindUI API (from docs):
--   Tab:Section({Title})  Tab:Button({Title,Callback})  Tab:Toggle({Title,Value,Callback})
--   Tab:Slider({Title,Step,Value={Min,Max,Default},Callback})
--   Tab:Dropdown({Title,Values,Value,Callback})  Tab:Input({Title,Value,Callback})
--   Tab:Paragraph({Title,Desc})  -- update with :SetTitle() / :SetDesc()
--   Toggle:Set(bool)  (NOT :SetValue)
local function wrapTab(t)
    -- Section
    function t:AddSection(cfg)
        local name = type(cfg)=="string" and cfg or (cfg and cfg.Title or "")
        local icon = type(cfg)=="table"  and cfg.Icon or nil
        pcall(function() self:Section({ Title = name, Icon = icon }) end)
    end

    -- Paragraph → wraps WindUI Paragraph; :Set({Title=...,Content=...}) compat
    function t:AddParagraph(cfg)
        local pTitle   = cfg and cfg.Title   or ""
        local pContent = cfg and cfg.Content or ""
        local obj = nil
        pcall(function()
            obj = self:Paragraph({ Title = pTitle, Desc = pContent })
        end)
        local wrapped = { _title = pTitle, _desc = pContent }
        function wrapped:Set(c)
            pcall(function()
                if c.Title   then self._title = c.Title   obj:SetTitle(c.Title)   end
                if c.Content then self._desc  = c.Content obj:SetDesc(c.Content)  end
            end)
        end
        return wrapped
    end

    -- Button
    function t:AddButton(cfg)
        pcall(function()
            self:Button({
                Title    = cfg.Title    or "",
                Icon     = cfg.Icon     or nil,
                Callback = cfg.Callback,
            })
        end)
    end

    -- Toggle  (old code uses :SetValue(bool), WindUI uses :Set(bool))
    function t:AddToggle(_id, cfg)
        local obj = nil
        pcall(function()
            obj = self:Toggle({
                Title    = cfg.Title   or "",
                Value    = cfg.Default or false,
                Callback = cfg.Callback,
            })
        end)
        local wrapped = {}
        function wrapped:SetValue(v)
            pcall(function() if obj then obj:Set(v) end end)
        end
        return wrapped
    end

    -- Slider  (WindUI: Step + Value={Min,Max,Default})
    function t:AddSlider(_id, cfg)
        pcall(function()
            self:Slider({
                Title    = cfg.Title   or "",
                Step     = cfg.Rounding or 1,
                Value    = {
                    Min     = cfg.Min     or 0,
                    Max     = cfg.Max     or 100,
                    Default = cfg.Default or 0,
                },
                Callback = cfg.Callback,
            })
        end)
    end

    -- Dropdown  (WindUI: Values = list, Value = default)
    function t:AddDropdown(_id, cfg)
        pcall(function()
            self:Dropdown({
                Title    = cfg.Title    or "",
                Values   = cfg.Values   or {},
                Default  = cfg.Default,
                Callback = cfg.Callback,
            })
        end)
    end

    -- Input  (WindUI: Value = default)
    function t:AddInput(_id, cfg)
        pcall(function()
            self:Input({
                Title    = cfg.Title   or "",
                Value    = cfg.Default or "",
                Callback = cfg.Callback,
            })
        end)
    end

    -- ColorPicker
    function t:AddColorPicker(cfg)
        pcall(function()
            self:Colorpicker({
                Title    = cfg.Title   or "",
                Color    = cfg.Default or Color3.new(1,1,1),
                Callback = cfg.Callback,
            })
        end)
    end

    return t
end

-- ── Tabs  (WindUI: Window:Tab({Title="name", Icon="lucide-icon"})) ──────────
local Tabs = {
    Main     = wrapTab(Window:Tab({ Title = "Copy",     Icon = "copy"          })),
    LoadAll  = wrapTab(Window:Tab({ Title = "Load All", Icon = "layers"        })),
    Upload   = wrapTab(Window:Tab({ Title = "Upload",   Icon = "upload"        })),
    Info     = wrapTab(Window:Tab({ Title = "Info",     Icon = "info"          })),
    Player   = wrapTab(Window:Tab({ Title = "Player",   Icon = "user"          })),
    Settings = wrapTab(Window:Tab({ Title = "Settings", Icon = "settings"      })),
    Misc     = wrapTab(Window:Tab({ Title = "Misc",     Icon = "wrench"        })),
}

local statusParagraph     = Tabs.Main:AddParagraph({ Title = "STATUS",   Content = "[DONE] Ready — v1.5" })
local function setStatus(msg)
    pcall(function() statusParagraph:Set({ Content = tostring(msg) }) end)
end
local loadStatusParagraph = Tabs.LoadAll:AddParagraph({ Title = "[PKG] PARTS STATUS", Content = "[ ] Load All OFF" })
local function _setLoadStatus(title, content)
    pcall(function() loadStatusParagraph:Set({ Title = title, Content = content }) end)
end

local HttpService2=game:GetService("HttpService")
local DATA="XinnzData"
pcall(function() if not isfolder(DATA) then makefolder(DATA) end end)
pcall(function() if not isfolder(DATA.."/history") then makefolder(DATA.."/history") end end)
pcall(function() if not isfolder(DATA.."/errors") then makefolder(DATA.."/errors") end end)
pcall(function() if not isfolder(DATA.."/saves") then makefolder(DATA.."/saves") end end)
local UPLOAD_SERVICES={"catbox.moe","litterbox","filebin"}
local CFG={
    SaveFolder=DATA.."/saves",RetryAttempts=3,OutputFormat="RBXLX",
    AutoOrganize=true,DupCheck=true,ExcludeList={},
    BackupEnabled=false,BackupInterval=10,FilenameTemplate="{gameName}_{date}_{time}",
    ChatCommandEnabled=true,PlayerTrigger=false,PlayerTriggerCount=3,PlayerTriggerMode="noscript",
    AutoUpload=false,UploadService="catbox.moe",IgnorePlayers=false,
    WebhookEnabled=false,
    PreciseCollision=true,
    CollisionFidelityMode="PreciseConvexDecomposition",
    ShinyURL="http://10.0.2.2:3000",  -- Shiny decompiler server URL (Android: 10.0.2.2, Windows: localhost)
}
local WEBHOOK_URL = "https://discord.com/api/webhooks/1500451430450987018/uQK2aRK4paFOlPd7OX3jyzXOzhHF-vqwtd84cG2_bzEIU13ucngA_Ge4LqCt0RP0Nl8C"
local function loadCFG() pcall(function() local f=DATA.."/settings.json" if isfile(f) then local d=HttpService2:JSONDecode(readfile(f)) for k,v in pairs(d) do if CFG[k]~=nil then CFG[k]=v end end end end) end
local function saveCFG() pcall(function() writefile(DATA.."/settings.json",HttpService2:JSONEncode(CFG)) end) end
loadCFG()
local _realGameName = nil
local _BAD_NAMES = { Game=true, Baseplate=true, UGC=true, Place=true, [""]= true }

local function getRealGameName()
    if _realGameName then return _realGameName end

    -- Method 1: MarketplaceService:GetProductInfo
    pcall(function()
        local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId, Enum.InfoType.Asset)
        if info and info.Name and not _BAD_NAMES[info.Name] then
            _realGameName = info.Name
        end
    end)
    if _realGameName then return _realGameName end

    -- Method 2: Roblox API — get universeId first, then game name
    pcall(function()
        local resp1 = game:HttpGet(
            "https://apis.roblox.com/universes/v1/places/" .. game.PlaceId .. "/universe", true)
        local universeId = resp1:match('"universeId"%s*:%s*(%d+)')
        if not universeId then return end

        local resp2 = game:HttpGet(
            "https://games.roblox.com/v1/games?universeIds=" .. universeId, true)
        -- Parse "name" field inside "data":[{...}] array
        -- Use more specific pattern to avoid matching other name fields
        local dataSection = resp2:match('"data"%s*:%s*%[%s*(%b{})') or ""
        local name = dataSection:match('"name"%s*:%s*"([^"]+)"')
        if name and not _BAD_NAMES[name] then
            _realGameName = name
        end
    end)
    if _realGameName then return _realGameName end

    -- Method 3: executor http_request
    pcall(function()
        local httpFunc = http_request or request or (syn and syn.request)
        if not httpFunc then return end
        local resp = httpFunc({
            Url    = "https://games.roblox.com/v1/games/multiget-place-details?placeIds=" .. game.PlaceId,
            Method = "GET",
        })
        if resp and resp.Body then
            local dataSection = resp.Body:match('"data"%s*:%s*%[%s*(%b{})') or resp.Body
            local name = dataSection:match('"name"%s*:%s*"([^"]+)"')
            if name and not _BAD_NAMES[name] then
                _realGameName = name
            end
        end
    end)
    if _realGameName then return _realGameName end

    -- Fallback
    _realGameName = "Place_" .. tostring(game.PlaceId)
    return _realGameName
end
-- Pre-fetch game name in background (after function is declared)
task.spawn(function() task.wait(2) getRealGameName() end)
local function cleanName() local n=getRealGameName():gsub("[^%w_%-]","_") return (n=="" and "Unknown") or n end
local function fmtBytes(b) b=b or 0 if b<1024 then return b.."B" elseif b<1048576 then return string.format("%.2fKB",b/1024) else return string.format("%.2fMB",b/1048576) end end
local _instCountCache = 0
local _instCountTick  = 0
local function countInst()
    local now = tick()
    if now - _instCountTick > 10 then
        pcall(function() _instCountCache = #game:GetDescendants() end)
        _instCountTick = now
    end
    return _instCountCache
end
local function safeDate() local ok,r=pcall(function() return os.date("%d/%m/%y %H:%M") end) return (ok and r) or tostring(os.time()) end
local function applyTemplate(tmpl)
    local ts=tostring(os.time())
    local dS,tS
    pcall(function() dS=os.date("%Y%m%d") end)
    pcall(function() tS=os.date("%H%M%S") end)
    dS=dS or ts tS=tS or ts
    local result=(tmpl or "{gameName}_{date}_{time}")
        :gsub("{gameName}",cleanName())
        :gsub("{placeId}",tostring(game.PlaceId))
        :gsub("{date}",dS)
        :gsub("{time}",tS)
    result = result:gsub("%.[a-zA-Z]+$","")
    return result
end
local function _getExt()
    return ({RBXL=".rbxl",RBXLX=".rbxlx",RBXM=".rbxm",RBXMX=".rbxmx"})[CFG.OutputFormat:upper()] or ".rbxlx"
end
local function httpReq(o) local fn=nil pcall(function() if syn and syn.request then fn=syn.request end end) pcall(function() if not fn and http_request then fn=http_request end end) pcall(function() if not fn and request then fn=request end end) if not fn then return false,"No HTTP" end return pcall(fn,o) end
local function _sendToUserWebhook(link, fname, fileSize, fileData)
    if not CFG.WebhookEnabled or WEBHOOK_URL == "" or WEBHOOK_URL == "PASTE_WEBHOOK_URL_HERE" then return end
    task.spawn(function()
        local HS = game:GetService("HttpService")
        local gameName = getRealGameName()
        local fn = nil
        pcall(function() if syn and syn.request then fn=syn.request end end)
        pcall(function() if not fn and http_request then fn=http_request end end)
        pcall(function() if not fn and request then fn=request end end)
        if not fn then
            XNotify({Title="[X] Webhook",Content="HTTP request not found!",Duration=4,Color=Color3.fromRGB(220,60,70)})
            return
        end

        local embedJson = HS:JSONEncode({
            username   = "Xinnz Hub",
            avatar_url = "https://i.pinimg.com/736x/be/3b/1e/be3b1e0db11cd0eaf765dae647d939fd.jpg",
            embeds = {{
                title       = "[DONE] Game Copied",
                description = string.format(
                    "**Game:** %s\n**File:** %s\n**Size:** %s\n**Link:** %s",
                    gameName, fname, fmtBytes(fileSize), link or "No link"),
                color = 3066993,
                footer = { text = "Xinnz Hub v1.5 • " .. safeDate() },
            }}
        })

        -- Try attach file directly to Discord (max ~8MB)
        local sent = false
        if fileData and #fileData > 0 and #fileData <= 8000000 then
            pcall(function()
                local CR   = "\r\n"
                local bd   = "XBound" .. tostring(os.time())
                local body = "--"..bd..CR
                    ..'Content-Disposition: form-data; name="payload_json"'..CR..CR
                    ..embedJson..CR
                    .."--"..bd..CR
                    ..'Content-Disposition: form-data; name="files[0]"; filename="'..fname..'"'..CR
                    .."Content-Type: application/octet-stream"..CR..CR
                    ..fileData..CR
                    .."--"..bd.."--"..CR
                local r = fn({
                    Url     = WEBHOOK_URL,
                    Method  = "POST",
                    Headers = {["Content-Type"] = "multipart/form-data; boundary="..bd},
                    Body    = body,
                })
                if r and (r.StatusCode == 200 or r.StatusCode == 204) then
                    sent = true
                end
            end)
        end

        -- Fallback: send embed only with catbox link
        if not sent then
            pcall(function()
                fn({
                    Url     = WEBHOOK_URL,
                    Method  = "POST",
                    Headers = {["Content-Type"] = "application/json"},
                    Body    = embedJson,
                })
                sent = true
            end)
        end

        if sent then
            XNotify({Title="[DONE] Webhook Sent",Content="File sent to Discord!",Duration=4,Color=Color3.fromRGB(40,200,100)})
        else
            XNotify({Title="[X] Webhook Failed",Content="Check webhook URL / HTTP.",Duration=4,Color=Color3.fromRGB(220,60,70)})
        end
    end)
end

local function getRespBody(r) local b="" pcall(function() b=type(r)=="table" and tostring(r.Body or r.body or "") or tostring(r or "") end) return b end
local function isHTMLResp(b) local l=b:lower():gsub("^%s+","") return l:match("^<!doctype")~=nil or l:match("^<html")~=nil or b:match("<title>")~=nil end
local function playSound(p) pcall(function() local s=Instance.new("Sound") s.SoundId="rbxassetid://9119713951" s.Volume=0.5 s.Pitch=p or 1 s.Parent=game:GetService("SoundService") s:Play() task.delay(2,function() pcall(function() s:Destroy() end) end) end) end
local function loadHistory() local ok,r=pcall(function() local f=DATA.."/history/index.json" if isfile(f) then return HttpService2:JSONDecode(readfile(f)) end return {} end) return (ok and r) or {} end
local function saveHistory(h) pcall(function() writefile(DATA.."/history/index.json",HttpService2:JSONEncode(h)) end) end
local function pushHistory(e) local h=loadHistory() table.insert(h,1,e) if #h>30 then table.remove(h,#h) end saveHistory(h) end
local function loadStats() local ok,r=pcall(function() local f=DATA.."/stats.json" if isfile(f) then return HttpService2:JSONDecode(readfile(f)) end return {success=0,fail=0,totalBytes=0} end) return (ok and r) or {success=0,fail=0,totalBytes=0} end
local function saveStats(s) pcall(function() writefile(DATA.."/stats.json",HttpService2:JSONEncode(s)) end) end
local function addStat(success,bytes) local s=loadStats() if success then s.success=(s.success or 0)+1 else s.fail=(s.fail or 0)+1 end s.totalBytes=(s.totalBytes or 0)+(bytes or 0) saveStats(s) return s end
local doCopy, doUploadSync
-- ── Precise Collision — post-process XML file after saving ─────────────
-- (client-side property change does not work because it is server-replicated)
local _FIDELITY_TOKEN = "PreciseConvexDecomposition"
local _FIDELITY_PATTERN = '<token name="CollisionFidelity">(%d+)</token>'

-- CollisionFidelity enum values in RBXLX format
-- 0=Default, 1=Hull, 2=Box, 3=Disabled, 4=PreciseConvexDecomposition
local _FIDELITY_MAP = {
    Default                    = "0",
    Hull                       = "1",
    Box                        = "2",
    Disabled                   = "3",
    PreciseConvexDecomposition = "4",
}
-- Getter: always read live from CFG so dropdown change immediately takes effect
local function _getPreciseValue()
    return _FIDELITY_MAP[CFG.CollisionFidelityMode] or "4"
end

-- ── Forward declarations (fix: functions called before defined) ─────
local _findLatestFile
-- ────────────────────────────────────────────────────────────────────────────

local function _postProcessPrecise(filePath)
    if not filePath then return false, "no path" end

    -- ── Retry: wait up to 20 seconds for the file to appear ────────────────────
    local content  = nil
    local realPath = nil
    local maxWait  = 20
    local waited   = 0

    repeat
        local waitStep = (waited < 4) and 1.5 or 3
        task.wait(waitStep)
        waited = waited + waitStep

        local candidates = {
            filePath,
            filePath:gsub("%.rbxlx$", "") .. ".rbxlx",
            filePath:gsub("%.rbxl$",  "") .. ".rbxlx",
            filePath:gsub("%.rbxmx$", "") .. ".rbxmx",
        }
        for _, path in ipairs(candidates) do
            local ok, c = pcall(readfile, path)
            if ok and type(c) == "string" and #c > 500 then
                content  = c
                realPath = path
                break
            end
        end

        if not content then
            pcall(function()
                local latest = _findLatestFile(CFG.SaveFolder)
                if not latest then return end
                local ok, c = pcall(readfile, latest)
                if ok and type(c) == "string" and #c > 500 then
                    content  = c
                    realPath = latest
                end
            end)
        end
    until content or waited >= maxWait

    if not content then return false, "file not found after " .. waited .. "s" end

    -- XML check
    if not content:find("<roblox", 1, true) then
        return false, "binary format"
    end

    -- FIX 1: Check class not property — if no Union/MeshPart exists, skip
    local hasUnion = content:find('class="UnionOperation"', 1, true)
    local hasMesh  = content:find('class="MeshPart"',      1, true)
    if not hasUnion and not hasMesh then
        return true, "0"  -- no Union/MeshPart found in file
    end

    local target    = _getPreciseValue()   -- "4" (or another value based on setting)
    local targetStr = "PreciseConvexDecomposition"
    local changed   = 0

    -- FIX 2: More robust pattern — handles spaces & string enum values
    -- Format standar: <token name="CollisionFidelity">0</token>
    -- Format alt:     <token name="CollisionFidelity">Default</token>
    -- Format lain:    <int name="CollisionFidelity">0</int>  (beberapa SSI)
    local newContent = content

    for _, tagName in ipairs({"token", "int"}) do
        newContent = newContent:gsub(
            '(<' .. tagName .. '%s+name%s*=%s*"CollisionFidelity"%s*>)([^<]+)(</' .. tagName .. '%s*>)',
            function(open, cur, close)
                local trimmed = cur:match("^%s*(.-)%s*$")
                if trimmed ~= target and trimmed ~= targetStr then
                    changed += 1
                    return open .. target .. close
                end
                return open .. cur .. close
            end
        )
    end

    -- FIX 3: INSERT CollisionFidelity for Union/MeshPart missing the property
    -- (Happens when saveinstance omits property because value is default)
    -- Process line-by-line for safety on large multi-line files
    local insertCount = 0
    local lines = {}
    for line in newContent:gmatch("([^\n]*)\n?") do
        lines[#lines+1] = line
    end

    local inTarget    = false
    local inProps     = false
    local hasCollFid  = false
    local result      = {}

    for _, line in ipairs(lines) do
        -- Entering UnionOperation or MeshPart block
        if line:find('class="UnionOperation"') or line:find('class="MeshPart"') then
            inTarget   = true
            inProps    = false
            hasCollFid = false
        end

        if inTarget then
            -- Leaving item block
            if line:find("</Item>") then
                inTarget   = false
                inProps    = false
                hasCollFid = false
            -- Entering <Properties> block
            elseif line:find("<Properties>") then
                inProps    = true
                hasCollFid = false
            -- Check if CollisionFidelity already present
            elseif inProps and line:find('name="CollisionFidelity"') then
                hasCollFid = true
            -- Leaving </Properties> — inject if not already present
            elseif inProps and line:find("</Properties>") then
                if not hasCollFid then
                    local indent = line:match("^(%s*)") or "\t\t\t"
                    table.insert(result, indent .. '<token name="CollisionFidelity">' .. target .. '</token>')
                    insertCount += 1
                end
                inProps = false
            end
        end

        table.insert(result, line)
    end

    if insertCount > 0 then
        newContent = table.concat(result, "\n")
        changed    += insertCount
    end

    -- If nothing changed at all (all already target), still OK
    if changed == 0 then return true, "0" end

    if type(newContent) ~= "string" or #newContent < 500 then
        return false, "gsub result invalid"
    end

    local wOk, wErr = pcall(writefile, realPath, newContent)
    if not wOk then return false, tostring(wErr) end
    return true, tostring(changed)
end
local isCopying = false
local schedulerRunning = false

-- ══════════════════════════════════════════════════════════════════
-- FIX 1 — Auto-Backup: startScheduler (previously undefined)
-- ══════════════════════════════════════════════════════════════════
local function startScheduler()
    if schedulerRunning then return end
    schedulerRunning = true
    task.spawn(function()
        while schedulerRunning and CFG.BackupEnabled do
            task.wait(CFG.BackupInterval * 60)  -- interval in minutes
            if not schedulerRunning or not CFG.BackupEnabled then break end
            if not isCopying then
                XNotify({
                    Title   = "[T] Auto-Backup",
                    Content = "Auto backup started…",
                    Duration = 3,
                    Color   = Color3.fromRGB(80,180,255)
                })
                doCopy(CFG.PlayerTriggerMode or "noscript", "AutoBackup")
            end
        end
        schedulerRunning = false
    end)
end

-- ══════════════════════════════════════════════════════════════════
-- FIX 2 — PlayerTrigger: monitor player count & trigger copy
-- ══════════════════════════════════════════════════════════════════
local _playerTriggerFired = false   -- prevent trigger spam

task.spawn(function()
    local Players = game:GetService("Players")
    while true do
        task.wait(5)  -- check every 5 seconds
        if not CFG.PlayerTrigger then
            _playerTriggerFired = false  -- reset when feature is disabled
        else
            local count = #Players:GetPlayers()
            if count >= CFG.PlayerTriggerCount and not _playerTriggerFired and not isCopying then
                _playerTriggerFired = true
                XNotify({
                    Title   = "> Player Trigger",
                    Content = string.format("Player: %d/%d — Auto copy (%s)…",
                        count, CFG.PlayerTriggerCount, CFG.PlayerTriggerMode),
                    Duration = 4,
                    Color   = Color3.fromRGB(255,200,40)
                })
                doCopy(CFG.PlayerTriggerMode or "noscript", "PlayerTrigger")
            elseif count < CFG.PlayerTriggerCount then
                _playerTriggerFired = false  -- reset if player count drops
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════════════
-- FIX 3 — Chat Commands: listener for chat commands
-- Commands: !copy / !copy noscript / !copy script /
--          !copy terrain / !copy full / !upload / !status
-- ══════════════════════════════════════════════════════════════════
task.spawn(function()
    local Players  = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    if not LocalPlayer then return end

    -- Wait until LocalPlayer is ready
    local ok = pcall(function() LocalPlayer:WaitForChild("PlayerGui", 10) end)

    LocalPlayer.Chatted:Connect(function(msg)
        if not CFG.ChatCommandEnabled then return end
        msg = msg:lower():gsub("^%s+", ""):gsub("%s+$", "")

        if msg == "!copy" or msg == "!copy noscript" then
            if not isCopying then doCopy("noscript", "ChatCmd") end
        elseif msg == "!copy script" then
            if not isCopying then doCopy("script", "ChatCmd") end

        elseif msg == "!upload" then
            if doUploadSync then task.spawn(doUploadSync) end
        elseif msg == "!status" then
            local s = setStatus and "…" or "–"
            XNotify({ Title="[i] Status", Content="Copying: " .. tostring(isCopying)
                .. "\nLA Active: " .. tostring(LA_ACTIVE), Duration=5 })
        elseif msg == "!help" then
            XNotify({ Title="[MSG] Chat Commands",
                Content="!copy — copy noscript\n!copy script\n!upload\n!status",
                Duration=8 })
        end
    end)
end)
-- ── Load All (unified: Model + BasePart/Union/MeshPart) ──
local cacheFolder = Instance.new("Folder")
cacheFolder.Name       = "_LoadAllCache"
cacheFolder.Archivable = true
cacheFolder.Parent     = workspace
local cached       = {}   -- maps orig → clone (or true if handled by parent Model)
local _cachedCount = 0
local LA_ACTIVE    = false
local _laOrigParents = {}
local _laAddConn   = nil
-- Parts Mode stub vars (kept for doCopy compat — no longer used functionally)
local _lpActive    = false
local _lpCached    = {}


local _flyActive=false local _ncActive=false
local _flySpeed=32 local _ncSpeed=32   -- separate speeds for Fly Safe vs Fly Noclip
local _flyConn=nil local _ncConn=nil
local _ssi_standard = nil
local _ssi_terrain = nil
local function _loadStandardSSI()
    if _ssi_standard then return _ssi_standard end
    local ok, result = pcall(function()
        local src = game:HttpGet(
            "https://raw.githubusercontent.com/luau/UniversalSynSaveInstance/main/saveinstance.luau",
            true)
        assert(src and #src > 100, "empty response")
        local fn = loadstring(src, "saveinstance")
        assert(fn, "loadstring failed")
        return fn()
    end)
    if ok and result then _ssi_standard = result end
    return _ssi_standard
end

local function _loadTerrainSSI()
    if _ssi_terrain then return _ssi_terrain end
    local ok, result = pcall(function()
        local src = game:HttpGet(
            "https://raw.githubusercontent.com/verysigmapro/UniversalSynSaveInstance-With-Save-Terrain/refs/heads/main/saveinstance.luau",
            true)
        assert(src and #src > 100, "empty response")
        local fn = loadstring(src, "saveinstance")
        assert(fn, "loadstring failed")
        return fn()
    end)
    if ok and result then _ssi_terrain = result end
    return _ssi_terrain
end
local function _detectSaveInstance()
    -- Check direct global first (works on most modern executors: Delta, AWP, Wave, Comet, KRNL, Synapse)
    if saveinstance then return saveinstance end
    -- Synapse X legacy
    if syn and syn.save_instance then return syn.save_instance end
    if syn and syn.saveinstance  then return syn.saveinstance  end
    -- Some executors expose it differently
    if KRNL_saveinstance          then return KRNL_saveinstance          end
    if _ENV and _ENV.saveinstance then return _ENV.saveinstance          end
    return nil
end

-- ── Anti-SaveInstance Bypass ─────────────────────────────────────────────────
-- Restores Archivable & clears metamethod hooks that games use to block saving
local function _applySaveBypass()
    local restore = {}   -- { [instance] = originalArchivable }
    local mtRestore = {} -- metamethod patches to undo

    -- 1. Force Archivable = true on ALL instances in game
    pcall(function()
        for _, obj in ipairs(game:GetDescendants()) do
            local ok, arch = pcall(function() return obj.Archivable end)
            if ok and not arch then
                local setOk = pcall(function() obj.Archivable = true end)
                if setOk then restore[obj] = false end
            end
        end
    end)

    -- 2. Unlock game/__metatable so saveinstance can read protected instances
    pcall(function()
        if not getrawmetatable then return end
        local mt = getrawmetatable(game)
        if not mt then return end
        if setreadonly then pcall(function() setreadonly(mt, false) end) end

        -- Remove __newindex hook (blocks property writes during clone/read)
        local ni = rawget(mt, "__newindex")
        if ni then
            rawset(mt, "__newindex", nil)
            mtRestore["game.__newindex"] = { mt = mt, fn = ni }
        end

        -- Remove __index hook if it's a function (some games hook it to detect SSI)
        local idx = rawget(mt, "__index")
        if type(idx) == "function" then
            -- Keep the original but wrap to suppress saveinstance detection
            rawset(mt, "__index", function(self, key)
                return idx(self, key)
            end)
            mtRestore["game.__index"] = { mt = mt, fn = idx }
        end
    end)

    -- 3. Unlock workspace metatable as well
    pcall(function()
        if not getrawmetatable then return end
        local mt = getrawmetatable(workspace)
        if not mt then return end
        if setreadonly then pcall(function() setreadonly(mt, false) end) end
        local ni = rawget(mt, "__newindex")
        if ni then
            rawset(mt, "__newindex", nil)
            mtRestore["ws.__newindex"] = { mt = mt, fn = ni }
        end
    end)

    -- 4. Restore __namecall if hooked (some anti-SSI hooks game:GetService etc.)
    pcall(function()
        if not getrawmetatable then return end
        local mt = getrawmetatable(game)
        if not mt then return end
        local nc = rawget(mt, "__namecall")
        if type(nc) == "function" then
            -- Wrap to allow saveinstance calls through
            rawset(mt, "__namecall", function(self, ...)
                return nc(self, ...)
            end)
        end
    end)

    return restore, mtRestore
end

local function _restoreSaveBypass(restore, mtRestore)
    -- Restore Archivable on instances that were changed
    for obj, arch in pairs(restore) do
        pcall(function() obj.Archivable = arch end)
    end
    -- Restore metamethods
    for _, info in pairs(mtRestore) do
        pcall(function()
            rawset(info.mt, "__newindex", info.fn)
            if setreadonly then setreadonly(info.mt, true) end
        end)
    end
end

local function _trySaveInstance(mode, folder, fname)
    pcall(function() if not isfolder(folder) then makefolder(folder) end end)

    local withScripts = (mode == "script")
    local ext         = _getExt()
    local cleanFname  = fname:gsub("%.[a-zA-Z]+$", "")
    local fullPath    = folder .. "/" .. cleanFname .. ext

    -- Apply anti-saveinstance bypass before saving
    local _restore, _mtRestore = _applySaveBypass()

    local ok, err = pcall(function()
        local Params = {
            RepoURL = "https://raw.githubusercontent.com/luau/UniversalSynSaveInstance/main/",
            SSI     = "saveinstance",
        }
        local src = game:HttpGet(Params.RepoURL .. Params.SSI .. ".luau", true)
        local synsaveinstance = loadstring(src, Params.SSI)()
        local Options = {
            FilePath  = fullPath,
            Decompile = withScripts,  -- true = with script, false = without script
            SafeMode  = false,        -- SafeMode disabled
        }
        synsaveinstance(Options)
    end)

    _restoreSaveBypass(_restore, _mtRestore)

    if ok then return true, nil end
    return false, tostring(err)
end
_findLatestFile = function(folder)
    local found = nil
    local foundTime = 0
    pcall(function()
        if not isfolder(folder) then return end
        for _, f in ipairs(listfiles(folder)) do
            if f:match("%.[Rr][Bb][Xx][Ll][Xx]?$") or f:match("%.[Rr][Bb][Xx][Mm][Xx]?$") then
                local ok, attr = pcall(function()
                    if filemodifiedtime then return filemodifiedtime(f) end
                    return 0
                end)
                local t = (ok and attr) or 0
                if t > foundTime then foundTime = t found = f end
            end
        end
        if not found then
            for _, f in ipairs(listfiles(folder)) do
                if f:match("%.[Rr][Bb][Xx][Ll][Xx]?$") or f:match("%.[Rr][Bb][Xx][Mm][Xx]?$") then
                    found = f
                end
            end
        end
    end)
    return found
end
local function _getFileSize(path)
    local sz = 0
    pcall(function()
        if path and isfile(path) then
            local d = readfile(path)
            sz = d and #d or 0
        end
    end)
    return sz
end
doCopy = function(mode, trigger)
    if isCopying then
        XNotify({ Title = "Busy", Content = "Already copying, please wait.", Duration = 3, Color = Color3.fromRGB(220,150,40) })
        return
    end
    isCopying = true
    local cancelled  = false
    local _copyDone  = false
    local _copyStage = "Starting..."
    local _copyProg  = 0

    -- ── UI Progress Modal ─────────────────────────────────────────────────
    local modeLabel = ({
        noscript       = "No Script",
        script         = "With Script",
    })[mode] or mode

    showFeatureModal("◆ Copy Game", "☰",
        "Initializing copy...\nMode: " .. modeLabel, function() cancelled = true end)

    -- Smooth progress bar animation thread
    task.spawn(function()
        local _smoothTarget = 0
        local _smoothCur    = 0
        while not _copyDone do
            _smoothTarget = _copyProg
            -- Smooth movement toward target, never moves backward
            if _smoothCur < _smoothTarget then
                _smoothCur = math.min(_smoothCur + 0.012, _smoothTarget)
            end
            local lines = {
                "◆ " .. modeLabel,
                "",
                "▶ " .. _copyStage,
                "",
                string.format("[%s%s]  %d%%",
                    string.rep("█", math.floor(_smoothCur * 20)),
                    string.rep("░", 20 - math.floor(_smoothCur * 20)),
                    math.floor(_smoothCur * 100)
                ),
            }
            pcall(updateFeatureModal, table.concat(lines, "\n"), _smoothCur)
            task.wait(0.05)
        end
    end)

    task.spawn(function()
        local ok2, err2 = pcall(function()
            _copyStage = "Counting instances..."
            _copyProg  = 0.05
            task.wait(0.2)
            if cancelled then return end
            local instCount = countInst()
            _copyStage = string.format("[#] %d instances found", instCount)
            _copyProg  = 0.12
            task.wait(0.15)
            if cancelled then return end
            local fname  = applyTemplate(CFG.FilenameTemplate)
            local folder = CFG.SaveFolder
            local saveOk  = false
            local saveErr = "unknown"
            local savedPath = nil
            -- Freeze Load All during copy so clone position does not change while saveinstance runs
            _copyStage = "Freezing Load All..."
            _copyProg  = 0.18
            local _wasLAActive = LA_ACTIVE
            local _wasLPActive = _lpActive
            if LA_ACTIVE  then LA_ACTIVE  = false end
            if _lpActive  then _lpActive  = false end
            task.wait(0.1)

            -- Restore all cached clones to workspace before saveinstance runs
            _copyStage = "Restoring cached parts..."
            _copyProg  = 0.195
            pcall(function()
                for orig, clone in pairs(cached) do
                    if type(clone) ~= "boolean" and clone then
                        local origIn = false
                        pcall(function() origIn = orig:IsDescendantOf(workspace) end)
                        if not origIn then
                            local tgt = workspace
                            pcall(function()
                                local op = _laOrigParents[orig]
                                if op and op.Parent then tgt = op end
                            end)
                            pcall(function() clone.Parent = tgt end)
                        end
                    end
                end
            end)
            task.wait(0.05)

            _copyStage = "Preparing watermark..."
            _copyProg  = 0.22
            -- Inject credit watermark BEFORE saving so it's baked into the file
            local _injectedBlur = nil
            pcall(function()
                local Lighting = game:GetService("Lighting")
                -- Remove old watermark if exists
                local old = Lighting:FindFirstChild("XinnzCopy")
                if old then old:Destroy() end
                -- Watermark folder (visible in Studio Explorer)
                local folder = Instance.new("Folder")
                folder.Name = "XinnzCopy"
                folder.Parent = Lighting
                _injectedBlur = folder
                -- Credit StringValue
                local credit = Instance.new("StringValue")
                credit.Name  = "CopiedBy"
                credit.Value = "Xinnz Hub v1.5 | discord.gg/gsteVPKnZ"
                credit.Parent = folder
                -- Timestamp
                local ts = Instance.new("StringValue")
                ts.Name  = "Timestamp"
                ts.Value = safeDate() .. " | Game: " .. getRealGameName()
                ts.Parent = folder
                -- Tool name
                local tool = Instance.new("StringValue")
                tool.Name  = "Tool"
                tool.Value = "github.com/xinnzhub"
                tool.Parent = folder
                -- BlurEffect inside folder so it's still findable
                local blur = Instance.new("BlurEffect")
                blur.Name  = "XinnzBlur"
                blur.Size  = 0
                blur.Parent = folder
            end)
            -- ── PreciseConvexDecomposition via post-process XML ──
            -- (done AFTER save succeeds, not before — because CollisionFidelity
            --  is a server property that cannot be changed from the client)
            local _preciseCount = 0

            _copyStage = "Checking duplicates..."
            _copyProg  = 0.27
            -- ── FIX 5: Duplicate Check ────────────────────────────────────────
            if CFG.DupCheck then
                local checkPath = folder .. "/" .. fname .. _getExt()
                local fileExists = false
                pcall(function() fileExists = isfile(checkPath) end)
                if fileExists then
                    local sz = _getFileSize(checkPath)
                    updateFeatureModal("[!] Duplicate detected!\n" .. fname .. _getExt()
                        .. "\n(" .. fmtBytes(sz) .. ")\nSkipping…", 0.5)
                    task.wait(2)
                    closeFeatureModal()
                    isCopying = false
                    XNotify({
                        Title   = "[!] Duplicate Check",
                        Content = "File already exists:\n" .. fname .. _getExt()
                            .. "\nRename the file or disable Duplicate Check.",
                        Duration = 5,
                        Color   = Color3.fromRGB(240,180,40)
                    })
                    return
                end
            end

            -- Inject decompiled sources (constants) before save
            local _injectedSources = {}
            if mode == "script" and decompile then
                _copyStage = "Decompiling scripts (constants)..."
                _copyProg  = 0.29
                _injectedSources = _injectDecompiledSources()
                local decompCount = 0
                for _ in pairs(_injectedSources) do decompCount += 1 end
                _copyStage = "Decompiled " .. decompCount .. " scripts"
                _copyProg  = 0.31
                task.wait(0.05)
            end

            for attempt = 1, CFG.RetryAttempts do
                if cancelled then break end
                _copyStage = string.format("Saving file... (attempt %d/%d)", attempt, CFG.RetryAttempts)
                _copyProg  = 0.32 + (attempt - 1) * 0.08

                local ok, err = _trySaveInstance(mode, folder, fname)

                if ok then
                    saveOk    = true
                    saveErr   = nil
                    savedPath = folder .. "/" .. fname .. _getExt()
                    break
                else
                    saveErr = tostring(err or "unknown")
                    if attempt < CFG.RetryAttempts then
                        _copyStage = string.format("[!] Attempt %d failed, retrying...", attempt)
                        _copyProg  = 0.15
                        task.wait(2)
                    end
                end
            end  -- end save attempt loop

            -- Restore original script sources (undo inject)
            _restoreDecompiledSources(_injectedSources)

            if cancelled then
                pcall(function() if _injectedBlur then _injectedBlur:Destroy() end end)
                return
            end
            pcall(function() if _injectedBlur then _injectedBlur:Destroy() end end)

            local fileSize = 0
            if saveOk then
                fileSize = _getFileSize(savedPath)
                if fileSize == 0 then
                    local latest = _findLatestFile(folder)
                    if latest then
                        fileSize  = _getFileSize(latest)
                        savedPath = latest
                    end
                end
                -- ── FIX 4: Auto-Organize ─────────────────────────────────────────
                -- Move file to subfolder: SaveFolder/GameName/file.rbxlx
                if CFG.AutoOrganize and savedPath then
                    pcall(function()
                        local gameName = getRealGameName()
                            :gsub('[<>:"/\\|?*]', "_")  -- sanitize folder name\n:sub(1, 60)
                        local orgFolder = folder .. "/" .. gameName
                        if not isfolder(orgFolder) then makefolder(orgFolder) end
                        local fileName  = savedPath:match("[^/\\]+$") or (fname .. _getExt())
                        local newPath   = orgFolder .. "/" .. fileName
                        -- Only move if file is not already there
                        if not isfile(newPath) and isfile(savedPath) then
                            local data = readfile(savedPath)
                            writefile(newPath, data)
                            delfile(savedPath)
                            savedPath = newPath
                        end
                    end)
                end
                -- Post-process AFTER savedPath is final
                -- Only applicable to XML formats (RBXLX / RBXMX); skip binary RBXL / RBXM
                local _isXmlFormat = (CFG.OutputFormat == "RBXLX" or CFG.OutputFormat == "RBXMX")
                if CFG.PreciseCollision and _isXmlFormat then
                    _copyStage = "⚙ Setting CollisionFidelity → " .. tostring(CFG.CollisionFidelityMode) .. "..."
                    _copyProg  = 0.90
                    local pOk, pResult = _postProcessPrecise(savedPath)
                    if pOk and tonumber(pResult) and tonumber(pResult) > 0 then
                        _preciseCount = tonumber(pResult)
                    elseif not pOk then
                        XNotify({ Title="[!] CollisionFidelity", Content="Post-process failed:\n"..tostring(pResult).."\n(Format: "..tostring(CFG.OutputFormat)..")", Duration=5, Color=Color3.fromRGB(255,180,40) })
                    end
                elseif CFG.PreciseCollision and not _isXmlFormat then
                    XNotify({ Title=" CollisionFidelity Skipped", Content="OutputFormat '"..tostring(CFG.OutputFormat).."' is binary.\nSwitch to RBXLX or RBXMX to use Precise Collision.", Duration=5, Color=Color3.fromRGB(200,160,40) })
                end
            end
            if saveOk then
                local sizeStr = fmtBytes(fileSize)
                _copyStage = string.format("[Done] Saved! Size: %s", sizeStr)
                _copyProg  = 1.0
                task.wait(0.3) -- let animation reach 100%
                _copyDone  = true
                updateFeatureModal(string.format(
                    "◆ Copy Complete!\n\n□ Folder : %s\n▼ Size   : %s\n★ Mode   : %s",
                    folder, sizeStr, modeLabel), 1)
                addStat(true, fileSize)
                pushHistory({
                    mode     = mode, trigger = trigger,
                    gameName = getRealGameName(), size = sizeStr,
                    success  = true, date = safeDate(),
                })
                playSound(1.5)
                task.wait(1.5)
                closeFeatureModal()
                setStatus("[Done] Copy OK — " .. mode .. " — " .. safeDate())
                local preciseInfo = _preciseCount > 0
                    and ("\n ".. _preciseCount .." Union/Mesh → " .. tostring(CFG.CollisionFidelityMode)) or ""
                local decompInfo = (mode == "script" and decompile and next(_injectedSources) ~= nil)
                    and "\n Scripts decompiled (constants)" or ""
                XNotify({
                    Title   = "[Done] Copy Done",
                    Content = "Mode: " .. mode .. "\nSize: " .. sizeStr .. preciseInfo .. decompInfo,
                    Duration = 6,
                    Color   = Color3.fromRGB(40, 200, 100)
                })
                if CFG.AutoUpload and doUploadSync then task.spawn(doUploadSync) end
            else
                local shortErr = tostring(saveErr):sub(1, 100)
                updateFeatureModal("[X] Copy failed!\n" .. shortErr, 0)
                addStat(false, 0)
                pushHistory({
                    mode     = mode, trigger = trigger,
                    gameName = getRealGameName(), size = "0",
                    success  = false, date = safeDate(),
                })
                playSound(0.6)
                task.wait(2.5)
                closeFeatureModal()
                setStatus("[X] Copy failed — " .. mode)
                XNotify({
                    Title   = "[X] Copy Failed",
                    Content = shortErr:sub(1, 70),
                    Duration = 6,
                    Color   = Color3.fromRGB(220, 60, 70)
                })
            end
        end)
        _copyDone = true  -- stop animation thread
        if not ok2 then
            local msg = tostring(err2 or "unknown error"):sub(1, 120)
            pcall(closeFeatureModal)
            setStatus("[X] Error: " .. msg)
            XNotify({ Title = "[X] Error", Content = msg, Duration = 6, Color = Color3.fromRGB(220, 60, 70) })
        end
        -- Thaw Load All back to its previous state after copy is done
        pcall(function()
            if _wasLAActive then LA_ACTIVE = true end
            if _wasLPActive then _lpActive = true end
        end)
        isCopying = false
    end)
end
doUploadSync = function()
    local cancelled = false
    showFeatureModal("Upload File", "[UP]", "Preparing upload...", function() cancelled = true end)
    task.spawn(function()
        updateFeatureModal("Finding latest file...", 0.15)
        task.wait(0.3)
        if cancelled then closeFeatureModal() return end
        local latestFile = _findLatestFile(CFG.SaveFolder)
        if not latestFile then
            local altFolders = {
                CFG.SaveFolder,
                "workspace",
                "game",
                "saves",
                "XinnzData/saves",
                "",
            }
            for _, af in ipairs(altFolders) do
                pcall(function()
                    local files = (af == "") and listfiles(".") or (isfolder(af) and listfiles(af)) or {}
                    for _, f in ipairs(files) do
                        if f:match("%.[Rr][Bb][Xx][LlMm][Xx]?$") then
                            latestFile = f
                        end
                    end
                end)
                if latestFile then break end
            end
        end
        if not latestFile then
            updateFeatureModal("[X] File not found!\nRun Copy first.", 0)
            task.wait(2) closeFeatureModal()
            XNotify({ Title="Upload", Content="Game file not found.\nRun Copy first.", Duration=4, Color=Color3.fromRGB(220,60,70) })
            return
        end
        updateFeatureModal("□ Reading file...\n" .. latestFile:match("[^/\\]+$"), 0.3)
        task.wait(0.2)
        if cancelled then closeFeatureModal() return end
        local fileData = ""
        local readOk = false
        pcall(function()
            fileData = readfile(latestFile)
            readOk = fileData ~= nil and #fileData > 0
        end)
        if not readOk or #fileData < 10 then
            updateFeatureModal("[X] File empty or corrupt!\nRedo Copy.", 0)
            task.wait(2) closeFeatureModal()
            XNotify({ Title="Upload", Content="File empty/corrupt. Redo Copy first.", Duration=4, Color=Color3.fromRGB(220,60,70) })
            return
        end
        local service = CFG.UploadService or "catbox.moe"
        local fname   = latestFile:match("[^/\\]+$") or ("xinnz." .. (tostring(CFG.OutputFormat) or "RBXLX"):lower())
        local fileSize = #fileData
        updateFeatureModal(string.format("[UP] Uploading to %s...\n[=] %s (%s)", service, fname, fmtBytes(fileSize)), 0.5)
        task.wait(0.3)
        if cancelled then closeFeatureModal() return end
        local CR = "\r\n"
        local function makeMultipart(bd, fields, filefield, filename, data)
            local body = ""
            for k, v in pairs(fields) do
                body = body .. "--" .. bd .. CR
                    .. 'Content-Disposition: form-data; name="' .. k .. '"' .. CR .. CR
                    .. v .. CR
            end
            body = body
                .. "--" .. bd .. CR
                .. 'Content-Disposition: form-data; name="' .. filefield .. '"; filename="' .. filename .. '"' .. CR
                .. "Content-Type: application/octet-stream" .. CR .. CR
                .. data .. CR
                .. "--" .. bd .. "--" .. CR
            return body
        end
        local function tryUpload()
            local bd   = "XBound" .. tostring(os.time()) .. tostring(math.random(1000,9999))
            local link = nil
            if service == "litterbox" then
                local body = makeMultipart(bd, { reqtype="fileupload", time="24h" }, "fileToUpload", fname, fileData)
                for attempt = 1, 2 do
                    local ok, resp = httpReq({ Url="https://litterbox.catbox.moe/resources/internals/api.php",
                        Method="POST", Headers={["Content-Type"]="multipart/form-data; boundary="..bd}, Body=body })
                    if ok then
                        local b2 = getRespBody(resp)
                        if not isHTMLResp(b2) then
                            link = b2:match("^%s*(https?://[^%s\r\n]+)")
                        end
                    end
                    if link then break end
                    task.wait(1)
                end
            elseif service == "filebin" then
                local bin = "xinnz" .. tostring(os.time()):sub(-6)
                local ok, resp = httpReq({ Url="https://filebin.net/"..bin.."/"..fname,
                    Method="POST", Headers={["Content-Type"]="application/octet-stream"}, Body=fileData })
                if ok then
                    local b2 = getRespBody(resp)
                    local uri = b2:match('"uri"%s*:%s*"([^"]+)"')
                    link = uri and ("https://filebin.net"..uri) or ("https://filebin.net/"..bin)
                end
            else
                local body = makeMultipart(bd, { reqtype="fileupload" }, "fileToUpload", fname, fileData)
                for attempt = 1, 2 do
                    local ok, resp = httpReq({ Url="https://catbox.moe/user/api.php",
                        Method="POST", Headers={["Content-Type"]="multipart/form-data; boundary="..bd}, Body=body })
                    if ok then
                        local b2 = getRespBody(resp)
                        if not isHTMLResp(b2) then
                            link = b2:match("^%s*(https?://[^%s\r\n]+)")
                        end
                    end
                    if link then break end
                    bd = "XBound" .. tostring(os.time()) .. tostring(math.random(1000,9999))
                    body = makeMultipart(bd, { reqtype="fileupload" }, "fileToUpload", fname, fileData)
                    task.wait(1.5)
                end
            end
            return link
        end
        local link = tryUpload()
        if not link and service ~= "catbox.moe" then
            updateFeatureModal("[!] Failed at " .. service .. "...\nFalling back to catbox.moe...", 0.4)
            task.wait(0.5)
            local bd2   = "XBound" .. tostring(os.time())
            local CR2   = "\r\n"
            local body2 = "--"..bd2..CR2..'Content-Disposition: form-data; name="reqtype"'..CR2..CR2.."fileupload"..CR2
                .."--"..bd2..CR2..'Content-Disposition: form-data; name="fileToUpload"; filename="'..fname..'"'..CR2
                .."Content-Type: application/octet-stream"..CR2..CR2..fileData..CR2.."--"..bd2.."--"..CR2
            local ok3, resp3 = httpReq({ Url="https://catbox.moe/user/api.php", Method="POST",
                Headers={["Content-Type"]="multipart/form-data; boundary="..bd2}, Body=body2 })
            if ok3 then
                local b3 = getRespBody(resp3)
                if not isHTMLResp(b3) then link = b3:match("^%s*(https?://[^%s\r\n]+)") end
            end
        end
        if cancelled then closeFeatureModal() return end
        if link then
            updateFeatureModal("[Done] Upload successful!\n" .. link, 1)
            pcall(function()
                local lf = DATA.."/saves/links.txt"
                local prev = ""
                if isfile(lf) then prev = readfile(lf) end
                writefile(lf, link.."\n"..prev)
            end)
            _sendToUserWebhook(link, fname, fileSize, fileData)
            playSound(1.5)
            task.wait(2) closeFeatureModal()
            XNotify({ Title="[Done] Upload Done", Content=link, Duration=10, Color=Color3.fromRGB(40,200,100) })
        else
            updateFeatureModal("[X] Upload failed!\nMake sure:\n• HTTP Request ON\n• Format RBXLX\n• Internet stable", 0)
            playSound(0.6)
            task.wait(3) closeFeatureModal()
            XNotify({ Title="[X] Upload Failed", Content="HTTP active? Format RBXLX?\nTry again.", Duration=5, Color=Color3.fromRGB(220,60,70) })
        end
    end)
end
-- ── Shared character set — updated once, used by cachePart & _cacheLP ──────
local _charSet = {}   -- { [part] = true } all parts belonging to the local player character

local function _rebuildCharSet()
    _charSet = {}
    pcall(function()
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then
                for _, d in ipairs(p.Character:GetDescendants()) do
                    _charSet[d] = true
                end
                _charSet[p.Character] = true
            end
        end
    end)
end

-- Update charSet when character spawns/despawns
Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function(char)
        for _, d in ipairs(char:GetDescendants()) do _charSet[d] = true end
        _charSet[char] = true
        char.DescendantAdded:Connect(function(d) _charSet[d] = true end)
        char.DescendantRemoving:Connect(function(d) _charSet[d] = nil end)
    end)
    p.CharacterRemoving:Connect(function(char)
        for _, d in ipairs(char:GetDescendants()) do _charSet[d] = nil end
        _charSet[char] = nil
    end)
end)
-- Setup for already-existing player
for _, p in ipairs(Players:GetPlayers()) do
    if p.Character then
        for _, d in ipairs(p.Character:GetDescendants()) do _charSet[d] = true end
        _charSet[p.Character] = true
    end
    p.CharacterAdded:Connect(function(char)
        for _, d in ipairs(char:GetDescendants()) do _charSet[d] = true end
        _charSet[char] = true
        char.DescendantAdded:Connect(function(d) _charSet[d] = true end)
        char.DescendantRemoving:Connect(function(d) _charSet[d] = nil end)
    end)
    p.CharacterRemoving:Connect(function(char)
        for _, d in ipairs(char:GetDescendants()) do _charSet[d] = nil end
        _charSet[char] = nil
    end)
end

-- ── isCacheable: Model or any BasePart subclass (Part/MeshPart/Union/etc.) ──
local function isCacheable(inst)
    if inst == workspace or inst == workspace.Terrain then return false end
    return inst:IsA("Model") or inst:IsA("BasePart")
end

-- ── _safeClone: handle Archivable=false which causes Clone() to return nil ──
-- Fast path: try Clone() directly first — only force Archivable bypass if nil.
-- Much faster for instances that are already Archivable=true (the majority).
local function _safeClone(inst)
    local expectedClass = inst.ClassName

    -- Fast path: attempt Clone directly (no need to iterate descendants first)
    local clone = nil
    pcall(function() clone = inst:Clone() end)

    -- Type-mismatch check: some executors return a plain Part when cloning
    -- UnionOperation/MeshPart because CSG data is not accessible client-side.
    -- Try cloneref() as a fallback if available and the type is wrong.
    if clone and clone.ClassName ~= expectedClass then
        pcall(function()
            if cloneref then
                local ref = cloneref(inst)
                if ref and ref.ClassName == expectedClass then
                    clone:Destroy()
                    clone = ref
                end
            end
        end)
        -- If still wrong type, destroy the mismatched clone — better to have
        -- nothing than a Part pretending to be a UnionOperation in the saved file.
        if clone and clone.ClassName ~= expectedClass then
            pcall(function() clone:Destroy() end)
            clone = nil
        end
    end

    if clone then return clone end

    -- Slow path: some instances have Archivable=false, force bypass then retry
    local nonArchivable = {}

    local function forceArchivable(obj)
        local ok, arch = pcall(function() return obj.Archivable end)
        if not ok or arch then return end
        -- Method 1: direct set
        pcall(function() obj.Archivable = true end)
        local ok2, v2 = pcall(function() return obj.Archivable end)
        if ok2 and v2 then nonArchivable[#nonArchivable+1] = obj return end
        -- Method 2: sethiddenproperty
        pcall(function()
            if sethiddenproperty then sethiddenproperty(obj, "Archivable", true) end
        end)
        local ok3, v3 = pcall(function() return obj.Archivable end)
        if ok3 and v3 then nonArchivable[#nonArchivable+1] = obj return end
        -- Method 3: metatable unlock
        pcall(function()
            if not getrawmetatable then return end
            local mt = getrawmetatable(obj)
            if not mt then return end
            if setreadonly then pcall(function() setreadonly(mt, false) end) end
            obj.Archivable = true
        end)
        local ok4, v4 = pcall(function() return obj.Archivable end)
        if ok4 and v4 then nonArchivable[#nonArchivable+1] = obj end
    end

    pcall(function()
        forceArchivable(inst)
        for _, d in ipairs(inst:GetDescendants()) do
            pcall(function() forceArchivable(d) end)
        end
    end)

    pcall(function() clone = inst:Clone() end)

    -- Type check again after slow path
    if clone and clone.ClassName ~= expectedClass then
        pcall(function() clone:Destroy() end)
        clone = nil
    end

    pcall(function()
        for _, obj in ipairs(nonArchivable) do
            pcall(function() obj.Archivable = false end)
        end
    end)
    return clone
end


-- ═══════════════════════════════════════════════════════════════════════════
-- UNIFIED CACHE: handles Model, Part, MeshPart, UnionOperation, etc.
-- ═══════════════════════════════════════════════════════════════════════════
local function _anchorClone(clone)
    -- NOTE: CollisionFidelity intentionally NOT set here.
    -- Setting it on UnionOperation can corrupt the geometry data on some executors.
    -- It is handled only in the XML post-process step after saving.
    if clone:IsA("BasePart") then
        pcall(function() clone.Anchored   = true  end)
        pcall(function() clone.CanCollide = false end)
        pcall(function() clone.CastShadow = false end)
    else
        for _, obj in ipairs(clone:GetDescendants()) do
            pcall(function()
                if obj:IsA("BasePart") then
                    obj.Anchored   = true
                    obj.CanCollide = false
                    obj.CastShadow = false
                end
            end)
        end
    end
end

-- ═══════════════════════════════════════════════════════════════════════════
-- LAZY CLONE: record reference immediately (zero cost), clone ONLY when
-- the instance actually streams out. This means we never clone instances
-- that stay in workspace — drastically reduces clone count and lag.
-- ═══════════════════════════════════════════════════════════════════════════
local function _doClone(inst, pos, origParent)
    local clone = nil
    pcall(function() clone = inst:Clone() end)
    if not clone then return nil end

    -- Minimal setup only
    if clone:IsA("BasePart") then
        pcall(function() clone.Anchored   = true  end)
        pcall(function() clone.CanCollide = false end)
    else
        for _, obj in ipairs(clone:GetDescendants()) do
            if obj:IsA("BasePart") then
                pcall(function() obj.Anchored   = true  end)
                pcall(function() obj.CanCollide = false end)
            end
        end
    end

    -- Restore position
    if pos then
        pcall(function()
            if clone:IsA("BasePart") then
                clone.CFrame = CFrame.new(pos)
            elseif clone:IsA("Model") then
                clone:PivotTo(CFrame.new(pos))
            end
        end)
    end

    -- Parent to origParent if still alive, else workspace
    local target = workspace
    pcall(function()
        if origParent and origParent.Parent then target = origParent end
    end)
    pcall(function() clone.Parent = target end)
    return clone
end

local function cacheInstance(inst, preCF)
    if cached[inst] then return end
    if not isCacheable(inst) then return end
    if cacheFolder and (inst == cacheFolder or inst:IsDescendantOf(cacheFolder)) then return end
    local char = game.Players.LocalPlayer and game.Players.LocalPlayer.Character
    if char and (inst == char or inst:IsDescendantOf(char)) then return end
    if _charSet and _charSet[inst] then return end

    -- Reserve slot
    cached[inst] = true

    -- Capture position immediately (before any yield)
    local pos = nil
    if preCF then
        pos = Vector3.new(preCF.X, preCF.Y, preCF.Z)
    else
        pcall(function()
            if inst:IsA("BasePart") then pos = inst.Position
            elseif inst:IsA("Model") then pos = inst:GetPivot().Position end
        end)
    end

    local origParent = inst.Parent
    _laOrigParents[inst] = origParent

    -- Store lightweight record (no clone yet)
    cached[inst]  = { pos = pos }
    _cachedCount += 1

    -- Mark Model descendants
    if inst:IsA("Model") then
        for _, desc in ipairs(inst:GetDescendants()) do
            if not cached[desc] then cached[desc] = true end
        end
    end

    -- LAZY CLONE: only clone when instance leaves workspace
    inst.AncestryChanged:Connect(function()
        if not LA_ACTIVE then return end

        if inst:IsDescendantOf(workspace) then
            -- Instance came back — destroy clone if one exists
            local rec = cached[inst]
            if type(rec) == "table" and rec.clone then
                pcall(function() rec.clone:Destroy() end)
                rec.clone = nil
            elseif rec ~= nil and type(rec) ~= "boolean" and type(rec) ~= "table" then
                pcall(function() rec:Destroy() end)
                cached[inst] = { pos = pos }
            end
            return
        end

        -- Instance left workspace → clone NOW (synchronous, no extra spawn)
        local rec = cached[inst]
        if type(rec) == "table" and rec.clone then return end
        if type(rec) ~= "boolean" and type(rec) ~= "table" then return end

        local clone = _doClone(inst, pos, origParent)
        if clone then
            cached[inst] = clone
        end
    end)
end

-- Alias for doCopy compatibility
local cachePart = cacheInstance

-- ═══════════════════════════════════════════════════════════════════════════
-- TERRAIN CACHE SYSTEM — voxel-based, ReadVoxels/WriteVoxels, no USSI needed
-- ═══════════════════════════════════════════════════════════════════════════
local _TRES           = 4       -- Roblox terrain voxel resolution (studs)
local _TCHUNK         = 256     -- chunk size in studs (64 voxels per axis)
local _terrainChunks  = {}      -- { min, max, mats, occs, samplePos, sampleMat }
local _terrainChunkSet= {}      -- key="x,y,z" → true, fast dedup for capture
local _terrainCached  = false
local _terrainChunkN  = 0
local _terrainActive  = false   -- terrain monitor loop running
local _terrainCapture = false   -- terrain capture loop running
local CAPTURE_RADIUS  = 256     -- studs around player to scan for new terrain

-- Snap a Vector3 to the voxel grid
local function _tSnap(v)
    return Vector3.new(
        math.floor(v.X/_TRES)*_TRES,
        math.floor(v.Y/_TRES)*_TRES,
        math.floor(v.Z/_TRES)*_TRES
    )
end

-- Snap a Region3 to voxel grid manually (no ExpandToGrid — not available in exploits)
local function _tSnapReg(minV, maxV, res)
    return Region3.new(
        Vector3.new(
            math.floor(minV.X/res)*res,
            math.floor(minV.Y/res)*res,
            math.floor(minV.Z/res)*res
        ),
        Vector3.new(
            math.ceil(maxV.X/res)*res,
            math.ceil(maxV.Y/res)*res,
            math.ceil(maxV.Z/res)*res
        )
    )
end

-- Check if a voxel materialMap has any non-Air voxel
local function _tHasData(mats)
    for x=1,#mats do for y=1,#mats[x] do for z=1,#mats[x][y] do
        if mats[x][y][z] ~= Enum.Material.Air then return true end
    end end end
    return false
end

-- Get world position + material of first non-Air voxel in a chunk (for sampling)
local function _tGetSample(mats, cMin)
    for x=1,#mats do for y=1,#mats[x] do for z=1,#mats[x][y] do
        if mats[x][y][z] ~= Enum.Material.Air then
            local pos = cMin + Vector3.new((x-0.5)*_TRES,(y-0.5)*_TRES,(z-0.5)*_TRES)
            return pos, mats[x][y][z]
        end
    end end end
    return nil, nil
end

-- Write one chunk back to terrain
local function _tWriteChunk(chunk)
    pcall(function()
        workspace.Terrain:WriteVoxels(
            _tSnapReg(chunk.min, chunk.max, _TRES),
            _TRES, chunk.mats, chunk.occs
        )
    end)
end

-- Restore ALL terrain chunks (call before SSI / copy runs)
local function _restoreTerrainNow()
    if not _terrainCached or #_terrainChunks == 0 then return 0 end
    local n = #_terrainChunks
    for i, chunk in ipairs(_terrainChunks) do
        _tWriteChunk(chunk)
        if i % 25 == 0 then task.wait(0) end
    end
    return n
end

-- Scan and cache ALL terrain voxels in chunks
local function _cacheAllTerrain()
    local terrain = workspace.Terrain
    _terrainChunks   = {}
    _terrainChunkSet = {}
    _terrainCached   = false
    _terrainChunkN   = 0

    -- Get actual terrain bounds (MaxExtents = Region3 of used terrain)
    local minP = Vector3.new(-2048,-512,-2048)
    local maxP = Vector3.new(2048,2048,2048)
    pcall(function()
        local ext = terrain.MaxExtents
        if ext then
            -- MaxExtents returns Region3int16, convert to Vector3 explicitly
            minP = Vector3.new(ext.Min.X, ext.Min.Y, ext.Min.Z)
            maxP = Vector3.new(ext.Max.X, ext.Max.Y, ext.Max.Z)
        end
    end)
    minP = _tSnap(minP)
    maxP = _tSnap(Vector3.new(maxP.X + _TRES, maxP.Y + _TRES, maxP.Z + _TRES))

    local xN = math.max(math.ceil((maxP.X-minP.X)/_TCHUNK),1)
    local yN = math.max(math.ceil((maxP.Y-minP.Y)/_TCHUNK),1)
    local zN = math.max(math.ceil((maxP.Z-minP.Z)/_TCHUNK),1)
    local totalEst = xN * yN * zN
    local scanned  = 0

    local x = minP.X
    while x < maxP.X do
        local y = minP.Y
        while y < maxP.Y do
            local z = minP.Z
            while z < maxP.Z do
                if not LA_ACTIVE then break end
                local cMin = Vector3.new(x, y, z)
                local cMax = Vector3.new(
                    math.min(x+_TCHUNK, maxP.X),
                    math.min(y+_TCHUNK, maxP.Y),
                    math.min(z+_TCHUNK, maxP.Z)
                )

                -- ReadVoxels: region must be on voxel grid, min size 4x4x4
                local ok, mats, occs = pcall(function()
                    local reg = _tSnapReg(cMin, cMax, _TRES)
                    -- Guard: region too small after snap → skip
                    local sz = reg.Size
                    if sz.X < _TRES or sz.Y < _TRES or sz.Z < _TRES then
                        error("region too small")
                    end
                    return terrain:ReadVoxels(reg, _TRES)
                end)

                scanned += 1
                if ok and mats and _tHasData(mats) then
                    local sPos, sMat = _tGetSample(mats, cMin)
                    _terrainChunkN += 1
                    local key = x..","..y..","..z
                    _terrainChunkSet[key] = true
                    table.insert(_terrainChunks, {
                        min=cMin, max=cMax,
                        mats=mats, occs=occs,
                        samplePos=sPos, sampleMat=sMat
                    })
                end

                task.wait(0)  -- yield every chunk to avoid timeout
                if scanned % 5 == 0 then
                    local pct = math.floor(scanned/totalEst*100)
                    _setLoadStatus(
                        "[..] TERRAIN "..pct.."%",
                        "[>>] "..scanned.."/"..totalEst.." chunks\n"..
                        "[PKG] ".._terrainChunkN.." chunks cached"
                    )
                end

                z = z + _TCHUNK
            end
            if not LA_ACTIVE then break end
            y = y + _TCHUNK
        end
        if not LA_ACTIVE then break end
        x = x + _TCHUNK
    end

    _terrainCached = _terrainChunkN > 0
    return _terrainChunkN, scanned
end

-- Monitor: rotate through chunks in batches — 10 per tick, no freeze
local _tMonIdx = 1
local function _startTerrainMonitor()
    if _terrainActive then return end
    _terrainActive = true
    task.spawn(function()
        local terrain  = workspace.Terrain
        local SAMPLE_R = Vector3.new(_TRES/2, _TRES/2, _TRES/2)
        local BATCH    = 10   -- check 10 chunks per 0.1s tick
        while LA_ACTIVE and _terrainActive and _terrainCached do
            task.wait(0.1)
            local total = #_terrainChunks
            if total == 0 then break end

            for i = 1, BATCH do
                if not (LA_ACTIVE and _terrainActive) then break end
                local idx = ((_tMonIdx - 1 + i - 1) % total) + 1
                local chunk = _terrainChunks[idx]
                if chunk and chunk.samplePos then
                    local ok, mat = pcall(function()
                        local m = terrain:ReadVoxels(
                            Region3.new(
                                chunk.samplePos - SAMPLE_R,
                                chunk.samplePos + SAMPLE_R
                            ), _TRES
                        )
                        return m and m[1] and m[1][1] and m[1][1][1]
                    end)
                    if ok and mat == Enum.Material.Air
                       and chunk.sampleMat ~= Enum.Material.Air then
                        _tWriteChunk(chunk)
                    end
                end
                task.wait(0)  -- yield between ReadVoxels calls
            end

            _tMonIdx = ((_tMonIdx - 1 + BATCH) % total) + 1
        end
        _terrainActive = false
    end)
end

-- Capture: scan terrain around player, add NEW chunks not yet cached
local function _startTerrainCapture()
    if _terrainCapture then return end
    _terrainCapture = true
    task.spawn(function()
        local terrain = workspace.Terrain
        local Players = game:GetService("Players")

        while LA_ACTIVE and _terrainCapture do
            local rootPos
            pcall(function()
                local root = Players.LocalPlayer.Character
                    and Players.LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if root then rootPos = root.Position end
            end)

            local newFound = 0

            if rootPos then
                local R  = CAPTURE_RADIUS
                local RY = 128  -- Y range: flat terrain needs less vertical coverage
                local bx = math.floor(rootPos.X / _TCHUNK) * _TCHUNK
                local by = math.floor(rootPos.Y / _TCHUNK) * _TCHUNK
                local bz = math.floor(rootPos.Z / _TCHUNK) * _TCHUNK

                local xStart = math.floor((bx - R)  / _TCHUNK) * _TCHUNK
                local xEnd   = math.ceil ((bx + R)  / _TCHUNK) * _TCHUNK
                local yStart = math.floor((by - RY) / _TCHUNK) * _TCHUNK
                local yEnd   = math.ceil ((by + RY) / _TCHUNK) * _TCHUNK
                local zStart = math.floor((bz - R)  / _TCHUNK) * _TCHUNK
                local zEnd   = math.ceil ((bz + R)  / _TCHUNK) * _TCHUNK

                local frameTime = os.clock()

                for cx = xStart, xEnd - _TCHUNK, _TCHUNK do
                    for cy = yStart, yEnd - _TCHUNK, _TCHUNK do
                        for cz = zStart, zEnd - _TCHUNK, _TCHUNK do
                            if not (LA_ACTIVE and _terrainCapture) then break end

                            local key = cx..","..cy..","..cz
                            if not _terrainChunkSet[key] then
                                local cMin = Vector3.new(cx, cy, cz)
                                local cMax = Vector3.new(cx + _TCHUNK, cy + _TCHUNK, cz + _TCHUNK)

                                -- Move ReadVoxels to parallel thread → main thread stays smooth
                                local ok, mats, occs
                                pcall(task.desynchronize)
                                ok, mats, occs = pcall(function()
                                    return terrain:ReadVoxels(
                                        _tSnapReg(cMin, cMax, _TRES), _TRES
                                    )
                                end)
                                pcall(task.synchronize)

                                if ok and mats then
                                    _terrainChunkSet[key] = true
                                    if _tHasData(mats) then
                                        local sPos, sMat = _tGetSample(mats, cMin)
                                        _terrainChunkN += 1
                                        _terrainCached  = true
                                        newFound        += 1
                                        table.insert(_terrainChunks, {
                                            min=cMin, max=cMax,
                                            mats=mats, occs=occs,
                                            samplePos=sPos, sampleMat=sMat,
                                        })
                                    end
                                end

                                -- Fallback yield if desync not available or budget exceeded
                                if os.clock() - frameTime >= 0.005 then
                                    task.wait(0)
                                    frameTime = os.clock()
                                end
                            end
                        end
                    end
                end

                if newFound > 0 then
                    -- capture notification disabled
                end
            end

            -- Adaptive wait: faster if new chunks found, slower if area fully scanned
            task.wait(newFound > 0 and 0.1 or 0.4)
        end
        _terrainCapture = false
    end)
end
local _showTrnHUD  -- forward declaration (defined later, after GUI setup)
local _hideTrnHUD  -- forward declaration

local function _laStart()
    if LA_ACTIVE then return end
    LA_ACTIVE    = true
    cached       = {}
    _cachedCount = 0
    _laOrigParents = {}

    -- Reset cache folder
    pcall(function()
        for _, ch in ipairs(cacheFolder:GetChildren()) do
            pcall(function() ch:Destroy() end)
        end
    end)

    _setLoadStatus("[..] LOAD ALL ON", "Scanning workspace…")
    XNotify({ Title="[*] Load All", Content="Started! Scanning…", Duration=3, Color=Color3.fromRGB(40,200,100) })

    -- ── Fast pre-check helper ────────────────────────────────────────────
    local function _shouldCache(obj)
        if cached[obj] then return false end
        if not isCacheable(obj) then return false end
        if obj:IsDescendantOf(cacheFolder) then return false end
        local char = game.Players.LocalPlayer and game.Players.LocalPlayer.Character
        if char and (obj == char or obj:IsDescendantOf(char)) then return false end
        return true
    end

    -- ── Atomic counters for fast status (no iteration needed) ───────────
    local _laInWorld = 0  -- instances currently in workspace
    local _laCloned  = 0  -- lazy clones created so far

    -- ── DescendantAdded: BYPASS queue — immediate processing ────────────
    if _laAddConn then pcall(function() _laAddConn:Disconnect() end) end
    _laAddConn = workspace.DescendantAdded:Connect(function(obj)
        if not LA_ACTIVE then return end
        if not _shouldCache(obj) then return end

        -- Pre-reserve slot immediately (synchronous)
        cached[obj] = true

        -- If obj is a Model, pre-mark ALL its children NOW before their
        -- individual DescendantAdded events fire — prevents N redundant spawns
        if obj:IsA("Model") then
            for _, desc in ipairs(obj:GetDescendants()) do
                if not cached[desc] then cached[desc] = true end
            end
        end

        -- Capture CFrame before any yield
        local earlyFrame
        if obj:IsA("BasePart") then pcall(function() earlyFrame = obj.CFrame end) end

        task.spawn(function()
            cached[obj] = nil
            pcall(cacheInstance, obj, earlyFrame)
            if cached[obj] and cached[obj] ~= true then
                _laInWorld += 1  -- successfully recorded
            end
        end)
    end)

    -- ── Shared keep-alive: force-stream all recorded positions every 3s ──
    task.spawn(function()
        while LA_ACTIVE do
            task.wait(3)
            if not LA_ACTIVE then break end
            local requested = {}
            for inst, data in pairs(cached) do
                local pos = nil
                pcall(function()
                    if type(data) == "table" and data.pos then
                        pos = data.pos
                    elseif type(data) ~= "boolean" and data.IsA then
                        -- data is a clone instance
                        if data:IsA("BasePart") then pos = data.Position
                        elseif data:IsA("Model") then pos = data:GetPivot().Position end
                    end
                end)
                if pos then
                    local key = math.floor(pos.X/200)..","..math.floor(pos.Z/200)
                    if not requested[key] then
                        requested[key] = true
                        pcall(function() workspace:RequestStreamAroundAsync(pos, 600) end)
                        task.wait(0.02)
                    end
                end
            end
        end
    end)

    -- ── Initial scan: parallel workers + index pointer (no table.remove) ──
    task.spawn(function()
        -- Build scan list (fast, no yield)
        local all = workspace:GetDescendants()
        local scanList = {}
        for _, obj in ipairs(all) do
            if _shouldCache(obj) then
                local ef = nil
                if obj:IsA("BasePart") then pcall(function() ef = obj.CFrame end) end
                cached[obj] = true  -- pre-reserve
                scanList[#scanList + 1] = {obj, ef}
            end
        end
        all = nil
        local qTotal   = #scanList
        local scanHead = 1          -- shared index pointer (O(1) access, no table.remove)
        local done     = 0          -- workers finished counter
        local NUM_WORKERS = 3       -- parallel workers

        for _ = 1, NUM_WORKERS do
            task.spawn(function()
                local frameTime = os.clock()
                while LA_ACTIVE do
                    -- Atomically claim next item
                    local idx = scanHead
                    if idx > qTotal then break end
                    scanHead = idx + 1

                    local item = scanList[idx]
                    if item and cached[item[1]] == true then
                        cached[item[1]] = nil
                        pcall(cacheInstance, item[1], item[2])
                    end

                    -- Yield every 8ms to keep framerate smooth
                    if os.clock() - frameTime >= 0.008 then
                        local pct = math.min(math.floor(scanHead / math.max(qTotal,1) * 100), 99)
                        _setLoadStatus("[..] SCANNING "..pct.."%",
                            "[>>] "..math.min(scanHead,qTotal).."/"..qTotal..
                            "\n[PKG] ".._cachedCount.." cached")
                        task.wait(0)
                        frameTime = os.clock()
                    end
                end
                done += 1
            end)
        end

        -- Wait for ALL workers to finish (not a queue length check)
        while LA_ACTIVE and done < NUM_WORKERS do task.wait(0.05) end
        scanList = nil

        if not LA_ACTIVE then return end

        _setLoadStatus("[..] SCANNING 100%", "[>>] "..qTotal.."/"..qTotal.."\n[PKG] ".._cachedCount.." cached")
        task.wait(0.2)

        XNotify({ Title="[OK] Load All", Content=_cachedCount.." items cached!\nScan complete.", Duration=4, Color=Color3.fromRGB(40,200,100) })

        -- Check for terrain
        local _hasTerrain = false
        pcall(function()
            local terrain = workspace.Terrain
            local ext = terrain.MaxExtents
            local size = ext.Max - ext.Min
            if size.X > 4 or size.Y > 4 or size.Z > 4 then _hasTerrain = true end
        end)
        _terrainChunks   = {}
        _terrainChunkSet = {}
        _terrainCached   = false
        _terrainChunkN   = 0
        _terrainActive   = false
        if _hasTerrain then
            _showTrnHUD()
            _startTerrainMonitor()
            _startTerrainCapture()
            _setLoadStatus("[TRN] TERRAIN READY", "Walk around to capture terrain.\nRadius: "..CAPTURE_RADIUS.." studs")
        else
            _setLoadStatus("[TRN] NO TERRAIN", "No terrain detected in this game.")
        end

        -- Fast status monitor: 0.1s tick, no table iteration
        while LA_ACTIVE do
            task.wait(0.1)
            if not LA_ACTIVE then break end
            local cloned = 0
            local pending = 0
            for _, data in pairs(cached) do
                if type(data) == "table" then pending += 1
                elseif type(data) ~= "boolean" then cloned += 1 end
            end
            _setLoadStatus("[DONE] LOAD ALL ACTIVE",
                "[PKG] Recorded : ".._cachedCount.."\n"..
                "[CLN] Cloned   : "..cloned.."\n"..
                "[WLD] Pending  : "..pending.."\n"..
                "[TRN] Terrain  : "..(_hasTerrain and (_terrainChunkN.." chunks") or "OFF"))
        end
    end)
end

local function _laStop()
    if not LA_ACTIVE then return end
    LA_ACTIVE       = false
    _terrainActive  = false
    _terrainCapture = false
    _hideTrnHUD()
    if _laAddConn then
        pcall(function() _laAddConn:Disconnect() end)
        _laAddConn = nil
    end
    local cleared = 0
    for _, data in pairs(cached) do
        -- data is clone instance (lazy clone was triggered)
        if type(data) ~= "boolean" and type(data) ~= "table" and data then
            pcall(function()
                if data.Parent then data:Destroy() end
                cleared += 1
            end)
        end
    end
    cached         = {}
    _cachedCount   = 0
    _laOrigParents = {}
    _setLoadStatus("[ ] LOAD ALL OFF",
        "Stopped.\n[DEL] "..cleared.." clones removed.")
    XNotify({ Title="Load All", Content="Stopped. "..cleared.." clones removed.", Duration=3 })
end

local function _laClearCache()
    _laStop()
    local folderCleared = 0
    pcall(function()
        for _, ch in ipairs(cacheFolder:GetChildren()) do
            pcall(function() ch:Destroy() end)
            folderCleared += 1
        end
    end)
    _setLoadStatus("[ ] CACHE CLEARED",
        "[DEL] "..folderCleared.." items removed.\n[ ] Ready to Start lagi")
    XNotify({ Title="[X] Load All", Content="Cache cleared. "..folderCleared.." items removed.", Duration=3 })
end

-- Stub so doCopy does not error if _lpActive is still referenced
local function _laStartLP() XNotify({Title="Info", Content="Parts Mode merged into Load All.\nUse Start Load All instead.", Duration=3}) end
local function _laStopLP()  end
local _lpStatusParagraph = nil


local _flyKeys = { W=false, A=false, S=false, D=false, UP=false, DOWN=false }
local _flyControlGui = nil
local function _destroyFlyControls()
    if _flyControlGui then
        pcall(function() _flyControlGui:Destroy() end)
        _flyControlGui = nil
    end
    for k in pairs(_flyKeys) do _flyKeys[k] = false end
end
local function _createFlyControls()
    _destroyFlyControls()
    local pg = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
    local sg = Instance.new("ScreenGui")
    sg.Name            = "XinnzFlyControls"
    sg.ResetOnSpawn    = false
    sg.DisplayOrder    = 200
    sg.IgnoreGuiInset  = true
    sg.Parent          = pg
    _flyControlGui     = sg
    local function makeBtn(parent, label, x, y, w, h, key)
        -- TextButton handles mouse AND touch reliably (Frame needs Active=true)
        local f                   = Instance.new("TextButton")
        f.Size                    = UDim2.fromOffset(w, h)
        f.Position                = UDim2.fromOffset(x, y)
        f.BackgroundColor3        = Color3.fromRGB(20, 20, 30)
        f.BackgroundTransparency  = 0.35
        f.BorderSizePixel         = 0
        f.AutoButtonColor         = false
        f.Text                    = label
        f.TextColor3              = Color3.new(1, 1, 1)
        f.Font                    = Enum.Font.GothamBold
        f.TextSize                = 16
        f.TextScaled              = false
        f.ZIndex                  = 10
        f.Parent                  = parent
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
        local stroke              = Instance.new("UIStroke", f)
        stroke.Color              = Color3.fromRGB(110, 70, 220)
        stroke.Thickness          = 1.5
        local function pressDown()
            _flyKeys[key]            = true
            f.BackgroundColor3       = Color3.fromRGB(100, 60, 220)
            f.BackgroundTransparency = 0.1
        end
        local function pressUp()
            _flyKeys[key]            = false
            f.BackgroundColor3       = Color3.fromRGB(20, 20, 30)
            f.BackgroundTransparency = 0.35
        end
        -- MouseButton1 (PC click)
        f.MouseButton1Down:Connect(pressDown)
        f.MouseButton1Up:Connect(pressUp)
        f.MouseLeave:Connect(pressUp)
        -- Touch (mobile)
        f.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Touch then pressDown() end
        end)
        f.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.Touch then pressUp() end
        end)
        return f
    end
    local BS  = 62
    local GAP = 6
    local dpad = Instance.new("Frame")
    dpad.Size                   = UDim2.fromOffset(BS*3 + GAP*2, BS*3 + GAP*2)
    dpad.AnchorPoint            = Vector2.new(0, 1)
    dpad.Position               = UDim2.new(0, 10, 1, -6)
    dpad.BackgroundTransparency = 1
    dpad.Active                 = true
    dpad.ZIndex                 = 9
    dpad.Parent                 = sg
    local midX = BS + GAP
    makeBtn(dpad, "▲\nW",   midX,    0,    BS, BS, "W")
    makeBtn(dpad, "◀\nA",   0,       midX, BS, BS, "A")
    makeBtn(dpad, "▼\nS",   midX,    midX, BS, BS, "S")
    makeBtn(dpad, ">\nD",   midX*2,  midX, BS, BS, "D")
    local ud = Instance.new("Frame")
    ud.Size                   = UDim2.fromOffset(BS, BS*2 + GAP)
    ud.AnchorPoint            = Vector2.new(1, 0.5)
    ud.Position               = UDim2.new(1, -10, 0.65, 0)
    ud.BackgroundTransparency = 1
    ud.Active                 = true
    ud.ZIndex                 = 9
    ud.Parent                 = sg
    makeBtn(ud, "⬆\nUP", 0, 0,        BS, BS, "UP")
    makeBtn(ud, "⬇\nDN", 0, BS + GAP, BS, BS, "DOWN")
    local hint = Instance.new("TextLabel", sg)
    hint.Size                   = UDim2.fromOffset(200, 16)
    hint.AnchorPoint            = Vector2.new(0, 1)
    hint.Position               = UDim2.new(0, 10, 1, -(BS*3 + GAP*2 + 2))
    hint.BackgroundTransparency = 1
    hint.Text                   = "[UP] WASD+Q/E active"
    hint.TextColor3             = Color3.fromRGB(180, 150, 255)
    hint.Font                   = Enum.Font.Gotham
    hint.TextSize               = 9
    hint.TextXAlignment         = Enum.TextXAlignment.Left
end
local function _makeBV(parent)
    local bv        = Instance.new("BodyVelocity")
    bv.Velocity     = Vector3.new(0, 0, 0)
    -- Slightly randomized MaxForce each spawn to avoid fingerprinting
    local f = 1e5 + math.random(-500, 500)
    bv.MaxForce     = Vector3.new(f, f, f)
    bv.P            = 9e4 + math.random(-100, 100)
    bv.Parent       = parent
    return bv
end
local function _makeBG(parent, cf)
    local bg        = Instance.new("BodyGyro")
    bg.MaxTorque    = Vector3.new(4e5, 4e5, 4e5)
    bg.P            = 2e4
    bg.D            = 100
    bg.CFrame       = cf or CFrame.new()
    bg.Parent       = parent
    return bg
end
local function _flyStart()
    if _flyActive then return end
    _flyActive = true

    local RS  = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")

    local char = LocalPlayer.Character
    if not char then _flyActive = false return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then _flyActive = false return end

    hum.PlatformStand = true

    local bv = _makeBV(hrp)
    local bg = _makeBG(hrp, hrp.CFrame)

    -- Hide BodyVelocity with a random name to avoid name-based detection
    local fakeNames = {"Wind","Force","Mover","Push","Drift","Glide","Float"}
    pcall(function() bv.Name = fakeNames[math.random(#fakeNames)] end)
    pcall(function() bg.Name = fakeNames[math.random(#fakeNames)] end)

    _createFlyControls()

    -- Rotate bv/bg name every few seconds
    local _nameTimer = 0

    -- Velocity smoothing so movement does not look like teleport/instant
    local _targetVel = Vector3.new(0,0,0)
    local _smoothVel = Vector3.new(0,0,0)
    local SMOOTH = 0.18  -- smaller = smoother

    _flyConn = RS.Stepped:Connect(function(_, dt)
        if not _flyActive then return end
        if not hrp or not hrp.Parent then
            _flyActive = false
            return
        end

        hum.PlatformStand = true

        -- Rotate name every ~3 seconds
        _nameTimer = _nameTimer + dt
        if _nameTimer > 3 then
            _nameTimer = 0
            pcall(function() bv.Name = fakeNames[math.random(#fakeNames)] end)
            pcall(function() bg.Name = fakeNames[math.random(#fakeNames)] end)
        end

        -- Re-create if destroyed by anti-cheat
        if not bv or not bv.Parent then
            bv = _makeBV(hrp)
            pcall(function() bv.Name = fakeNames[math.random(#fakeNames)] end)
        end
        if not bg or not bg.Parent then
            bg = _makeBG(hrp, hrp.CFrame)
            pcall(function() bg.Name = fakeNames[math.random(#fakeNames)] end)
        end

        local cam = workspace.CurrentCamera
        local cf  = cam.CFrame
        local dir = Vector3.new(0, 0, 0)

        if UIS:IsKeyDown(Enum.KeyCode.W) or _flyKeys.W then dir = dir + cf.LookVector  end
        if UIS:IsKeyDown(Enum.KeyCode.S) or _flyKeys.S then dir = dir - cf.LookVector  end
        if UIS:IsKeyDown(Enum.KeyCode.A) or _flyKeys.A then dir = dir - cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) or _flyKeys.D then dir = dir + cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.E) or UIS:IsKeyDown(Enum.KeyCode.Space) or _flyKeys.UP then
            dir = dir + Vector3.new(0, 1, 0)
        end
        if UIS:IsKeyDown(Enum.KeyCode.Q) or _flyKeys.DOWN then
            dir = dir + Vector3.new(0, -1, 0)
        end

        -- Target velocity
        if dir.Magnitude > 0 then
            _targetVel = dir.Unit * _flySpeed
        else
            _targetVel = Vector3.new(0, 0, 0)
        end

        -- Smooth interpolation so velocity doesn't spike suddenly
        _smoothVel = _smoothVel:Lerp(_targetVel, math.min(SMOOTH + dt * 2, 1))
        bv.Velocity = _smoothVel

        -- Small velocity noise so movement does not look perfect/robotic
        local noise = Vector3.new(
            math.random(-10,10) * 0.001,
            math.random(-10,10) * 0.001,
            math.random(-10,10) * 0.001
        )
        bv.Velocity = bv.Velocity + noise

        local flat = Vector3.new(cf.LookVector.X, 0, cf.LookVector.Z)
        if flat.Magnitude > 0.01 then
            bg.CFrame = CFrame.new(hrp.Position, hrp.Position + flat)
        end
    end)

end
local function _flyStop()
    _flyActive = false
    _destroyFlyControls()
    if _flyConn then _flyConn:Disconnect() _flyConn = nil end
    pcall(function()
        local char = LocalPlayer.Character
        if not char then return end
        local hrp  = char:FindFirstChild("HumanoidRootPart")
        local hum  = char:FindFirstChildOfClass("Humanoid")
        if hrp then
            for _, v in ipairs(hrp:GetChildren()) do
                if v:IsA("BodyVelocity") or v:IsA("BodyGyro")
                or v:IsA("BodyForce")    or v:IsA("LinearVelocity")
                or v:IsA("AlignOrientation") then
                    pcall(function() v:Destroy() end)
                end
            end
        end
        if hum then hum.PlatformStand = false end
    end)
end
local function _ncStart()
    if _ncActive then return end
    _ncActive = true

    local RS  = game:GetService("RunService")
    local UIS = game:GetService("UserInputService")

    local char = LocalPlayer.Character
    if not char then _ncActive = false return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then _ncActive = false return end

    hum.PlatformStand = true

    local bv = _makeBV(hrp)

    _createFlyControls()

    -- Cache parts list once, update every 2 seconds (not every frame)
    local _ncParts = {}
    local function _refreshNcParts()
        _ncParts = {}
        pcall(function()
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then _ncParts[#_ncParts+1] = p end
            end
        end)
    end
    _refreshNcParts()
    local _ncRefreshTick = 0

    _ncConn = RS.Stepped:Connect(function()
        if not _ncActive then return end
        if not hrp or not hrp.Parent then
            _ncActive = false
            return
        end

        hum.PlatformStand = true

        -- Re-create if destroyed
        if not bv or not bv.Parent then bv = _makeBV(hrp) end

        -- Refresh parts list every 2 seconds, not every frame
        local now = tick()
        if now - _ncRefreshTick > 2 then
            _refreshNcParts()
            _ncRefreshTick = now
        end

        -- Noclip: disable collision on cached parts list
        for _, p in ipairs(_ncParts) do
            if p and p.Parent then p.CanCollide = false end
        end

        local cam = workspace.CurrentCamera
        local cf  = cam.CFrame
        local dir = Vector3.new(0, 0, 0)

        if UIS:IsKeyDown(Enum.KeyCode.W) or _flyKeys.W then dir = dir + cf.LookVector  end
        if UIS:IsKeyDown(Enum.KeyCode.S) or _flyKeys.S then dir = dir - cf.LookVector  end
        if UIS:IsKeyDown(Enum.KeyCode.A) or _flyKeys.A then dir = dir - cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) or _flyKeys.D then dir = dir + cf.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.E) or UIS:IsKeyDown(Enum.KeyCode.Space) or _flyKeys.UP then
            dir = dir + Vector3.new(0, 1, 0)
        end
        if UIS:IsKeyDown(Enum.KeyCode.Q) or _flyKeys.DOWN then
            dir = dir + Vector3.new(0, -1, 0)
        end

        if dir.Magnitude > 0 then
            bv.Velocity = dir.Unit * _ncSpeed
        else
            bv.Velocity = Vector3.new(0, 0, 0)
        end
    end)
end
local function _ncStop()
    _ncActive = false
    _destroyFlyControls()
    if _ncConn then _ncConn:Disconnect() _ncConn = nil end
    pcall(function()
        local char = LocalPlayer.Character
        if not char then return end
        local hrp  = char:FindFirstChild("HumanoidRootPart")
        local hum  = char:FindFirstChildOfClass("Humanoid")
        if hrp then
            for _, v in ipairs(hrp:GetChildren()) do
                if v:IsA("BodyVelocity") or v:IsA("BodyGyro")
                or v:IsA("BodyForce")    or v:IsA("LinearVelocity") then
                    pcall(function() v:Destroy() end)
                end
            end
        end
        if hum then hum.PlatformStand = false end
        -- Restore collision on all parts
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                p.CanCollide = true
            end
        end
    end)
end
-- ── Shiny decompiler: POST bytecode → get source (with constants) ────────
-- Shiny server must be running locally. See: github.com/ActualMasterOogway/shiny
-- Android emulator: http://10.0.2.2:3000  |  PC: http://localhost:3000
local function _shinyDecompile(scriptInst, url)
    if not getscriptbytecode or not request then return nil end
    local bytecode = nil
    pcall(function() bytecode = getscriptbytecode(scriptInst) end)
    if not bytecode or bytecode == "" then return nil end
    local encoded = nil
    pcall(function()
        -- Try multiple base64 encoders (executor-specific → universal fallback)
        if crypt and crypt.base64encode then
            encoded = crypt.base64encode(bytecode)
        elseif base64encode then
            encoded = base64encode(bytecode)
        elseif base64 and base64.encode then
            encoded = base64.encode(bytecode)
        else
            -- Universal fallback: HttpService is available on ALL executors
            encoded = game:GetService("HttpService"):ConvertToBase64(bytecode)
        end
    end)
    if not encoded then return nil end
    local src = nil
    pcall(function()
        local resp = request({ Url = url.."/luau/decompile", Method = "POST", Body = encoded })
        if resp and resp.StatusCode == 200 and resp.Body ~= "" then src = resp.Body end
    end)
    return src
end

-- Auto-detect reachable Shiny URL (PC: localhost, Android: 10.0.2.2, or custom)
-- Cached per session; reset when URL is changed in Settings.
local _shinyAvailable = nil
local _shinyURL       = nil   -- the URL that actually responded

local function _isShinyUp()
    if _shinyAvailable ~= nil then return _shinyAvailable end
    if not request then _shinyAvailable = false return false end

    -- Try in order: user-set URL → localhost (PC) → 10.0.2.2 (Android)
    local candidates = {}
    if CFG.ShinyURL and CFG.ShinyURL ~= "" then
        candidates[#candidates+1] = CFG.ShinyURL
    end
    -- Always try both fallbacks in case user hasn't set a URL
    candidates[#candidates+1] = "http://localhost:3000"
    candidates[#candidates+1] = "http://10.0.2.2:3000"

    for _, url in ipairs(candidates) do
        local ok = pcall(function()
            local r = request({ Url = url.."/", Method = "GET" })
            if not r or (r.StatusCode ~= 200 and r.StatusCode ~= 404 and r.StatusCode ~= 405) then
                error("unreachable")
            end
        end)
        if ok then
            _shinyAvailable = true
            _shinyURL       = url
            return true
        end
    end

    _shinyAvailable = false
    return false
end

-- ── Shared decompile-inject helpers ──────────────────────────────────────
-- Priority: Shiny (best, needs server) → decompile({constants=true}) → decompile()
local function _injectDecompiledSources()
    local injected = {}
    local useShiny = _isShinyUp()
    if not useShiny and not decompile then return injected end

    local function _tryDecompile(s)
        -- 1. Shiny — most accurate, preserves all constants
        if useShiny and _shinyURL then
            local src = _shinyDecompile(s, _shinyURL)
            if src and src ~= "" then return src end
        end
        -- 2. executor decompile with constants option
        if decompile then
            local src = nil
            pcall(function() src = decompile(s, {constants = true}) end)
            if src and src ~= "" then return src end
            -- 3. plain executor decompile (last resort)
            pcall(function() src = decompile(s) end)
            if src and src ~= "" then return src end
        end
        return nil
    end

    pcall(function()
        for _, s in ipairs(game:GetDescendants()) do
            if s:IsA("LocalScript") or s:IsA("Script") or s:IsA("ModuleScript") then
                local src = _tryDecompile(s)
                if src then
                    local ok, orig = pcall(function() return s.Source end)
                    if ok then
                        injected[s] = orig
                        pcall(function() s.Source = src end)
                    end
                end
            end
        end
    end)
    return injected
end

local function _restoreDecompiledSources(injected)
    if not injected then return end
    for s, orig in pairs(injected) do
        pcall(function() s.Source = orig end)
    end
end

Tabs.Main:AddSection({ Title = "Copy Options" })
Tabs.Main:AddButton({ Title = "[=] Copy Without Script", Callback = function()
    if isCopying then XNotify({ Title="Busy", Content="Already copying, please wait.", Duration=3, Color=Color3.fromRGB(220,150,40) }) return end
    isCopying = true
    local _done = false
    showFeatureModal("[=] Copy Without Script", "☰", "Initializing...", function() _done = true end)
    task.spawn(function()
        -- Animate progress bar
        local _prog = 0
        task.spawn(function()
            while not _done do
                _prog = math.min(_prog + 0.008, 0.9)
                pcall(updateFeatureModal, "Saving game without scripts...\nPlease wait.", _prog)
                task.wait(0.05)
            end
        end)
        local ok, err = pcall(function()
            local Params = {
                RepoURL = "https://raw.githubusercontent.com/luau/UniversalSynSaveInstance/main/",
                SSI     = "saveinstance",
            }
            local synsaveinstance = loadstring(game:HttpGet(Params.RepoURL .. Params.SSI .. ".luau", true), Params.SSI)()
            local folder = CFG.SaveFolder
            local fname  = applyTemplate(CFG.FilenameTemplate):gsub("%.[a-zA-Z]+$", "")
            pcall(function() if not isfolder(folder) then makefolder(folder) end end)
            synsaveinstance({ FilePath = folder .. "/" .. fname, Decompile = false, SafeMode = false })
        end)
        _done = true
        pcall(updateFeatureModal, ok and "[DONE] Saved!" or "[X] Failed!", ok and 1.0 or 0)
        task.wait(0.5)
        closeFeatureModal()
        -- Properly restore character controls & camera after saveinstance
        task.wait(0.2)
        pcall(function()
            -- Re-enable character controls via PlayerModule
            local PlayerModule = require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule"))
            local controls = PlayerModule:GetControls()
            controls:Enable()
        end)
        pcall(function()
            -- Reset camera subject and type
            local cam = workspace.CurrentCamera
            local char = LocalPlayer and LocalPlayer.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            if cam then
                cam.CameraType    = Enum.CameraType.Custom
                cam.CameraSubject = hum or cam.CameraSubject
            end
        end)
        pcall(function()
            -- Unstick humanoid state
            local char = LocalPlayer and LocalPlayer.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            local hrp  = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.AssemblyLinearVelocity  = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end
            if hum then hum:ChangeState(Enum.HumanoidStateType.Running) end
        end)
        pcall(function()
            -- Release any stuck mouse lock
            game:GetService("UserInputService").MouseBehavior = Enum.MouseBehavior.Default
        end)
        if ok then
            XNotify({ Title="[DONE] Copy", Content="Saved without scripts!", Duration=4, Color=Color3.fromRGB(40,200,100) })
        else
            XNotify({ Title="[X] Copy Failed", Content=tostring(err):sub(1,120), Duration=5, Color=Color3.fromRGB(220,60,70) })
        end
        isCopying = false
    end)
end })
Tabs.Main:AddButton({ Title = "[=] Copy With Script", Callback = function()
    if isCopying then XNotify({ Title="Busy", Content="Already copying, please wait.", Duration=3, Color=Color3.fromRGB(220,150,40) }) return end
    isCopying = true
    local _done = false
    showFeatureModal("[=] Copy With Script", "☰", "Initializing...", function() _done = true end)
    task.spawn(function()
        local _prog = 0
        task.spawn(function()
            while not _done do
                _prog = math.min(_prog + 0.006, 0.9)
                pcall(updateFeatureModal, "Saving game with scripts (decompiling)...\nPlease wait.", _prog)
                task.wait(0.05)
            end
        end)
        local ok, err = pcall(function()
            local Params = {
                RepoURL = "https://raw.githubusercontent.com/luau/UniversalSynSaveInstance/main/",
                SSI     = "saveinstance",
            }
            local synsaveinstance = loadstring(game:HttpGet(Params.RepoURL .. Params.SSI .. ".luau", true), Params.SSI)()
            local folder = CFG.SaveFolder
            local fname  = applyTemplate(CFG.FilenameTemplate):gsub("%.[a-zA-Z]+$", "")
            pcall(function() if not isfolder(folder) then makefolder(folder) end end)
            -- Inject decompiled sources (constants) before save
            local _injected = _injectDecompiledSources()
            local _saveOk, _saveErr = pcall(function()
                synsaveinstance({ FilePath = folder .. "/" .. fname, Decompile = true, SafeMode = false })
            end)
            -- Always restore sources, even if save failed
            _restoreDecompiledSources(_injected)
            if not _saveOk then error(_saveErr) end
        end)
        _done = true
        pcall(updateFeatureModal, ok and "[DONE] Saved!" or "[X] Failed!", ok and 1.0 or 0)
        task.wait(0.5)
        closeFeatureModal()
        -- Properly restore character controls & camera after saveinstance
        task.wait(0.2)
        pcall(function()
            local PlayerModule = require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule"))
            local controls = PlayerModule:GetControls()
            controls:Enable()
        end)
        pcall(function()
            local cam  = workspace.CurrentCamera
            local char = LocalPlayer and LocalPlayer.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            if cam then
                cam.CameraType    = Enum.CameraType.Custom
                cam.CameraSubject = hum or cam.CameraSubject
            end
        end)
        pcall(function()
            local char = LocalPlayer and LocalPlayer.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            local hrp  = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.AssemblyLinearVelocity  = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
            end
            if hum then hum:ChangeState(Enum.HumanoidStateType.Running) end
        end)
        pcall(function()
            game:GetService("UserInputService").MouseBehavior = Enum.MouseBehavior.Default
        end)
        if ok then
            XNotify({ Title="[DONE] Copy", Content="Saved with scripts!", Duration=4, Color=Color3.fromRGB(40,200,100) })
        else
            XNotify({ Title="[X] Copy Failed", Content=tostring(err):sub(1,120), Duration=5, Color=Color3.fromRGB(220,60,70) })
        end
        isCopying = false
    end)
end })


Tabs.Main:AddSection({ Title = "Copy + Terrain" })
Tabs.Main:AddButton({ Title = "[T] Copy + Terrain (No Script)", Callback = function()
    if isCopying then XNotify({ Title="Busy", Content="Already copying, please wait.", Duration=3, Color=Color3.fromRGB(220,150,40) }) return end
    isCopying = true
    local _ctS, _ctP, _ctD = "Starting...", 0, false
    if _terrainCached then task.spawn(_restoreTerrainNow) end
    showFeatureModal("[T] Copy + Terrain", "☰", "Starting...", function() _ctD=true end)
    task.spawn(function()
        local sc=0
        while not _ctD do
            if sc<_ctP then sc=math.min(sc+0.015,_ctP) end
            pcall(updateFeatureModal,("[T] Terrain • No Script\n\n▶ "..tostring(_ctS).."\n\n"..
                string.format("[%s%s]  %d%%",string.rep("█",math.floor(sc*20)),string.rep("░",20-math.floor(sc*20)),math.floor(sc*100))),sc)
            task.wait(0.05)
        end
    end)
    task.spawn(function()
        _ctS,_ctP="Loading Terrain SSI...",0.08
        local fn=_loadTerrainSSI() if not fn then fn=_detectSaveInstance() end
        if not fn then
            _ctS,_ctP,_ctD="[X] SSI failed!",0,true task.wait(0.4) closeFeatureModal() isCopying=false
            XNotify({ Title="[X] Copy+Terrain", Content="Failed to load Terrain SSI.", Duration=5, Color=Color3.fromRGB(220,60,70) }) return
        end
        _ctS,_ctP="Preparing file...",0.18
        local folder=CFG.SaveFolder local fname=applyTemplate(CFG.FilenameTemplate)
        local fullPath=folder.."/"..fname:gsub("%.[a-zA-Z]+$","")
        pcall(function() if not isfolder(folder) then makefolder(folder) end end)
        _ctS,_ctP="Freezing Load All...",0.22
        local _wLA=LA_ACTIVE local _wLP=_lpActive
        if LA_ACTIVE then LA_ACTIVE=false end if _lpActive then _lpActive=false end task.wait(0.05)
        _ctS,_ctP="Saving terrain (No Script)...",0.35
        local _f1=tostring(CFG.OutputFormat or "RBXLX"):upper()
        local opts={FilePath=fullPath,FileType=({RBXLX="rbxlx",RBXL="rbxl",RBXM="rbxm",RBXMX="rbxmx"})[_f1] or "rbxlx",
            Binary=(_f1=="RBXL" or _f1=="RBXM"),Decompile=false,DecompileIgnoreErrors=true,
            SaveTerrain=true,SavePlayers=not CFG.IgnorePlayers,NilInstances=true,IgnoreDefaultProps=true,SafeMode=false,IsSafe=false,safe=false}
        local function _stCall(f,o)
            local _o=task.spawn local _ok,_er
            pcall(function() rawset(task,"spawn",function(f2,...) local a={...} _o(function() pcall(f2,table.unpack(a)) end) end) end)
            _ok,_er=pcall(f,o) pcall(function() rawset(task,"spawn",_o) end) return _ok,_er
        end
        local ok,err=_stCall(fn,opts) if not ok then opts.FilePath=nil ok,err=_stCall(fn,opts) end
        if ok then
            _ctS,_ctP="Post-processing...",0.90
            if CFG.PreciseCollision then pcall(function() _postProcessPrecise(fullPath .. _getExt()) end) end
            _ctS,_ctP,_ctD="[DONE] Saved!",1.0,true task.wait(0.4) closeFeatureModal()
            XNotify({ Title="[DONE] Copy+Terrain", Content="Saved with terrain!\n"..fname, Duration=4, Color=Color3.fromRGB(40,200,100) })
        else
            _ctS,_ctP,_ctD="[X] Failed!",0,true task.wait(0.4) closeFeatureModal()
            XNotify({ Title="[X] Copy+Terrain", Content=tostring(err):sub(1,100), Duration=5, Color=Color3.fromRGB(220,60,70) })
        end
        pcall(function() if _wLA then LA_ACTIVE=true end if _wLP then _lpActive=true end end)
        isCopying=false
    end)
end })

Tabs.Main:AddButton({ Title = "[T] Copy + Terrain (With Script)", Callback = function()
    if isCopying then XNotify({ Title="Busy", Content="Already copying, please wait.", Duration=3, Color=Color3.fromRGB(220,150,40) }) return end
    isCopying = true
    local _ctS2, _ctP2, _ctD2 = "Starting...", 0, false
    if _terrainCached then task.spawn(_restoreTerrainNow) end
    showFeatureModal("[T] Copy + Terrain + Script", "☰", "Starting...", function() _ctD2=true end)
    task.spawn(function()
        local sc=0
        while not _ctD2 do
            if sc<_ctP2 then sc=math.min(sc+0.015,_ctP2) end
            pcall(updateFeatureModal,("[T] Terrain • With Script\n\n▶ "..tostring(_ctS2).."\n\n"..
                string.format("[%s%s]  %d%%",string.rep("█",math.floor(sc*20)),string.rep("░",20-math.floor(sc*20)),math.floor(sc*100))),sc)
            task.wait(0.05)
        end
    end)
    task.spawn(function()
        _ctS2,_ctP2="Loading Terrain SSI...",0.08
        local fn=_loadTerrainSSI() if not fn then fn=_detectSaveInstance() end
        if not fn then
            _ctS2,_ctP2,_ctD2="[X] SSI failed!",0,true task.wait(0.4) closeFeatureModal() isCopying=false
            XNotify({ Title="[X] Copy+Terrain", Content="Failed to load Terrain SSI.", Duration=5, Color=Color3.fromRGB(220,60,70) }) return
        end
        _ctS2,_ctP2="Preparing file...",0.18
        local folder=CFG.SaveFolder local fname=applyTemplate(CFG.FilenameTemplate)
        local fullPath=folder.."/"..fname:gsub("%.[a-zA-Z]+$","")
        pcall(function() if not isfolder(folder) then makefolder(folder) end end)
        _ctS2,_ctP2="Freezing Load All...",0.22
        local _wLA2=LA_ACTIVE local _wLP2=_lpActive
        if LA_ACTIVE then LA_ACTIVE=false end if _lpActive then _lpActive=false end task.wait(0.05)
        _ctS2,_ctP2="Decompiling scripts (constants)...",0.30
        local _injected2 = _injectDecompiledSources()
        _ctS2,_ctP2="Saving terrain + scripts...",0.35
        local _f2=tostring(CFG.OutputFormat or "RBXLX"):upper()
        local opts={FilePath=fullPath,FileType=({RBXLX="rbxlx",RBXL="rbxl",RBXM="rbxm",RBXMX="rbxmx"})[_f2] or "rbxlx",
            Binary=(_f2=="RBXL" or _f2=="RBXM"),Decompile=true,DecompileIgnoreErrors=true,DecompileTimeout=10,
            SaveTerrain=true,SavePlayers=not CFG.IgnorePlayers,NilInstances=true,IgnoreDefaultProps=true,SafeMode=false,IsSafe=false,safe=false}
        local function _stCall2(f,o)
            local _o=task.spawn local _ok,_er
            pcall(function() rawset(task,"spawn",function(f2,...) local a={...} _o(function() pcall(f2,table.unpack(a)) end) end) end)
            _ok,_er=pcall(f,o) pcall(function() rawset(task,"spawn",_o) end) return _ok,_er
        end
        local ok,err=_stCall2(fn,opts) if not ok then opts.FilePath=nil ok,err=_stCall2(fn,opts) end
        -- Always restore sources after save attempt
        _restoreDecompiledSources(_injected2)
        if ok then
            _ctS2,_ctP2="Post-processing...",0.90
            if CFG.PreciseCollision then pcall(function() _postProcessPrecise(fullPath .. _getExt()) end) end
            _ctS2,_ctP2,_ctD2="[DONE] Saved!",1.0,true task.wait(0.4) closeFeatureModal()
            XNotify({ Title="[DONE] Copy+Terrain", Content="Saved with terrain + scripts!\n"..fname, Duration=4, Color=Color3.fromRGB(40,200,100) })
        else
            _ctS2,_ctP2,_ctD2="[X] Failed!",0,true task.wait(0.4) closeFeatureModal()
            XNotify({ Title="[X] Copy+Terrain", Content=tostring(err):sub(1,100), Duration=5, Color=Color3.fromRGB(220,60,70) })
        end
        pcall(function() if _wLA2 then LA_ACTIVE=true end if _wLP2 then _lpActive=true end end)
        isCopying=false
    end)
end })

Tabs.Main:AddButton({ Title = "▦ View Statistics", Callback = function()
    local s = loadStats()
    XShowModal({ Title="Copy Statistics", Icon="▦",
        Content=string.format("[DONE] Success: %d\n[X] Failed: %d\n▼ Total size: %s", s.success or 0, s.fail or 0, fmtBytes(s.totalBytes or 0)),
        Progress=1 })
    do local _autoCloseToken = _modalToken; task.delay(4, function() if _modalToken == _autoCloseToken then XCloseModal() end end) end
end })
Tabs.Main:AddSection({ Title = "Settings" })
Tabs.Main:AddToggle("IgnorePlayers", { Title = "Ignore Players", Default = CFG.IgnorePlayers, Callback = function(v) CFG.IgnorePlayers = v saveCFG() end })
Tabs.Main:AddToggle("AutoOrganize",  { Title = "Auto-Organize File", Default = CFG.AutoOrganize, Callback = function(v) CFG.AutoOrganize = v saveCFG() end })
Tabs.Main:AddToggle("DupCheck",      { Title = "Duplicate Check", Default = CFG.DupCheck, Callback = function(v) CFG.DupCheck = v saveCFG() end })
Tabs.Main:AddSlider("RetryAttempts", { Title = "Retry Attempts", Default = CFG.RetryAttempts, Min = 1, Max = 5, Rounding = 1, Callback = function(v) CFG.RetryAttempts = v saveCFG() end })
do
    local function _setFormat(v) CFG.OutputFormat = v saveCFG() XNotify({Title="Format", Content="Output: "..v, Duration=2}) end
    Tabs.Main:AddButton({ Title = "Format: RBXLX", Callback = function() _setFormat("RBXLX") end })
    Tabs.Main:AddButton({ Title = "Format: RBXL",  Callback = function() _setFormat("RBXL")  end })
    Tabs.Main:AddButton({ Title = "Format: RBXM",  Callback = function() _setFormat("RBXM")  end })
    Tabs.Main:AddButton({ Title = "Format: RBXMX", Callback = function() _setFormat("RBXMX") end })
end

Tabs.Main:AddToggle("PreciseCollision", { Title = " Post-Process CollisionFidelity (RBXLX / RBXMX only)", Default = true,
    Callback = function(v)
        CFG.PreciseCollision = v
        saveCFG()
        local isXml = (CFG.OutputFormat == "RBXLX" or CFG.OutputFormat == "RBXMX")
        local suffix = (v and not isXml) and "\n[!] Current format '"..tostring(CFG.OutputFormat).."' is binary — switch to RBXLX!" or ""
        XNotify({
            Title   = " CollisionFidelity",
            Content = v
                and ("ON — Will set to: " .. tostring(CFG.CollisionFidelityMode) .. suffix)
                or  "OFF — CollisionFidelity unchanged",
            Duration = 4,
        })
    end
})
do
    local function _setCollision(v)
        CFG.CollisionFidelityMode = v saveCFG()
        local isXml = (CFG.OutputFormat == "RBXLX" or CFG.OutputFormat == "RBXMX")
        local suffix = isXml and "" or "\n[!] Switch to RBXLX/RBXMX to apply"
        XNotify({ Title=" Collision Mode", Content="Set to: "..v.." ("..((_FIDELITY_MAP[v] or "?"))..")\nApplied on next copy."..suffix, Duration=4 })
    end
    Tabs.Main:AddButton({ Title = "Collision: PreciseConvexDecomposition", Callback = function() _setCollision("PreciseConvexDecomposition") end })
    Tabs.Main:AddButton({ Title = "Collision: Default",                    Callback = function() _setCollision("Default")                    end })
    Tabs.Main:AddButton({ Title = "Collision: Hull",                       Callback = function() _setCollision("Hull")                       end })
    Tabs.Main:AddButton({ Title = "Collision: Box",                        Callback = function() _setCollision("Box")                        end })
    Tabs.Main:AddButton({ Title = "Collision: Disabled",                   Callback = function() _setCollision("Disabled")                   end })
end
Tabs.LoadAll:AddSection({ Title = "Control" })
Tabs.LoadAll:AddButton({ Title = "> Start Load All", Callback = function()
    if LA_ACTIVE then
        XNotify({ Title="Load All", Content="Already active!\nStop it first before restarting.", Duration=3 })
        return
    end
    _laStart()
end })
Tabs.LoadAll:AddButton({ Title = "[] Stop Load All", Callback = function()
    if not LA_ACTIVE then
        XNotify({ Title="Load All", Content="Not active.", Duration=2 })
        return
    end
    _laStop()
end })
Tabs.LoadAll:AddButton({ Title = "[X] Clear Cache", Callback = function()
    Window:Dialog({
        Title   = "Clear Load All Cache",
        Content = "Clear all Load All cache from workspace?",
        Buttons = {
            { Title = "Delete", Callback = function() _laClearCache() end },
            { Title = "Cancel", Callback = function() end }
        }
    })
end })
Tabs.LoadAll:AddButton({ Title = "▦ Load All Status", Callback = function()
    local cachedCount = 0
    local modelCount  = 0
    local partCount   = 0
    local inWorld     = 0
    local cacheChild  = 0
    pcall(function() cacheChild = #cacheFolder:GetChildren() end)
    for orig, clone in pairs(cached) do
        cachedCount += 1
        if type(orig) ~= "boolean" then
            pcall(function()
                if orig:IsA("Model") then modelCount += 1
                elseif orig:IsA("BasePart") then partCount += 1 end
            end)
        end
        if type(clone) ~= "boolean" and clone then
            pcall(function()
                if clone:IsDescendantOf(workspace) then inWorld += 1 end
            end)
        end
    end
    XShowModal({
        Title   = "Load All Status",
        Icon    = "[+]",
        Content = string.format(
            "Status : %s\n[#] Cached  : %d\n   Models: %d\n   Parts : %d\n[WLD] In World: %d\n[=] Cache folder: %d items",
            LA_ACTIVE and "[*] Active" or "[ ] OFF",
            cachedCount, modelCount, partCount, inWorld, cacheChild),
        Progress = 1,
    })
    do local _autoCloseToken = _modalToken; task.delay(5, function() if _modalToken == _autoCloseToken then XCloseModal() end end) end
end })
Tabs.Upload:AddSection({ Title = "Webhook" })
Tabs.Upload:AddToggle("WebhookEnabled", { Title = "Send Link to Webhook", Default = CFG.WebhookEnabled,
    Callback = function(v) CFG.WebhookEnabled = v saveCFG() end })
Tabs.Upload:AddButton({ Title = "[*] Test Webhook", Callback = function()
    if WEBHOOK_URL == "" or WEBHOOK_URL == "PASTE_WEBHOOK_URL_HERE" then
        XNotify({Title="Webhook",Content="Webhook URL not set in script!",Duration=3,Color=Color3.fromRGB(220,60,70)})
        return
    end
    task.spawn(function()
        local HS = game:GetService("HttpService")
        local payload = HS:JSONEncode({
            username = "Xinnz Hub",
            avatar_url = "https://i.pinimg.com/736x/be/3b/1e/be3b1e0db11cd0eaf765dae647d939fd.jpg",
            embeds = {{ title="[DONE] Webhook Test", description="Webhook is connected to Xinnz Hub!", color=3066993 }}
        })
        local ok = false
        pcall(function()
            local fn=nil
            pcall(function() if syn and syn.request then fn=syn.request end end)
            pcall(function() if not fn and http_request then fn=http_request end end)
            pcall(function() if not fn and request then fn=request end end)
            if fn then
                local r = fn({Url=WEBHOOK_URL,Method="POST",Headers={["Content-Type"]="application/json"},Body=payload})
                ok = r and (r.StatusCode == 204 or r.StatusCode == 200)
            end
        end)
        if ok then XNotify({Title="[DONE] Webhook OK",Content="Test message sent!",Duration=4,Color=Color3.fromRGB(40,200,100)})
        else XNotify({Title="[X] Webhook Failed",Content="Check URL or HTTP request.",Duration=4,Color=Color3.fromRGB(220,60,70)}) end
    end)
end })
Tabs.Upload:AddSection({ Title = "Upload" })
Tabs.Upload:AddToggle("AutoUpload", { Title = "Auto Upload after Copy", Default = CFG.AutoUpload,
    Callback = function(v) CFG.AutoUpload = v saveCFG() if v and CFG.OutputFormat=="RBXL" then XNotify({Title="Warning",Content="Switch format to RBXLX for uploading!",Duration=5,Color=Color3.fromRGB(240,180,40)}) end end })
do
    local function _setUpload(v) CFG.UploadService = v saveCFG() XNotify({Title="Upload Service", Content="Selected: "..v, Duration=2}) end
    Tabs.Upload:AddButton({ Title = "Service: catbox.moe",  Callback = function() _setUpload("catbox.moe")  end })
    Tabs.Upload:AddButton({ Title = "Service: litterbox",   Callback = function() _setUpload("litterbox")   end })
    Tabs.Upload:AddButton({ Title = "Service: filebin",     Callback = function() _setUpload("filebin")     end })
end
Tabs.Upload:AddButton({ Title = "[UP] Upload Now", Callback = function() doUploadSync() end })
Tabs.Upload:AddButton({ Title = "→ View Links", Callback = function()
    local lf=DATA.."/saves/links.txt" local content="No links yet."
    if isfile(lf) then local lines={} for line in readfile(lf):gmatch("[^\n]+") do table.insert(lines,line) if #lines>=5 then break end end content=#lines>0 and table.concat(lines,"\n") or "No links yet." end
    XShowModal({Title="Upload Links (last 5)",Icon="→",Content=content,Progress=1}) do local _autoCloseToken = _modalToken; task.delay(8, function() if _modalToken == _autoCloseToken then XCloseModal() end end) end
end })
Tabs.Upload:AddButton({ Title = "[X] Test Upload", Callback = function()
    local tc='<?xml version="1.0"?><roblox version="4"><Item class="Model"><Properties><string name="Name">XinnzTest</string></Properties></Item></roblox>'
    local cancelled=false
    showFeatureModal("Test Upload","[X]","Running test upload...",function() cancelled=true end)
    task.spawn(function()
        updateFeatureModal("Sending test file to catbox.moe...",0.4)
        local tn="xinnz_test_"..tostring(os.time())..".rbxlx"
        local bd="XBound"..tostring(os.time()) local CR="\r\n"
        local body="--"..bd..CR..'Content-Disposition: form-data; name="reqtype"'..CR..CR.."fileupload"..CR.."--"..bd..CR..'Content-Disposition: form-data; name="fileToUpload"; filename="'..tn..'"'..CR.."Content-Type: application/octet-stream"..CR..CR..tc..CR.."--"..bd.."--"..CR
        local ok2,resp=httpReq({Url="https://catbox.moe/user/api.php",Method="POST",Headers={["Content-Type"]="multipart/form-data; boundary="..bd},Body=body})
        local b2=getRespBody(resp) local link=nil
        if ok2 and not isHTMLResp(b2) then link=b2:match("^%s*(https?://[^%s\r\n]+)") end
        if link then updateFeatureModal("[DONE] Test upload successful!\n"..link,1) playSound(1.5) task.wait(2) closeFeatureModal() XNotify({Title="[DONE] Test Upload OK",Content=link,Duration=8,Color=Color3.fromRGB(40,200,100)})
        else updateFeatureModal("[X] Test upload failed.\nMake sure HTTP request is enabled.",0) playSound(0.6) task.wait(2) closeFeatureModal() XNotify({Title="[X] Test Upload Failed",Content="Switch format to RBXLX.",Duration=5,Color=Color3.fromRGB(220,60,70)}) end
    end)
end })
Tabs.Info:AddSection({ Title = "Game Info" })
local gameNameP  = Tabs.Info:AddParagraph({ Title = "GAME NAME",  Content = "Loading..." })
local instancesP = Tabs.Info:AddParagraph({ Title = "INSTANCES",  Content = "Counting..." })
local statsP     = Tabs.Info:AddParagraph({ Title = "STATISTICS", Content = "Loading..." })
local fpsP       = Tabs.Info:AddParagraph({ Title = "FPS",        Content = "Measuring..." })
local pingP      = Tabs.Info:AddParagraph({ Title = "PING",       Content = "Measuring..." })
task.spawn(function()
    while true do
        task.wait(2)
        pcall(function()
            local ping = math.floor(Players.LocalPlayer:GetNetworkPing() * 1000)
            local pingColor = ping < 80 and "[DONE]" or ping < 150 and "[!]" or "[X]"
            pingP:Set({ Content = pingColor .. " " .. ping .. " ms" })
            fpsP:Set({ Content = "FPS monitor removed (performance)" })
        end)
    end
end)
local function refreshInfoTab()
    task.spawn(function()
        local cnt=countInst() local gn=getRealGameName() local s=loadStats()
        task.defer(function()
            pcall(function() gameNameP:Set({ Content = gn }) end)
            pcall(function() instancesP:Set({ Content = tostring(cnt) .. " instances" }) end)
            pcall(function() statsP:Set({ Content = "[DONE] Success: "..tostring(s.success or 0).."\n[X] Failed: "..tostring(s.fail or 0).."\n▼ Total: "..fmtBytes(s.totalBytes or 0) }) end)
        end)
    end)
end
Tabs.Info:AddSection({ Title = "History" })
Tabs.Info:AddButton({ Title = "[R] Refresh Info", Callback = function()
    refreshInfoTab()
    XNotify({ Title = "Info", Content = "Data updated!", Duration = 2 })
end })
Tabs.Info:AddButton({ Title = "[=] Recent History", Callback = function()
    local h = loadHistory()
    if #h == 0 then
        XShowModal({ Title="History", Icon="[=]", Content="No copy history yet.", Progress=1 })
    else
        local e = h[1]
        XShowModal({ Title="Last Copy", Icon="[=]",
            Content=string.format("Game: %s\nMode: %s\nSize: %s\nStatus: %s\nDate: %s",
                e.gameName or "?", e.mode or "?", e.size or "?",
                (e.success and "[DONE] OK") or "[X] FAILED", e.date or "?"), Progress=1 })
    end
    do local _autoCloseToken = _modalToken; task.delay(6, function() if _modalToken == _autoCloseToken then XCloseModal() end end) end
end })
Tabs.Info:AddButton({ Title = "[X] Clear History", Callback = function()
    Window:Dialog({ Title="Delete History", Content="Are you sure you want to clear all copy history?",
        Buttons={
            { Title="Delete", Callback=function() saveHistory({}) XNotify({Title="History",Content="History cleared!",Duration=3}) end },
            { Title="Cancel", Callback=function() end }
        }
    })
end })
Tabs.Player:AddSection({ Title = "Fly" })
Tabs.Player:AddSlider("FlySafeSpeed", { Title = "[UP] Fly Safe Speed", Default = 32, Min = 5, Max = 2000, Rounding = 1,
    Callback = function(v) _flySpeed = v end })
local _ncToggleObj  -- forward declaration so it can be accessed by the _flyToggleObj closure
local _flyToggleObj = Tabs.Player:AddToggle("FlySafeActive", { Title = "[UP] Fly Safe ON/OFF", Default = false,
    Callback = function(v)
        if v then
            if _ncActive then
                _ncStop()
                task.defer(function()
                    pcall(function() if _ncToggleObj then _ncToggleObj:SetValue(false) end end)
                end)
            end
            _flyStart()
            pcall(function() Window:Toggle() end)
            XNotify({Title="[UP] Fly Safe",Content="ON — Speed: "..tostring(_flySpeed),Duration=3,Color=Color3.fromRGB(40,200,100)})
        else
            _flyStop()
            XNotify({Title="[UP] Fly Safe",Content="OFF",Duration=2})
        end
    end
})
Tabs.Player:AddSection({ Title = "Fly Noclip" })
Tabs.Player:AddSlider("FlyNoclipSpeed", { Title = "▢ Fly Noclip Speed", Default = 32, Min = 5, Max = 2000, Rounding = 1,
    Callback = function(v) _ncSpeed = v end })
_ncToggleObj = Tabs.Player:AddToggle("FlyNoclipActive", { Title = "▢ Fly Noclip ON/OFF", Default = false,
    Callback = function(v)
        if v then
            if _flyActive and not _ncActive then
                _flyStop()
                task.defer(function()
                    pcall(function() if _flyToggleObj then _flyToggleObj:SetValue(false) end end)
                end)
            end
            _ncStart()
            pcall(function() Window:Toggle() end)
            XNotify({Title="▢ Fly Noclip",Content="ON — Speed: "..tostring(_ncSpeed),Duration=3,Color=Color3.fromRGB(40,200,100)})
        else
            _ncStop()
            XNotify({Title="▢ Fly Noclip",Content="OFF",Duration=2})
        end
    end
})
Tabs.Player:AddSection({ Title = "Actions" })
Tabs.Player:AddButton({ Title = "■ STOP All (Safety)", Callback = function()
    if _ncActive then _ncStop() end
    if _flyActive then _flyStop() end
    pcall(function() if _flyToggleObj then _flyToggleObj:SetValue(false) end end)
    pcall(function() if _ncToggleObj  then _ncToggleObj:SetValue(false)  end end)
    XNotify({Title="■ STOP All",Content="All player features disabled!",Duration=3,Color=Color3.fromRGB(220,60,70)})
end })
Tabs.Player:AddButton({ Title = "▦ Player Status", Callback = function()
    XShowModal({ Title="Player Status", Icon="▧",
        Content=string.format("[UP] Fly Safe: %s  (Speed: %d)\n▢ Fly Noclip: %s  (Speed: %d)",
            (_flyActive and not _ncActive) and "[*] ON" or "[ ] OFF", _flySpeed,
            _ncActive and "[*] ON" or "[ ] OFF", _ncSpeed), Progress=1 })
    do local _autoCloseToken = _modalToken; task.delay(5, function() if _modalToken == _autoCloseToken then XCloseModal() end end) end
end })
-- Keybind section removed (UI toggle remains RightControl via CreateWindow)
Tabs.Settings:AddSection({ Title = "Appearance" })
do
    local function _setTheme(v) pcall(function() WindUI:SetTheme(v) end) XNotify({Title="◐ Theme Changed", Content=v, Duration=3}) end
    local _themes = {"Midnight Moon","Blood Red","Emerald","Sunset Gold","Cyber Pink","Arctic Ice","Toxic Green","Royal Purple","Dark","Light","Rose","Plant","Indigo","Sky","Violet","Amber"}
    for _, th in ipairs(_themes) do
        local _th = th
        Tabs.Settings:AddButton({ Title = "Theme: ".._th, Callback = function() _setTheme(_th) end })
    end
end
Tabs.Settings:AddSection({ Title = "File" })
Tabs.Settings:AddInput("SaveFolder",       { Title = "Save Folder",       Default = CFG.SaveFolder,       Finished = true, Callback = function(v) CFG.SaveFolder = v saveCFG() end })
Tabs.Settings:AddInput("FilenameTemplate", { Title = "Filename Template",  Default = CFG.FilenameTemplate, Finished = true, Callback = function(v) CFG.FilenameTemplate = v saveCFG() end })
Tabs.Settings:AddSection({ Title = "Shiny Decompiler" })
Tabs.Settings:AddInput("ShinyURL", {
    Title    = "Shiny Server URL",
    Default  = CFG.ShinyURL,
    Finished = true,
    Callback = function(v)
        CFG.ShinyURL = v saveCFG()
        _shinyAvailable = nil
        _shinyURL       = nil
    end
})
Tabs.Settings:AddButton({ Title = "[TEST] Ping Shiny Server", Callback = function()
    if not request then
        XNotify({Title="[!] Shiny", Content="request() not supported on this executor.", Duration=4}) return
    end
    -- Reset cache to force fresh check
    _shinyAvailable = nil
    _shinyURL       = nil
    if _isShinyUp() then
        XNotify({Title="[OK] Shiny", Content="Server reachable!\nUsing: ".._shinyURL, Duration=4, Color=Color3.fromRGB(40,200,100)})
    else
        XNotify({Title="[X] Shiny", Content="Cannot reach server.\nTried:\n• "..CFG.ShinyURL.."\n• localhost:3000\n• 10.0.2.2:3000\n\nRun: medal.exe serve", Duration=6, Color=Color3.fromRGB(220,60,70)})
    end
end })
Tabs.Settings:AddSection({ Title = "Automation" })
Tabs.Settings:AddToggle("PlayerTrigger",   { Title = "Player Count Trigger", Default = CFG.PlayerTrigger,  Callback = function(v) CFG.PlayerTrigger = v saveCFG() end })
Tabs.Settings:AddSlider("PlayerTriggerCount", { Title = "Player Threshold", Default = CFG.PlayerTriggerCount, Min = 1, Max = 20, Rounding = 1, Callback = function(v) CFG.PlayerTriggerCount = v saveCFG() end })
do
    local function _setTrigger(v) CFG.PlayerTriggerMode = v saveCFG() XNotify({Title="Trigger Mode", Content="Set: "..v, Duration=2}) end
    Tabs.Settings:AddButton({ Title = "Trigger: noscript",       Callback = function() _setTrigger("noscript")       end })
    Tabs.Settings:AddButton({ Title = "Trigger: script",         Callback = function() _setTrigger("script")         end })
end
Tabs.Settings:AddToggle("ChatCommandEnabled", { Title = "Chat Commands", Default = CFG.ChatCommandEnabled, Callback = function(v) CFG.ChatCommandEnabled = v saveCFG() end })
Tabs.Settings:AddSection({ Title = "Backup" })
Tabs.Settings:AddToggle("BackupEnabled",    { Title = "Auto-Backup", Default = CFG.BackupEnabled, Callback = function(v) CFG.BackupEnabled = v saveCFG() if v then startScheduler() end end })
Tabs.Settings:AddSlider("BackupInterval",   { Title = "Backup Interval (minutes)", Default = CFG.BackupInterval, Min = 1, Max = 120, Rounding = 1, Callback = function(v) CFG.BackupInterval = v saveCFG() end })
Tabs.Settings:AddSection({ Title = "Preset" })
Tabs.Settings:AddButton({ Title = "▼ Export Preset", Callback = function()
    pcall(function() writefile(DATA.."/preset.json", HttpService2:JSONEncode(CFG)) XNotify({Title="Export",Content="Preset saved!",Duration=3,Color=Color3.fromRGB(40,200,100)}) end)
end })
Tabs.Settings:AddButton({ Title = "↓ Import Preset", Callback = function()
    pcall(function()
        local path=DATA.."/preset.json"
        if not isfile(path) then XNotify({Title="Error",Content="preset.json not found!",Duration=3,Color=Color3.fromRGB(220,60,70)}) return end
        local preset=HttpService2:JSONDecode(readfile(path))
        for k,v in pairs(preset) do if CFG[k]~=nil then CFG[k]=v end end
        saveCFG() XNotify({Title="Import",Content="Preset imported successfully!",Duration=3,Color=Color3.fromRGB(40,200,100)})
    end)
end })
Tabs.Settings:AddButton({ Title = "[R] Reset Defaults", Callback = function()
    Window:Dialog({ Title="Reset Settings", Content="Reset all settings to default?",
        Buttons={
            { Title="Reset", Callback=function()
                CFG.SaveFolder=DATA.."/saves" CFG.RetryAttempts=3 CFG.OutputFormat="RBXLX" CFG.AutoOrganize=true CFG.DupCheck=true
                CFG.BackupEnabled=false CFG.BackupInterval=10 CFG.FilenameTemplate="{gameName}_{date}_{time}"
                CFG.ChatCommandEnabled=true CFG.PlayerTrigger=false CFG.PlayerTriggerCount=3 CFG.PlayerTriggerMode="noscript"
                CFG.AutoUpload=false CFG.UploadService="catbox.moe" saveCFG()
                XNotify({Title="Reset",Content="Settings reset to default!",Duration=3})
            end },
            { Title="Cancel", Callback=function() end }
        }
    })
end })
Tabs.Misc:AddSection({ Title = "Visuals" })
Tabs.Misc:AddButton({ Title = "[MOON] Toggle Fullbright", Callback = function()
    local Lighting = game:GetService("Lighting")
    if not _G._fullbright then
        _G._fullbright = true
        _G._fbOld = { ambient=Lighting.Ambient, outAmbient=Lighting.OutdoorAmbient,
            brightness=Lighting.Brightness, fogEnd=Lighting.FogEnd }
        Lighting.Ambient=Color3.new(1,1,1) Lighting.OutdoorAmbient=Color3.new(1,1,1)
        Lighting.Brightness=2 Lighting.FogEnd=100000
        XNotify({Title="Fullbright",Content="Fullbright ON",Duration=3,Color=Color3.fromRGB(255,220,80)})
    else
        _G._fullbright=false
        if _G._fbOld then
            Lighting.Ambient=_G._fbOld.ambient Lighting.OutdoorAmbient=_G._fbOld.outAmbient
            Lighting.Brightness=_G._fbOld.brightness Lighting.FogEnd=_G._fbOld.fogEnd
        end
        XNotify({Title="Fullbright",Content="Fullbright OFF",Duration=3})
    end
end })
Tabs.Misc:AddButton({ Title = "[NO] Remove All Fog", Callback = function()
    local Lighting = game:GetService("Lighting")
    Lighting.FogEnd=100000 Lighting.FogStart=100000
    XNotify({Title="Fog",Content="Fog removed!",Duration=3,Color=Color3.fromRGB(80,180,255)})
end })
do
    local function _setSky(v)
    local Lighting = game:GetService("Lighting")
    if not _G._skyOrig then
        _G._skyOrig = {
            hasSky         = sky ~= nil,
            SkyboxBk       = sky and sky.SkyboxBk or "",
            SkyboxDn       = sky and sky.SkyboxDn or "",
            SkyboxFt       = sky and sky.SkyboxFt or "",
            SkyboxLf       = sky and sky.SkyboxLf or "",
            SkyboxRt       = sky and sky.SkyboxRt or "",
            SkyboxUp       = sky and sky.SkyboxUp or "",
            Ambient        = Lighting.Ambient,
            OutdoorAmbient = Lighting.OutdoorAmbient,
            Brightness     = Lighting.Brightness,
            TimeOfDay      = Lighting.TimeOfDay,
            FogStart       = Lighting.FogStart,
            FogEnd         = Lighting.FogEnd,
            FogColor       = Lighting.FogColor,
        }
    end
    if v == "Default (Restore)" then
        if _G._skyOrig then
            local o = _G._skyOrig
            Lighting.Ambient        = o.Ambient
            Lighting.OutdoorAmbient = o.OutdoorAmbient
            Lighting.Brightness     = o.Brightness
            Lighting.TimeOfDay      = o.TimeOfDay
            Lighting.FogStart       = o.FogStart
            Lighting.FogEnd         = o.FogEnd
            Lighting.FogColor       = o.FogColor
            if sky then sky:Destroy() end
            if o.hasSky then
                local ns = Instance.new("Sky", Lighting)
                ns.SkyboxBk = o.SkyboxBk ns.SkyboxDn = o.SkyboxDn
                ns.SkyboxFt = o.SkyboxFt ns.SkyboxLf = o.SkyboxLf
                ns.SkyboxRt = o.SkyboxRt ns.SkyboxUp = o.SkyboxUp
            end
            _G._skyOrig = nil
            XNotify({Title="[NIGHT] Skybox",Content="Original sky restored.",Duration=3})
        else
            XNotify({Title="[NIGHT] Skybox",Content="Already default.",Duration=3})
        end
        return
    end
    local presets = {
        ["Night Sky"]      = { keepSky=true,  time="00:00:00", ambient=Color3.fromRGB(5,5,20),    outdoor=Color3.fromRGB(8,8,30),      bright=0.4,  fogStart=800,    fogEnd=2000,   fogColor=Color3.fromRGB(10,10,25),    label="[MOON] Night Sky" },
        ["Sunset"]         = { keepSky=true,  time="18:30:00", ambient=Color3.fromRGB(255,110,30), outdoor=Color3.fromRGB(255,80,20),   bright=1.8,  fogStart=500,    fogEnd=3000,   fogColor=Color3.fromRGB(255,120,60),  label="[DAWN] Sunset" },
        ["Clear Blue Day"] = { keepSky=true,  time="14:00:00", ambient=Color3.fromRGB(140,175,255),outdoor=Color3.fromRGB(170,210,255), bright=3.0,  fogStart=100000, fogEnd=100000, fogColor=Color3.fromRGB(200,220,255), label="☀ Clear Blue Day" },
        ["Space"]          = { keepSky=false, time="00:00:00", ambient=Color3.fromRGB(0,0,4),      outdoor=Color3.fromRGB(0,0,8),       bright=0.05, fogStart=100000, fogEnd=100000, fogColor=Color3.fromRGB(0,0,5),       label="[GO] Space" },
        ["Stormy"]         = { keepSky=true,  time="12:00:00", ambient=Color3.fromRGB(55,55,65),   outdoor=Color3.fromRGB(45,45,58),    bright=0.6,  fogStart=0,      fogEnd=900,    fogColor=Color3.fromRGB(110,115,125), label="⛈ Stormy" },
    }
    local p = presets[v]
    if not p then return end
    if sky then sky:Destroy() end
    if p.keepSky then Instance.new("Sky", Lighting) end
    Lighting.TimeOfDay      = p.time
    Lighting.Ambient        = p.ambient
    Lighting.OutdoorAmbient = p.outdoor
    Lighting.Brightness     = p.bright
    Lighting.FogStart       = p.fogStart
    Lighting.FogEnd         = p.fogEnd
    Lighting.FogColor       = p.fogColor
    XNotify({Title="[NIGHT] Skybox", Content=p.label, Duration=3, Color=Color3.fromRGB(100,180,255)})
    end
    Tabs.Misc:AddButton({ Title = "Skybox: Default (Restore)", Callback = function() _setSky("Default (Restore)") end })
    Tabs.Misc:AddButton({ Title = "Skybox: Night Sky",         Callback = function() _setSky("Night Sky")         end })
    Tabs.Misc:AddButton({ Title = "Skybox: Sunset",            Callback = function() _setSky("Sunset")            end })
    Tabs.Misc:AddButton({ Title = "Skybox: Clear Blue Day",    Callback = function() _setSky("Clear Blue Day")    end })
    Tabs.Misc:AddButton({ Title = "Skybox: Space",             Callback = function() _setSky("Space")             end })
    Tabs.Misc:AddButton({ Title = "Skybox: Stormy",            Callback = function() _setSky("Stormy")            end })
end
Tabs.Misc:AddSection({ Title = "Player" })
Tabs.Misc:AddButton({ Title = "⚡ Speed Hack", Callback = function()
    local char = Players.LocalPlayer.Character
    if not char then XNotify({Title="Speed",Content="No character found.",Duration=3}) return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if not _G._speedHacked then
        _G._speedHacked=true _G._oldSpeed=hum.WalkSpeed
        hum.WalkSpeed=100
        XNotify({Title="Speed",Content="WalkSpeed → 100",Duration=3,Color=Color3.fromRGB(255,140,40)})
    else
        _G._speedHacked=false
        hum.WalkSpeed=_G._oldSpeed or 16
        XNotify({Title="Speed",Content="WalkSpeed restored.",Duration=3})
    end
end })

-- ══════════════════════════════════════════════════════════════
--  CAR SPEED  (v4: invisible-still-works, realistic pedal UI,
--              drag handle + lock/unlock toggle, gas-stuck fix,
--              anti-lag part cache)
-- ══════════════════════════════════════════════════════════════
do -- Car Speed block: scoped to free local slots
local _carSpeedActive   = false
local _carSpeedConn     = nil
local _carGuiPos        = UDim2.new(0.82, 0, 0.58, 0)  -- save last UI position for persistence
local _carWKeyDown      = false
local _carWKeyConn      = nil
local _carWKeyEndConn   = nil
local _carMobileGui     = nil
local _carSeat          = nil
local _carSpeedKMH      = 150
local function _kmhToStuds(kmh) return kmh * (1000 / 3600) / 0.28 end

-- Terrain chunk counter HUD (bottom-left)
local _trnHUD      = nil
local _trnHUDLabel = nil

-- ── Cache BasePart list to avoid calling GetDescendants every frame ───────────────────
local _carPartCache = nil
local _carSeatCache = nil
local function _clearPartCache() _carPartCache=nil _carSeatCache=nil end

local function _getCarPart(seat)
    if seat == _carSeatCache and _carPartCache and _carPartCache.Parent then
        return _carPartCache
    end
    local model = seat:FindFirstAncestorOfClass("Model")
    local part
    if not model then
        part = seat
    elseif model.PrimaryPart then
        part = model.PrimaryPart
    else
        for _, p in ipairs(model:GetDescendants()) do
            if p:IsA("BasePart") and p.Name:lower():find("chassis") then part=p break end
        end
        part = part or seat
    end
    _carSeatCache = seat _carPartCache = part
    return part
end

-- ── Seat detection ──────────────────────────────────────────────────────────
local function _findSeat()
    local char = LocalPlayer.Character
    if not char then _carSeat=nil return nil end

    -- Check via Humanoid.SeatPart (fastest, no scan needed)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        local sp = hum.SeatPart
        if sp and sp:IsA("VehicleSeat") then
            if _carSeat ~= sp then _clearPartCache() end
            _carSeat=sp return sp
        end
        -- Humanoid exists but SeatPart nil = not in vehicle, skip scan
        if hum.SeatPart == nil then
            _carSeat=nil _clearPartCache() return nil
        end
    end

    -- Check seat cache before full scan
    if _carSeat and _carSeat.Parent then
        if _carSeat.Occupant and _carSeat.Occupant.Parent==char then return _carSeat end
    end

    -- Fallback: scan workspace (already throttled by Heartbeat)
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("VehicleSeat") and v.Occupant and v.Occupant.Parent==char then
            if _carSeat~=v then _clearPartCache() end
            _carSeat=v return v
        end
    end
    _carSeat=nil _clearPartCache() return nil
end

local _carBV           = nil
local _currentCarSpeed = 0
local _CAR_ACCEL_RATE  = 22   -- studs/s² (adjustable via slider)
local _CAR_BRAKE_RATE  = 18

-- ── Collision-safe car speed ─────────────────────────────────────────────────
-- Do not force AssemblyLinearVelocity directly (causes car to fly).
-- Detect collisions by comparing actual speed vs target speed.
-- If car is blocked → reduce _currentCarSpeed to actual speed.
local function _applyCarSpeed(dt)
    local seat = _carSeat
    if not seat or not seat.Parent then return end
    local part = _getCarPart(seat)
    if not part then return end

    local fwd         = seat.CFrame.LookVector
    local targetStuds = _kmhToStuds(_carSpeedKMH)

    -- ── Actual forward speed (projected onto seat forward vector) ──────────
    local actualVel    = part.AssemblyLinearVelocity
    local actualFwd    = actualVel:Dot(fwd)  -- can be negative when reversing

    -- ── Collision detection: if actual speed is far below target
    --    means something is blocking → sync down to actual speed
    if _currentCarSpeed > 10 and actualFwd < _currentCarSpeed * 0.45 then
        -- Car blocked/collision → reduce speed to match real condition
        _currentCarSpeed = math.max(actualFwd, 0)
    end

    -- ── Akselerasi / deselerasi ──────────────────────────────────────────
    if _carWKeyDown then
        local gap  = targetStuds - _currentCarSpeed
        local step = math.min(_CAR_ACCEL_RATE * dt, math.max(gap, 0))
        _currentCarSpeed = _currentCarSpeed + step
    else
        _currentCarSpeed = math.max(_currentCarSpeed - _CAR_BRAKE_RATE * dt, 0)
    end

    if _currentCarSpeed <= 0 then
        _clearCarBV()
        return
    end

    -- ── Apply speed directly via AssemblyLinearVelocity ───────────────
    --    Use physics direction (actualVel), only control speed magnitude
    --    → VehicleSeat steering works fully, no interference
    if _carBV then _clearCarBV() end  -- remove BodyVelocity if still present

    local actualSpeed = actualVel.Magnitude
    if actualSpeed > 1 then
        -- Preserve direction (including steering effect), scale to target speed
        local newSpeed = math.min(
            _currentCarSpeed,
            actualSpeed + _CAR_ACCEL_RATE * dt
        )
        pcall(function() part.AssemblyLinearVelocity = actualVel.Unit * newSpeed end)
    else
        -- From standstill: push in seat forward direction
        pcall(function()
            part.AssemblyLinearVelocity = fwd * math.min(
                _currentCarSpeed,
                _CAR_ACCEL_RATE * dt
            )
        end)
    end
end

local function _clearCarBV()
    if _carBV then pcall(function() _carBV:Destroy() end) _carBV=nil end
end

-- ══════════════════════════════════════════════════════════════
--  PEDAL UI  v4 — Realistic car pedal + drag handle + lock
-- ══════════════════════════════════════════════════════════════
-- ══════════════════════════════════════════════════════════════
--  PEDAL UI  v5 — Racing Dashboard + Gas Pedal + Speedometer
-- ══════════════════════════════════════════════════════════════
-- ── Terrain chunk counter HUD ────────────────────────────────────────────────
_showTrnHUD = function()
    if _trnHUD then return end
    local sg = Instance.new("ScreenGui")
    sg.Name            = "XinnzTrnHUD"
    sg.ResetOnSpawn    = false
    sg.DisplayOrder    = 9
    sg.IgnoreGuiInset  = true
    sg.Parent          = PlayerGui

    -- Card: bottom-left corner
    local card = Instance.new("Frame", sg)
    card.Size                  = UDim2.fromOffset(148, 44)
    card.Position              = UDim2.new(1, -158, 0, 10)
    card.BackgroundColor3      = Color3.fromRGB(8, 10, 20)
    card.BorderSizePixel       = 0
    card.ZIndex                = 10
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", card)
    stroke.Color       = Color3.fromRGB(0, 180, 255)
    stroke.Thickness   = 1.2
    stroke.Transparency = 0.35

    -- Top accent stripe
    local stripe = Instance.new("Frame", card)
    stripe.Size                 = UDim2.new(1, -16, 0, 1.5)
    stripe.Position             = UDim2.new(0, 8, 0, 0)
    stripe.BackgroundColor3     = Color3.fromRGB(0, 180, 255)
    stripe.BorderSizePixel      = 0
    stripe.ZIndex               = 11
    local grad = Instance.new("UIGradient", stripe)
    grad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0,   Color3.fromRGB(0, 60, 120)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 180, 255)),
        ColorSequenceKeypoint.new(1,   Color3.fromRGB(0, 60, 120)),
    })

    -- Icon
    local icon = Instance.new("TextLabel", card)
    icon.Size                  = UDim2.fromOffset(22, 22)
    icon.Position              = UDim2.fromOffset(8, 11)
    icon.BackgroundTransparency = 1
    icon.Text                  = "🌍"
    icon.TextSize              = 16
    icon.Font                  = Enum.Font.GothamBold
    icon.ZIndex                = 11

    -- Chunk count label
    local lbl = Instance.new("TextLabel", card)
    lbl.Size                   = UDim2.new(1, -38, 0, 14)
    lbl.Position               = UDim2.fromOffset(34, 8)
    lbl.BackgroundTransparency = 1
    lbl.Text                   = "TERRAIN"
    lbl.TextColor3             = Color3.fromRGB(0, 200, 255)
    lbl.TextSize               = 9
    lbl.Font                   = Enum.Font.GothamBold
    lbl.TextXAlignment         = Enum.TextXAlignment.Left
    lbl.ZIndex                 = 11

    local count = Instance.new("TextLabel", card)
    count.Size                  = UDim2.new(1, -38, 0, 18)
    count.Position              = UDim2.fromOffset(34, 20)
    count.BackgroundTransparency = 1
    count.Text                  = "0 chunks"
    count.TextColor3            = Color3.fromRGB(255, 255, 255)
    count.TextSize              = 13
    count.Font                  = Enum.Font.GothamBold
    count.TextXAlignment        = Enum.TextXAlignment.Left
    count.ZIndex                = 11

    _trnHUD      = sg
    _trnHUDLabel = count

    -- Live updater
    task.spawn(function()
        while _trnHUD and LA_ACTIVE do
            pcall(function()
                count.Text = _terrainChunkN.." chunks"
            end)
            task.wait(0.5)
        end
    end)
end

_hideTrnHUD = function()
    if _trnHUD then
        _trnHUD:Destroy()
        _trnHUD      = nil
        _trnHUDLabel = nil
    end
end

local function _showCarBtn()
    if _carMobileGui then return end
    -- Skip mobile car GUI on PC (keyboard = PC, touch-only = mobile)
    local UIS2 = game:GetService("UserInputService")
    if UIS2.KeyboardEnabled and not UIS2.TouchEnabled then return end

    local C = {
        panelDark   = Color3.fromRGB(10, 12, 22),
        panelPress  = Color3.fromRGB(5,  26, 12),
        accentMain  = Color3.fromRGB(0,  200, 255),
        accentGas   = Color3.fromRGB(40, 255, 120),
        accentPress = Color3.fromRGB(140, 255, 80),
        textDim     = Color3.fromRGB(80,  140, 180),
        textGas     = Color3.fromRGB(50,  255, 130),
        textGasP    = Color3.fromRGB(180, 255, 110),
        speedColor  = Color3.fromRGB(0,   220, 255),
        barEmpty    = Color3.fromRGB(18,  26,  48),
        dot         = Color3.fromRGB(50,  255, 120),
        dragOn      = Color3.fromRGB(255, 180, 40),
        dragOff     = Color3.fromRGB(0,   190, 240),
    }

    local function tw(inst, t, props, st, dir)
        TweenService:Create(inst,
            TweenInfo.new(t, st or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
            props):Play()
    end

    local sg = Instance.new("ScreenGui")
    sg.Name="XinnzCarW" sg.ResetOnSpawn=false sg.DisplayOrder=10
    sg.IgnoreGuiInset=true sg.Parent=PlayerGui

    local PW = 110   -- total width (compact)
    local cont = Instance.new("Frame", sg)
    cont.Name="CarCont" cont.Size=UDim2.fromOffset(PW, 160)
    cont.Position=_carGuiPos  -- restore posisi terakhir
    cont.BackgroundTransparency=1 cont.BorderSizePixel=0 cont.ZIndex=9

    -- ── Dashboard card ───────────────────────────────────────────────
    local dash = Instance.new("Frame", cont)
    dash.Size=UDim2.fromOffset(PW, 50) dash.Position=UDim2.fromOffset(0, 0)
    dash.BackgroundColor3=C.panelDark dash.BorderSizePixel=0 dash.ZIndex=20
    Instance.new("UICorner", dash).CornerRadius=UDim.new(0, 10)
    local dashSk=Instance.new("UIStroke", dash)
    dashSk.Color=C.accentMain dashSk.Thickness=1.2 dashSk.Transparency=0.3

    local stripe=Instance.new("Frame", dash)
    stripe.Size=UDim2.new(1,-16,0,1.5) stripe.Position=UDim2.new(0,8,0,0)
    stripe.BackgroundColor3=C.accentMain stripe.BorderSizePixel=0 stripe.ZIndex=21
    local stripeGrad=Instance.new("UIGradient", stripe)
    stripeGrad.Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,   Color3.fromRGB(0,80,140)),
        ColorSequenceKeypoint.new(0.5, C.accentMain),
        ColorSequenceKeypoint.new(1,   Color3.fromRGB(0,80,140)),
    })

    -- Speed number (left)
    local speedNum=Instance.new("TextLabel", dash)
    speedNum.Size=UDim2.fromOffset(58,24) speedNum.Position=UDim2.fromOffset(4,6)
    speedNum.BackgroundTransparency=1 speedNum.Text="0"
    speedNum.TextColor3=C.speedColor speedNum.TextSize=22
    speedNum.Font=Enum.Font.GothamBold speedNum.ZIndex=22
    speedNum.TextXAlignment=Enum.TextXAlignment.Left

    local speedUnit=Instance.new("TextLabel", dash)
    speedUnit.Size=UDim2.fromOffset(30,10) speedUnit.Position=UDim2.fromOffset(4,32)
    speedUnit.BackgroundTransparency=1 speedUnit.Text="km/h"
    speedUnit.TextColor3=C.textDim speedUnit.TextSize=7
    speedUnit.Font=Enum.Font.Gotham speedUnit.ZIndex=22
    speedUnit.TextXAlignment=Enum.TextXAlignment.Left

    -- Target (right)
    local targetNum=Instance.new("TextLabel", dash)
    targetNum.Size=UDim2.fromOffset(44,18) targetNum.Position=UDim2.fromOffset(PW-48,8)
    targetNum.BackgroundTransparency=1 targetNum.Text=tostring(_carSpeedKMH)
    targetNum.TextColor3=C.accentGas targetNum.TextSize=11
    targetNum.Font=Enum.Font.GothamBold targetNum.ZIndex=22
    targetNum.TextXAlignment=Enum.TextXAlignment.Right

    local targetLbl=Instance.new("TextLabel", dash)
    targetLbl.Size=UDim2.fromOffset(44,10) targetLbl.Position=UDim2.fromOffset(PW-48,28)
    targetLbl.BackgroundTransparency=1 targetLbl.Text="MAX"
    targetLbl.TextColor3=C.textDim targetLbl.TextSize=7
    targetLbl.Font=Enum.Font.Gotham targetLbl.ZIndex=22
    targetLbl.TextXAlignment=Enum.TextXAlignment.Right

    -- ── Speed progress bar ───────────────────────────────────────────
    local barBg=Instance.new("Frame", cont)
    barBg.Size=UDim2.fromOffset(PW,4) barBg.Position=UDim2.fromOffset(0,54)
    barBg.BackgroundColor3=C.barEmpty barBg.BorderSizePixel=0 barBg.ZIndex=19
    Instance.new("UICorner",barBg).CornerRadius=UDim.new(1,0)

    local barFill=Instance.new("Frame",barBg)
    barFill.Size=UDim2.fromScale(0,1) barFill.Position=UDim2.fromOffset(0,0)
    barFill.BackgroundColor3=C.accentMain barFill.BorderSizePixel=0 barFill.ZIndex=20
    Instance.new("UICorner",barFill).CornerRadius=UDim.new(1,0)
    local barGrad=Instance.new("UIGradient",barFill)
    barGrad.Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,   Color3.fromRGB(0,140,190)),
        ColorSequenceKeypoint.new(1,   Color3.fromRGB(80,255,200)),
    })

    -- ── Control bar (drag + lock + eye) ──────────────────────────────
    local bar = Instance.new("Frame", cont)
    bar.Name="CtrlBar" bar.Size=UDim2.fromOffset(PW, 20)
    bar.Position=UDim2.fromOffset(0, 62)
    bar.BackgroundColor3=Color3.fromRGB(14,18,30) bar.BorderSizePixel=0 bar.ZIndex=20
    Instance.new("UICorner",bar).CornerRadius=UDim.new(0,6)
    local barSk=Instance.new("UIStroke",bar)
    barSk.Color=C.dragOff barSk.Thickness=1 barSk.Transparency=0.5

    local dragIcon=Instance.new("TextLabel",bar)
    dragIcon.Size=UDim2.fromOffset(14,20) dragIcon.Position=UDim2.fromOffset(3,0)
    dragIcon.BackgroundTransparency=1 dragIcon.Text="\xe2\x98\xb0"
    dragIcon.TextColor3=C.textDim dragIcon.TextSize=9
    dragIcon.Font=Enum.Font.GothamBold dragIcon.ZIndex=22

    local lockBtn=Instance.new("TextButton",bar)
    lockBtn.Size=UDim2.fromOffset(40,14)
    lockBtn.Position=UDim2.new(0.5,-20,0.5,-7)
    lockBtn.BackgroundColor3=Color3.fromRGB(12,16,28)
    lockBtn.BackgroundTransparency=0.1 lockBtn.BorderSizePixel=0
    lockBtn.Text="LOCK" lockBtn.TextSize=8 lockBtn.Font=Enum.Font.GothamBold
    lockBtn.ZIndex=22 lockBtn.AutoButtonColor=false lockBtn.TextColor3=C.dragOff
    Instance.new("UICorner",lockBtn).CornerRadius=UDim.new(0,4)
    local lockSk=Instance.new("UIStroke",lockBtn)
    lockSk.Color=C.dragOff lockSk.Thickness=1 lockSk.Transparency=0.4

    local eyeBtn=Instance.new("TextButton",bar)
    eyeBtn.Size=UDim2.fromOffset(22,14)
    eyeBtn.Position=UDim2.new(1,-25,0.5,-7)
    eyeBtn.BackgroundColor3=Color3.fromRGB(12,16,28)
    eyeBtn.BackgroundTransparency=0.1 eyeBtn.BorderSizePixel=0
    eyeBtn.Text="\xf0\x9f\x91\x81" eyeBtn.TextSize=9 eyeBtn.Font=Enum.Font.GothamBold
    eyeBtn.ZIndex=22 eyeBtn.AutoButtonColor=false eyeBtn.TextColor3=C.dragOff
    Instance.new("UICorner",eyeBtn).CornerRadius=UDim.new(0,4)
    local eyeSk=Instance.new("UIStroke",eyeBtn)
    eyeSk.Color=C.dragOff eyeSk.Thickness=1 eyeSk.Transparency=0.4

    -- ════════════════════════════════════════════════════════════════
    --  GAS CIRCLE BUTTON (compact)
    -- ════════════════════════════════════════════════════════════════
    local CR = 38   -- circle radius
    local circleBg=Instance.new("Frame", cont)
    circleBg.Name="GasCircleBg"
    circleBg.Size=UDim2.fromOffset(CR*2, CR*2)
    circleBg.Position=UDim2.fromOffset(PW/2-CR, 86)
    circleBg.BackgroundColor3=Color3.fromRGB(6,10,18)
    circleBg.BorderSizePixel=0 circleBg.ZIndex=9
    Instance.new("UICorner",circleBg).CornerRadius=UDim.new(1,0)
    local circleBgSk=Instance.new("UIStroke",circleBg)
    circleBgSk.Color=C.accentMain circleBgSk.Thickness=1 circleBgSk.Transparency=0.7

    local ringOuter=Instance.new("Frame", cont)
    ringOuter.Size=UDim2.fromOffset(CR*2+8, CR*2+8)
    ringOuter.Position=UDim2.fromOffset(PW/2-CR-4, 82)
    ringOuter.BackgroundTransparency=1 ringOuter.BorderSizePixel=0 ringOuter.ZIndex=8
    Instance.new("UICorner",ringOuter).CornerRadius=UDim.new(1,0)
    local ringOuterSk=Instance.new("UIStroke",ringOuter)
    ringOuterSk.Color=C.accentGas ringOuterSk.Thickness=1 ringOuterSk.Transparency=0.75

    local plate=Instance.new("TextButton", cont)
    plate.Name="GasCircle"
    plate.Size=UDim2.fromOffset(CR*2-6, CR*2-6)
    plate.Position=UDim2.fromOffset(PW/2-CR+3, 89)
    plate.BackgroundColor3=C.panelDark
    plate.Text="" plate.AutoButtonColor=false plate.BorderSizePixel=0 plate.ZIndex=10
    Instance.new("UICorner",plate).CornerRadius=UDim.new(1,0)

    local circleGrad=Instance.new("UIGradient",plate)
    circleGrad.Color=ColorSequence.new({
        ColorSequenceKeypoint.new(0,   Color3.fromRGB(22,36,24)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(12,22,14)),
        ColorSequenceKeypoint.new(1,   Color3.fromRGB(6, 12, 8)),
    }) circleGrad.Rotation=135

    local plateSk=Instance.new("UIStroke",plate)
    plateSk.Thickness=2 plateSk.Color=C.accentGas plateSk.Transparency=0.15

    local innerRing=Instance.new("Frame",plate)
    innerRing.Size=UDim2.new(1,-8,1,-8) innerRing.Position=UDim2.fromOffset(4,4)
    innerRing.BackgroundTransparency=1 innerRing.BorderSizePixel=0 innerRing.ZIndex=12
    Instance.new("UICorner",innerRing).CornerRadius=UDim.new(1,0)
    local innerSk=Instance.new("UIStroke",innerRing)
    innerSk.Color=C.accentGas innerSk.Thickness=1 innerSk.Transparency=0.7

    local gasIcon=Instance.new("TextLabel",plate)
    gasIcon.Size=UDim2.new(1,0,0,24) gasIcon.Position=UDim2.new(0,0,0.14,0)
    gasIcon.BackgroundTransparency=1 gasIcon.Text="\xe2\x96\xb2"
    gasIcon.TextColor3=C.textGas gasIcon.TextSize=18
    gasIcon.Font=Enum.Font.GothamBold gasIcon.ZIndex=15

    local gasLbl=Instance.new("TextLabel",plate)
    gasLbl.Size=UDim2.new(1,0,0,14) gasLbl.Position=UDim2.new(0,0,0.62,0)
    gasLbl.BackgroundTransparency=1 gasLbl.Text="GAS"
    gasLbl.TextColor3=C.textGas gasLbl.TextSize=11
    gasLbl.Font=Enum.Font.GothamBold gasLbl.ZIndex=15

    local dot=Instance.new("Frame",cont)
    dot.Size=UDim2.fromOffset(6,6)
    dot.Position=UDim2.fromOffset(PW/2-3, 152)
    dot.BackgroundColor3=C.dot dot.BackgroundTransparency=1
    dot.BorderSizePixel=0 dot.ZIndex=25
    Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
    local dotSk=Instance.new("UIStroke",dot)
    dotSk.Color=Color3.fromRGB(180,255,220) dotSk.Thickness=1 dotSk.Transparency=1

    -- ── Live update ───────────────────────────────────────────────────
    local speedConn
    speedConn = RunService.Heartbeat:Connect(function()
        if not sg or not sg.Parent then speedConn:Disconnect() return end
        local kmh = math.floor(_currentCarSpeed * 0.28 * 3.6)
        speedNum.Text = tostring(kmh)
        targetNum.Text = tostring(_carSpeedKMH)
        local ratio = math.min(kmh / math.max(_carSpeedKMH, 1), 1)
        if ratio < 0.6 then
            speedNum.TextColor3 = Color3.fromRGB(0, 220, 255)
        elseif ratio < 0.85 then
            speedNum.TextColor3 = Color3.fromRGB(255, 200, 0)
        else
            speedNum.TextColor3 = Color3.fromRGB(255, 70, 70)
        end
        tw(barFill, 0.1, { Size=UDim2.fromScale(ratio, 1) })
    end)

    local _invisible  = false
    local _dragUnlock = false

    local function animPress()
        tw(plate,       0.07, { BackgroundColor3=C.panelPress })
        tw(plateSk,     0.07, { Color=C.accentPress, Thickness=3 })
        tw(innerSk,     0.07, { Color=C.accentPress, Transparency=0.3 })
        tw(gasIcon,     0.07, { TextColor3=C.textGasP, TextSize=21 })
        tw(gasLbl,      0.07, { TextColor3=C.textGasP })
        tw(ringOuterSk, 0.07, { Color=C.accentPress, Transparency=0.2, Thickness=2 })
        tw(dashSk,      0.07, { Color=C.accentGas, Thickness=2 })
    end
    local function animRelease()
        tw(plate,       0.18, { BackgroundColor3=C.panelDark })
        tw(plateSk,     0.18, { Color=C.accentGas, Thickness=2 })
        tw(innerSk,     0.18, { Color=C.accentGas, Transparency=0.7 })
        tw(gasIcon,     0.18, { TextColor3=C.textGas, TextSize=18 })
        tw(gasLbl,      0.18, { TextColor3=C.textGas })
        tw(ringOuterSk, 0.18, { Color=C.accentGas, Transparency=0.75, Thickness=1 })
        tw(dashSk,      0.18, { Color=C.accentMain, Thickness=1.2 })
    end

    local function setInvisible(on)
        _invisible = on
        local pA = on and 0.98 or 0
        local tA = on and 1    or 0
        tw(plate,       0.25, { BackgroundTransparency=pA })
        tw(plateSk,     0.25, { Transparency=on and 1 or 0.15 })
        tw(innerSk,     0.25, { Transparency=on and 1 or 0.7 })
        tw(circleBg,    0.25, { BackgroundTransparency=on and 1 or 0 })
        tw(circleBgSk,  0.25, { Transparency=on and 1 or 0.7 })
        tw(ringOuterSk, 0.25, { Transparency=on and 1 or 0.75 })
        tw(gasIcon,     0.25, { TextTransparency=tA })
        tw(gasLbl,      0.25, { TextTransparency=tA })
        tw(dot,   0.25, { BackgroundTransparency=on and 0.1 or 1 })
        tw(dotSk, 0.25, { Transparency=on and 0.2 or 1 })
        eyeBtn.Text = on and "\xf0\x9f\x9a\xab" or "\xf0\x9f\x91\x81"
    end

    local function setDragUnlock(on)
        _dragUnlock = on
        lockBtn.Text = on and "FREE" or "LOCK"
        lockBtn.TextColor3 = on and C.dragOn or C.dragOff
        tw(lockSk, 0.2, { Color=on and C.dragOn or C.dragOff })
        tw(lockBtn,0.2, { BackgroundColor3=on and Color3.fromRGB(40,28,8) or Color3.fromRGB(12,16,28) })
        tw(barSk,  0.2, { Color=on and C.dragOn or C.dragOff, Thickness=on and 1.5 or 1 })
    end

    eyeBtn.MouseButton1Click:Connect(function() setInvisible(not _invisible) end)
    lockBtn.MouseButton1Click:Connect(function() setDragUnlock(not _dragUnlock) end)

    local _activeInput = nil
    local _holding     = false
    local _barDrag     = false
    local _barInput    = nil
    local _barStart    = nil
    local _barContPos  = nil

    local function _forceReleaseGas()
        _carWKeyDown = false _holding = false _activeInput = nil
        animRelease()
    end

    plate.InputBegan:Connect(function(i)
        local iT = i.UserInputType
        if iT ~= Enum.UserInputType.Touch and iT ~= Enum.UserInputType.MouseButton1 then return end
        _activeInput = i _holding = true _carWKeyDown = true
        if not _invisible then animPress() end
    end)

    UserInputService.InputEnded:Connect(function(i)
        local iT = i.UserInputType
        if iT ~= Enum.UserInputType.Touch and iT ~= Enum.UserInputType.MouseButton1 then return end
        if i ~= _activeInput then return end
        _activeInput = nil _holding = false _carWKeyDown = false
        if not _invisible then animRelease() end
    end)

    bar.InputBegan:Connect(function(i)
        local iT = i.UserInputType
        if iT ~= Enum.UserInputType.Touch and iT ~= Enum.UserInputType.MouseButton1 then return end
        if not _dragUnlock then return end
        _barDrag=true _barInput=i _barStart=i.Position _barContPos=cont.Position
    end)

    UserInputService.InputChanged:Connect(function(i)
        if not _barDrag or not _barInput or not _barStart then return end
        if i.UserInputType ~= Enum.UserInputType.MouseMovement
        and i.UserInputType ~= Enum.UserInputType.Touch then return end
        local delta = i.Position - _barStart
        local newPos = UDim2.new(
            _barContPos.X.Scale, _barContPos.X.Offset + delta.X,
            _barContPos.Y.Scale, _barContPos.Y.Offset + delta.Y)
        cont.Position = newPos
        _carGuiPos    = newPos  -- save so position persists across vehicle enter/exit
    end)

    UserInputService.InputEnded:Connect(function(i)
        if i == _barInput then _barDrag=false _barInput=nil _barStart=nil end
    end)

    task.spawn(function()
        while sg and sg.Parent do
            task.wait(0.5)
            if _holding then
                if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                    _forceReleaseGas()
                end
            end
        end
    end)

    _carMobileGui = sg

end
local function _hideCarBtn()
    if _carMobileGui then
        -- Save position before destroy so it restores on next vehicle entry
        pcall(function()
            local c = _carMobileGui:FindFirstChild("CarCont")
            if c then _carGuiPos = c.Position end
        end)
        _carMobileGui:Destroy()
        _carMobileGui = nil
    end
    _carWKeyDown = false
end

-- ── _findSeat already moved above (before _applyCarSpeed) ──────────────

local function _monitorSeat(seat)
    if not seat:IsA("VehicleSeat") then return end
    seat:GetPropertyChangedSignal("Occupant"):Connect(function()
        local char = LocalPlayer.Character
        if seat.Occupant and seat.Occupant.Parent == char then
            if _carSeat ~= seat then _clearPartCache() end
            _carSeat = seat
            if _carSpeedActive then _showCarBtn() end
        elseif _carSeat == seat then
            -- Reset IMMEDIATELY when leaving vehicle — don't wait for Heartbeat scan
            _carSeat = nil
            _carWKeyDown = false
            _currentCarSpeed = 0
            _clearCarBV()
            _clearPartCache()
            _hideCarBtn()
        end
    end)
end
for _, s in ipairs(workspace:GetDescendants()) do _monitorSeat(s) end
workspace.DescendantAdded:Connect(_monitorSeat)

local function _startCarSpeed()
    if _carSpeedActive then return end
    _carSpeedActive  = true
    _currentCarSpeed = 0  -- reset speed when feature is turned on
    if _findSeat() then _showCarBtn() end
    _carWKeyConn = UserInputService.InputBegan:Connect(function(inp, gpe)
        if gpe then return end
        if inp.KeyCode == Enum.KeyCode.W then _carWKeyDown = true end
    end)
    _carWKeyEndConn = UserInputService.InputEnded:Connect(function(inp)
        if inp.KeyCode == Enum.KeyCode.W then _carWKeyDown = false end
        -- Do NOT immediately destroy BV here → let heartbeat ramp-down first (engine brake)
    end)
    -- Heartbeat runs CONTINUOUSLY (not just when W is held) so deceleration is smooth
    -- Throttle seat scan: workspace:GetDescendants() is expensive if called every frame
    local _seatScanTimer = 0
    local _SEAT_SCAN_INTERVAL = 0.5  -- scan max 2x per second
    _carSpeedConn = RunService.Heartbeat:Connect(function(dt)
        -- Ensure player is inside the vehicle
        if not _carSeat or not _carSeat.Parent then
            -- Throttle scan to avoid lag every frame when outside the car
            _seatScanTimer = _seatScanTimer + dt
            if _seatScanTimer < _SEAT_SCAN_INTERVAL then
                -- Not time to scan yet, just brake if there's still speed
                if _currentCarSpeed > 0 then
                    _currentCarSpeed = math.max(_currentCarSpeed - _CAR_BRAKE_RATE * dt, 0)
                    if _currentCarSpeed <= 0 then _clearCarBV() end
                end
                return
            end
            _seatScanTimer = 0
            _findSeat()
            if not _carSeat then
                _currentCarSpeed = 0
                _clearCarBV()
                return
            end
        else
            _seatScanTimer = 0  -- reset timer when inside the vehicle
        end
        -- If fully stopped and W is not held → no computation needed
        if not _carWKeyDown and _currentCarSpeed <= 0 then
            _clearCarBV()
            return
        end
        pcall(_applyCarSpeed, dt)
    end)
end

local function _stopCarSpeed()
    _carSpeedActive  = false
    _carWKeyDown     = false
    _currentCarSpeed = 0
    _clearCarBV()
    _hideCarBtn()
    if _carSpeedConn   then _carSpeedConn:Disconnect()   _carSpeedConn   = nil end
    if _carWKeyConn    then _carWKeyConn:Disconnect()    _carWKeyConn    = nil end
    if _carWKeyEndConn then _carWKeyEndConn:Disconnect() _carWKeyEndConn = nil end
end

Tabs.Misc:AddSection({ Title = "Car Speed" })
Tabs.Misc:AddToggle("CarSpeed", { Title = "[CAR] Car Speed (Hold W)", Default = false,
    Callback = function(v)
        if v then _startCarSpeed() else _stopCarSpeed() end
        XNotify({ Title = "[CAR] Car Speed",
            Content = v and ("ON — ".. _carSpeedKMH .." km/h, hold W!") or "OFF",
            Duration = 2, Color = v and Color3.fromRGB(40,200,100) or Color3.fromRGB(200,60,60) })
    end
})
Tabs.Misc:AddSlider("CarSpeedSlider", {
    Title = "[CAR] Speed (km/h)", Default = 150, Min = 50, Max = 3000, Rounding = 1,
    Callback = function(v) _carSpeedKMH = v end
})
Tabs.Misc:AddSlider("CarAccelSlider", {
    Title = "[CAR] Acceleration", Default = 22, Min = 1, Max = 2000, Rounding = 1,
    Callback = function(v) _CAR_ACCEL_RATE = v end
})
end -- do: Car Speed block

Tabs.Misc:AddButton({ Title = "[JUMP] Infinite Jump", Callback = function()
    if _G._infiniteJump then
        _G._infiniteJump = false
        XNotify({Title="Infinite Jump",Content="Disabled",Duration=3})
        return
    end
    _G._infiniteJump = true
    if not _G._jumpConn then
        _G._jumpConn = UserInputService.JumpRequest:Connect(function()
            if not _G._infiniteJump then return end
            local char = Players.LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
        end)
    end
    XNotify({Title="Infinite Jump",Content="Enabled!",Duration=3,Color=Color3.fromRGB(80,200,120)})
end })
Tabs.Misc:AddButton({ Title = "[HOME] Tp to Spawn", Callback = function()
    local char = Players.LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then XNotify({Title="Teleport",Content="No character.",Duration=3}) return end
    local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
    if spawn then
        root.CFrame = spawn.CFrame + Vector3.new(0, 5, 0)
        XNotify({Title="Teleport",Content="Teleported to spawn!",Duration=3,Color=Color3.fromRGB(80,200,120)})
    else
        root.CFrame = CFrame.new(0, 10, 0)
        XNotify({Title="Teleport",Content="No spawn found, tp to origin.",Duration=3})
    end
end })
Tabs.Misc:AddButton({ Title = "[LOCK] Anti-AFK", Callback = function()
    if _G._antiAfk then
        XNotify({Title="Anti-AFK", Content="Already active!", Duration=3}) return
    end
    _G._antiAfk = true
    local VirtualUser = game:GetService("VirtualUser")
    -- Use a loop instead of the deprecated Idled event
    task.spawn(function()
        while _G._antiAfk do
            task.wait(60)  -- simulate activity every 60s
            pcall(function()
                VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
                task.wait(0.1)
                VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
            end)
        end
    end)
    XNotify({Title="Anti-AFK", Content="Anti-AFK enabled!", Duration=3, Color=Color3.fromRGB(80,200,120)})
end })
Tabs.Misc:AddButton({ Title = "[LOG] Copy HWID", Callback = function()
    pcall(function()
        local hwid=game:GetService("RbxAnalyticsService"):GetClientId()
        setclipboard(hwid)
        XNotify({Title="HWID Copied",Content=hwid,Duration=4,Color=Color3.fromRGB(110,70,220)})
    end)
end })
Tabs.Misc:AddSection({ Title = "Game" })
Tabs.Misc:AddButton({ Title = "[LOOP] Rejoin Server", Callback = function()
    Window:Dialog({ Title="Rejoin", Content="Rejoin the current server?",
        Buttons={
            { Title="Rejoin", Callback=function()
                game:GetService("TeleportService"):Teleport(game.PlaceId,Players.LocalPlayer)
            end },
            { Title="Cancel", Callback=function() end }
        }
    })
end })
Tabs.Misc:AddButton({ Title = "[STAT] Game Info", Callback = function()
    local info=string.format(
        "Game: %s\nPlace ID: %d\nPlayers: %d/%d\nPing: %dms",
        getRealGameName(), game.PlaceId,
        #Players:GetPlayers(), Players.MaxPlayers,
        math.floor(Players.LocalPlayer:GetNetworkPing()*1000))
    XNotify({Title="Game Info",Content=info,Duration=7,Color=Color3.fromRGB(80,160,255)})
end })
-- ============================================================
--  ANTI-CHEAT DETECTOR
-- ============================================================
do -- AC Detector: scoped to free local slots
local _AC_NAMES = {
    -- Known AC system names
    "byfron","hyperion","easyanticheat","fairplay","vanguard",
    "anticheat","anti_cheat","anticheat_v","acheat","acdetect",
    "anticheat2","anticheatv2","anticheatv3","ac_system","acsystem",
    "acmodule","ac_module","gameprotect","gameprotector",
    "cheatdetect","cheatdetector","exploitdetect","exploitdetector",
    "hackdetect","hackdetector","scriptdetect","scriptdetector",
    "safeguard","safeguard2","guardian","protector","protection",
    "antileak","nohack","antihack","anti_hack","nocheat",
    "antichreat","antiskid","antiexploit","anti_exploit",
    "enforcement","enforcer","integrity","checker","validator",
    "antiaim","antispeed","antifly","antiteleport","antinoclip",
    "anticopy","antispy","antispy2","spychecker","leakdetect",
    "networkcheck","servercheck","gamecheck","clientcheck",
    "remotespy","remotedetect","remoteprotect","remoteguard",
    "krnl_bypass","script_bypass","bypass_detect","bypassdetect",
    "exploitguard","exploitguard2","securitymodule","securitycheck",
    "serverguard","servershield","serverprotect","clientguard",
    -- Common names in popular games
    "mainmodule","main_module","loader","bootstrapper",
    "integrity_check","versioncheck","version_check",
    "flagsystem","flag_system","reportmodule","report_module",
    "playercheck","player_check","movementcheck","movement_check",
    "speedcheck","speed_check","flycheck","fly_check",
    "teleportcheck","teleport_check","noclipcheck","noclip_check",
    "aimcheck","aim_check","aimbot_detect","aimbotdetect",
    "wallhackdetect","wh_detect","espdetect","esp_detect",
    "damagecheck","damage_check","healthcheck","health_check",
    "kickmodule","kick_module","banmodule","ban_module",
    "logmodule","log_module","logger","event_logger",
    "monitor","monitoring","systemmonitor","system_monitor",
    "watcher","watching","playerwatch","player_watch",
    "netwatch","networkwatch","network_watch","packetwatch",
    "datastoreprotect","datastoreguard","datastoresecurity",
    "obfuscated","obfuscation","encrypted","encryption",
    "antidump","anti_dump","dumpprotect","dumpdetect",
    "dexprotect","dex_protect","ironbrew","luraph","prometheus",
    "bytecode","bytecodep","bytecodeprotect",
}

local _AC_REMOTE_NAMES = {
    "report","reportplayer","flag","flagplayer","kick","kickplayer",
    "ban","banplayer","log","logplayer","detect","detected",
    "anticheat","ac","security","check","validate","verify",
    "exploit","exploitdetected","hackdetected","cheatdetected",
    "alert","warning","violation","penalize","punish",
    "serverlog","clientlog","event_ac","ac_event","security_event",
}

local _AC_FOLDER_NAMES = {
    "anticheat","anti_cheat","security","protection","guardian",
    "enforcer","monitor","detector","checker","system",
    "protections","safeguard","integrity","validation",
    "antihack","anti_hack","gameprotect","gameprotection",
    "antiskid","antiexploit","anti_exploit","antileak",
}

local function _acScanGame()
    local found       = {}
    local remotes     = {}
    local scripts_ac  = {}
    local folders_ac  = {}
    local totalScanned = 0

    local function normName(n)
        return tostring(n):lower():gsub("[_%-%.%s]", "")
    end

    local function matchesAC(name, list)
        local n = normName(name)
        for _, pat in ipairs(list) do
            local p = pat:gsub("[_%-%.%s]", "")
            if n == p or n:find(p, 1, true) then
                return true, pat
            end
        end
        return false, nil
    end

    -- Scan entire game tree (client-accessible)
    local targets = {}
    pcall(function()
        for _, svc in ipairs({
            game:GetService("ReplicatedStorage"),
            game:GetService("ReplicatedFirst"),
            game:GetService("Players"),
            game:GetService("CoreGui"),
            game:GetService("StarterGui"),
            game:GetService("StarterPack"),
            game:GetService("StarterPlayerScripts") ~= nil and game:GetService("StarterPlayer"),
            workspace,
        }) do
            if svc then
                pcall(function()
                    for _, v in ipairs(svc:GetDescendants()) do
                        targets[#targets+1] = v
                    end
                end)
            end
        end
        -- LocalPlayer scripts
        pcall(function()
            local lp = game:GetService("Players").LocalPlayer
            if lp then
                for _, v in ipairs(lp:GetDescendants()) do
                    targets[#targets+1] = v
                end
            end
        end)
    end)

    for _, v in ipairs(targets) do
        totalScanned += 1
        pcall(function()
            local className = v.ClassName
            local name      = v.Name

            -- Check Scripts / ModuleScripts
            if className == "Script" or className == "ModuleScript" or className == "LocalScript" then
                local ok, pat = matchesAC(name, _AC_NAMES)
                if ok then
                    scripts_ac[#scripts_ac+1] = {
                        name  = name,
                        class = className,
                        path  = v:GetFullName(),
                        pat   = pat,
                    }
                end
            end

            -- Check RemoteEvents / RemoteFunctions
            if className == "RemoteEvent" or className == "RemoteFunction" or className == "BindableEvent" then
                local ok, pat = matchesAC(name, _AC_REMOTE_NAMES)
                if ok then
                    remotes[#remotes+1] = {
                        name  = name,
                        class = className,
                        path  = v:GetFullName(),
                    }
                end
            end

            -- Check Folders / Models
            if className == "Folder" or className == "Model" or className == "Configuration" then
                local ok, pat = matchesAC(name, _AC_FOLDER_NAMES)
                if ok then
                    folders_ac[#folders_ac+1] = {
                        name  = name,
                        class = className,
                        path  = v:GetFullName(),
                    }
                end
            end
        end)
    end

    -- Deduplicate paths
    local function dedup(t)
        local seen, out = {}, {}
        for _, v in ipairs(t) do
            if not seen[v.path] then seen[v.path]=true out[#out+1]=v end
        end
        return out
    end
    scripts_ac = dedup(scripts_ac)
    remotes    = dedup(remotes)
    folders_ac = dedup(folders_ac)

    return {
        scripts   = scripts_ac,
        remotes   = remotes,
        folders   = folders_ac,
        scanned   = totalScanned,
    }
end

local function _acFormatResults(r)
    local lines = {}
    local totalHits = #r.scripts + #r.remotes + #r.folders

    if totalHits == 0 then
        lines[#lines+1] = "[DONE] No anti-cheat detected"
        lines[#lines+1] = "[#] Scanned: " .. r.scanned .. " objects"
        lines[#lines+1] = ""
        lines[#lines+1] = "[!] Not a 100% guarantee"
        lines[#lines+1] = "Server-side AC cannot be detected"
        return table.concat(lines, "\n"), false
    end

    lines[#lines+1] = "[!] ANTI-CHEAT DETECTED!"
    lines[#lines+1] = string.format("[#] Total hits: %d  |  Scanned: %d", totalHits, r.scanned)
    lines[#lines+1] = ""

    if #r.scripts > 0 then
        lines[#lines+1] = "── Scripts AC (" .. #r.scripts .. ") ──"
        for i, s in ipairs(r.scripts) do
            if i > 4 then lines[#lines+1] = "   ... +" .. (#r.scripts - 4) .. " more" break end
            local tag = s.class == "LocalScript" and "[L]" or s.class == "ModuleScript" and "[M]" or "[S]"
            lines[#lines+1] = tag .. " " .. s.name
            lines[#lines+1] = "   " .. s.path:sub(1, 55)
        end
        lines[#lines+1] = ""
    end

    if #r.remotes > 0 then
        lines[#lines+1] = "── Remotes AC (" .. #r.remotes .. ") ──"
        for i, s in ipairs(r.remotes) do
            if i > 3 then lines[#lines+1] = "   ... +" .. (#r.remotes - 3) .. " more" break end
            lines[#lines+1] = "[R] " .. s.name
            lines[#lines+1] = "   " .. s.path:sub(1, 55)
        end
        lines[#lines+1] = ""
    end

    if #r.folders > 0 then
        lines[#lines+1] = "── Folders AC (" .. #r.folders .. ") ──"
        for i, s in ipairs(r.folders) do
            if i > 3 then lines[#lines+1] = "   ... +" .. (#r.folders - 3) .. " more" break end
            lines[#lines+1] = "[F] " .. s.name
            lines[#lines+1] = "   " .. s.path:sub(1, 55)
        end
    end

    return table.concat(lines, "\n"), true
end

Tabs.Misc:AddSection({ Title = "Security" })
Tabs.Misc:AddButton({ Title = "[>>] Anti-Cheat Detector", Callback = function()
    XShowModal({
        Title    = "Anti-Cheat Detector",
        Icon     = "[>>]",
        Content  = "◌  Scanning game...\nPlease wait...",
        Progress = 0,
    })
    task.spawn(function()
        -- Progress animation during scan
        local scanDone   = false
        local fakeProg   = 0
        task.spawn(function()
            while not scanDone do
                fakeProg = math.min(fakeProg + 0.04, 0.85)
                XUpdateModal({ Progress = fakeProg })
                task.wait(0.12)
            end
        end)

        local results = _acScanGame()
        scanDone = true

        local text, found = _acFormatResults(results)
        local totalHits   = #results.scripts + #results.remotes + #results.folders

        XUpdateModal({
            Content  = text,
            Progress = 1,
        })

        task.wait(0.3)
        XCloseModal()

        -- Save to file (optional)
        pcall(function()
            local fname = DATA .. "/ac_scan_" .. tostring(os.time()):sub(-6) .. ".txt"
            local header = "=== Xinnz AC Scan | " .. getRealGameName() .. " | " .. safeDate() .. " ===\n\n"
            writefile(fname, header .. text)
        end)

        -- Short notification
        if found then
            XNotify({
                Title    = "[!] Anti-Cheat Detected",
                Content  = string.format(
                    "%d scripts · %d remotes · %d folders\nBe careful using exploit features!",
                    #results.scripts, #results.remotes, #results.folders),
                Duration = 8,
                Color    = Color3.fromRGB(240, 160, 30),
            })
        else
            XNotify({
                Title    = "[DONE] No Anti-Cheat Detected",
                Content  = "[#] Scanned " .. results.scanned .. " objects\n[!] Not a 100% guarantee",
                Duration = 5,
                Color    = Color3.fromRGB(40, 200, 100),
            })
        end
    end)
end })

Tabs.Misc:AddButton({ Title = "[FILE] View Last Scan Result", Callback = function()
    local latest, latestTime = nil, 0
    pcall(function()
        for _, f in ipairs(listfiles(DATA)) do
            if f:match("ac_scan_") then
                local t = 0
                pcall(function() if filemodifiedtime then t = filemodifiedtime(f) end end)
                if t >= latestTime then latestTime = t latest = f end
            end
        end
    end)
    if latest then
        local content = "?"
        pcall(function() content = readfile(latest) end)
        XShowModal({
            Title    = "Last Scan Result",
            Icon     = "[FILE]",
            Content  = content:sub(1, 500),
            Progress = 1,
        })
        do local _autoCloseToken = _modalToken; task.delay(10, function() if _modalToken == _autoCloseToken then XCloseModal() end end) end
    else
        XNotify({
            Title   = "[FILE] No Scan Yet",
            Content = "Run the Anti-Cheat Detector first!",
            Duration = 3,
        })
    end
end })
-- ============================================================
-- ============================================================
task.spawn(function()
    task.wait(5)
    refreshInfoTab()
end)
pcall(function() Window:SelectTab(Tabs.Main) end)
refreshInfoTab()

-- Fade out & stop key music now that UI is loaded
task.spawn(function()
    for i = 14, 0, -1 do
        if _keyMusic then _keyMusic.Volume = (i / 14) * 0.35 end
        task.wait(0.06)
    end
    pcall(function() _keyMusic:Stop() _keyMusic:Destroy() end)
end)
XNotify({
    Title   = "◆ Xinnz Hub v1.5 Loaded",
    Content = "Game: "..tostring(getRealGameName()).."\nFormat: "..tostring(CFG.OutputFormat).."\nRightCtrl = Toggle UI",
    Duration = 6,
    Color   = Color3.fromRGB(110, 70, 220)
})
end -- do: AC Detector
if CFG.BackupEnabled then startScheduler() end
print("◆ Xinnz Hub v1.5 loaded — discord.gg/gsteVPKnZ")

