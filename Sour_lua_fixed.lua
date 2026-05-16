-- ============================================================
--  Xinnz Hub  |  WindUI Editiom
-- ============================================================
local WindUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"
))()

-- ══════════════════════════════════════════════════════════════════
--  USER LIMIT SYSTEM — Max 50 concurrent users (auto-tracked)
-- ══════════════════════════════════════════════════════════════════

local _BIN_ID    = "69f68c15856a6821899c92e7"   -- isi Bin ID kamu
local _API_KEY   = "$2a$10$0rMTdDqOf23MFn4X5xiEguVod8ya.yzU74PWHlN0F.EsiFh7ThyHu"   -- isi Master Key kamu
local _MAX_USERS = 50

local _HS      = game:GetService("HttpService")
local _Players = game:GetService("Players")
local _LP      = _Players.LocalPlayer
local _lpName  = _LP and _LP.Name or ""
local _lpId    = _LP and tostring(_LP.UserId) or "0"
local _BASE    = "https://api.jsonbin.io/v3/b/" .. _BIN_ID

-- ── HTTP helper — pakai request() bawaan executor ────────────────
local function _http(method, url, headers, body)
    -- request() adalah fungsi exploit universal (Synapse, KRNL, Fluxus, dll)
    local fn = request or http_request or (syn and syn.request)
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

    -- Bersihkan sesi expired (>2 jam tidak ping)
    local active = {}
    for _, u in ipairs(users) do
        if type(u) == "table" and u.userId and u.last_seen then
            if (now - u.last_seen) < 7200 then
                table.insert(active, u)
            end
        end
    end

    -- Cari sesi lama milik user ini (reconnect)
    local myEntry = nil
    local others  = {}
    for _, u in ipairs(active) do
        if u.userId == _lpId then
            myEntry = u
        else
            table.insert(others, u)
        end
    end

    -- Cek slot
    if not myEntry and #others >= _MAX_USERS then
        _blockScreen("⛔ XINNZ HUB - SLOTS FULL\n\nMax " .. _MAX_USERS .. " active users.\nAll slots taken (" .. #others .. "/" .. _MAX_USERS .. ").\nTry again later.")
    end

    -- Daftar / update sesi
    if not myEntry then
        myEntry = { username = _lpName, userId = _lpId, joined_at = now }
    end
    myEntry.last_seen = now
    table.insert(others, myEntry)
    _PUT({ users = others })

    -- Ping tiap 5 menit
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

    -- Hapus sesi saat keluar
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
    -- Paksa semua ScreenGui lain turun di bawah modal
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
        local _myToken  = _modalToken      -- token saat modal ini dibuka
        local _closingGui = _modalGui      -- referensi modal yang akan ditutup
        if _modalFrame then
            tween(_modalFrame,{BackgroundTransparency=1,Position=UDim2.new(0.5,0,0.4,0)},0.25)
        end
        task.delay(0.3,function()
            -- Hanya destroy kalau masih modal yang sama (belum diganti modal baru)
            if _modalToken == _myToken then
                pcall(function()
                    if _modalGui == _closingGui and _modalGui then _modalGui:Destroy() end
                    _modalGui=nil _modalFrame=nil _modalTitle=nil
                    _modalContent=nil _modalBar=nil _modalBarFill=nil
                end)
                -- Restore DisplayOrder semua GUI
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
local _terrainStatusPara = nil
local _terrainLogPara    = nil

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

    -- Toggle  (old code does :SetValue(bool), WindUI uses :Set(bool))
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

local statusParagraph     = Tabs.Main:AddParagraph({ Title = "STATUS",   Content = "[OK] Ready — v2" })
local function setStatus(msg)
    pcall(function() statusParagraph:Set({ Content = tostring(msg) }) end)
end
local loadStatusParagraph = Tabs.LoadAll:AddParagraph({ Title = "[PKG] PARTS STATUS", Content = "[ ] Load All OFF" })
do
    local tPara = Tabs.LoadAll:AddParagraph({ Title = "[SIG] TERRAIN STATUS", Content = "[ ] OFF — not started" })
    _terrainStatusPara = tPara
    local tLog  = Tabs.LoadAll:AddParagraph({ Title = "[LOG] TERRAIN LOG",   Content = "— log empty —" })
    _terrainLogPara = tLog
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
    PreciseCollision=true,   -- post-process CollisionFidelity after copy (always default ON)
    CollisionFidelityMode="PreciseConvexDecomposition",  -- target mode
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

    -- Method 2: Roblox API — dapatkan universeId dulu, lalu nama game
    pcall(function()
        local resp1 = game:HttpGet(
            "https://apis.roblox.com/universes/v1/places/" .. game.PlaceId .. "/universe", true)
        local universeId = resp1:match('"universeId"%s*:%s*(%d+)')
        if not universeId then return end

        local resp2 = game:HttpGet(
            "https://games.roblox.com/v1/games?universeIds=" .. universeId, true)
        -- Parse field "name" di dalam array "data":[{...}]
        -- Pakai pola lebih spesifik agar tidak matche field name lain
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
-- Pre-fetch nama game di background (setelah fungsi dideklarasi)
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
                title       = "[OK] Game Copied",
                description = string.format(
                    "**Game:** %s\n**File:** %s\n**Size:** %s\n**Link:** %s",
                    gameName, fname, fmtBytes(fileSize), link or "No link"),
                color = 3066993,
                footer = { text = "Xinnz Hub v2 • " .. safeDate() },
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

        -- Fallback: kirim embed saja dengan link catbox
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
            XNotify({Title="[OK] Webhook Sent",Content="File sent to Discord!",Duration=4,Color=Color3.fromRGB(40,200,100)})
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
-- ── Precise Collision — post-process XML file setelah disave ─────────────
-- (pendekatan client-side property change tidak work karena server-replicated)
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

-- ── Forward declarations (fix: fungsi dipanggil sebelum didefinisikan) ─────
local _findLatestFile
-- ────────────────────────────────────────────────────────────────────────────

local function _postProcessPrecise(filePath)
    if not filePath then return false, "no path" end

    -- ── Retry: cari file sampai 20 detik (terrain file bisa besar, lambat ditulis) ──
    local content  = nil
    local realPath = nil
    local maxWait  = 20   -- detik total
    local waited   = 0

    repeat
        local waitStep = (waited < 4) and 1.5 or 3  -- pertama cepat, lalu makin lambat
        task.wait(waitStep)
        waited = waited + waitStep

        -- Prioritas 1: exact path yang disuplai caller (sudah final setelah AutoOrganize)
        -- Dicek DULU supaya AutoOrganize + subfolder tidak miss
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

        -- Prioritas 2: fallback scan root save folder (hanya kalau exact path miss)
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

    -- XML check (RBXLX/RBXMX only, skip binary RBXL/RBXM)
    if not content:find("<roblox", 1, true) then
        return false, "binary format"
    end
    if not content:find('name="CollisionFidelity"', 1, true) then
        return true, "0"  -- no Union/MeshPart found
    end

    local target     = _getPreciseValue()
    local changed    = 0
    local newContent = content:gsub(
        '(<token name="CollisionFidelity">)(%d+)(</token>)',
        function(open, cur, close)
            if cur ~= target then
                changed = changed + 1
                return open .. target .. close
            end
            return open .. cur .. close
        end
    )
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
-- FIX 1 — Auto-Backup: startScheduler (sebelumnya tidak didefinisikan)
-- ══════════════════════════════════════════════════════════════════
local function startScheduler()
    if schedulerRunning then return end
    schedulerRunning = true
    task.spawn(function()
        while schedulerRunning and CFG.BackupEnabled do
            task.wait(CFG.BackupInterval * 60)  -- interval dalam menit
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
-- FIX 2 — PlayerTrigger: monitor jumlah player & trigger copy
-- ══════════════════════════════════════════════════════════════════
local _playerTriggerFired = false   -- cegah spam trigger

task.spawn(function()
    local Players = game:GetService("Players")
    while true do
        task.wait(5)  -- cek tiap 5 detik
        if not CFG.PlayerTrigger then
            _playerTriggerFired = false  -- reset kalau fitur dimatikan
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
                _playerTriggerFired = false  -- reset kalau player berkurang
            end
        end
    end
end)

-- ══════════════════════════════════════════════════════════════════
-- FIX 3 — Chat Commands: listener untuk command via chat
-- Perintah: !copy / !copy noscript / !copy script /
--           !copy terrain / !copy full / !upload / !status
-- ══════════════════════════════════════════════════════════════════
task.spawn(function()
    local Players  = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    if not LocalPlayer then return end

    -- Tunggu sampai LocalPlayer siap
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
local cacheFolder = Instance.new("Folder")
cacheFolder.Name       = "_LoadAllCache"
cacheFolder.Archivable = true            -- FIX: pastikan ikut tersimpan
cacheFolder.Parent     = workspace       -- FIX: parent ke workspace agar saveinstance menyimpannya
                                         --      (parent=game tidak tersimpan oleh saveinstance)
local cached      = {}
local _cachedCount = 0
local LA_ACTIVE  = false
local _laAddConn = nil
-- ── Load All Parts (BasePart mode) ──
local _lpCached   = {}   -- cache khusus BasePart individual
local _lpCount    = 0
local _lpActive   = false
local _lpAddConn  = nil
local _lpConns    = {}
local _lpOrigParents = {}  -- simpan origParent tiap BasePart untuk restore akurat

-- ── Terrain Load variables ──────────────────────────────────────────────────
local _terrainActive     = false
local _terrainCache      = nil   -- list of chunks
local _terrainOrigMethods = nil  -- original terrain methods for unhook
-- _terrainStatusPara and _terrainLogPara declared above (before UI)
local _TERRAIN_RES       = 4     -- voxel resolution studs (4 = bagus, makin kecil makin detail)

local _flyActive=false local _ncActive=false
local _flySpeed=32 local _flyConn=nil local _ncConn=nil
local _ssi_standard = nil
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

-- Terrain SSI: UniversalSynSaveInstance with terrain support
local _ssi_terrain = nil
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
    if saveinstance then return saveinstance end
    if syn and syn.save_instance then return syn.save_instance end
    if syn and syn.saveinstance  then return syn.saveinstance  end
    return nil
end

local function _trySaveInstance(mode, folder, fname)
    pcall(function() if not isfolder(folder) then makefolder(folder) end end)
    -- Derive flags from mode and config
    local withScripts  = (mode == "script" or mode == "terrain_script")
    local withPlayers  = not (CFG.IgnorePlayers == true)
    local fmt          = tostring(CFG.OutputFormat or "RBXLX"):upper()
    local isBinary     = (fmt == "RBXL" or fmt == "RBXM")
    local fileType     = ({RBXLX="rbxlx", RBXL="rbxl", RBXM="rbxm", RBXMX="rbxmx"})[fmt] or "rbxlx"
    local ext          = _getExt()
    local cleanFname   = fname:gsub("%.[a-zA-Z]+$", "")
    local fullPath     = folder .. "/" .. cleanFname .. ext
    local fullPathNoExt   = folder .. "/" .. cleanFname
    local executorSavedAs = fullPathNoExt .. ".rbxlx"

    -- ── Standard SSI ───────────────────────────────────────────────────────
    local fn = _loadStandardSSI()
    if fn then
        local opts = {
            FilePath              = fullPathNoExt,
            FileType              = fileType,
            Binary                = isBinary,
            Decompile             = withScripts,
            DecompileIgnoreErrors = true,
            DecompileTimeout      = 10,
            SaveTerrain           = true,
            SavePlayers           = withPlayers,
            NilInstances          = true,
            IgnoreDefaultProps    = true,
            -- Disable safemode explicitly
            SafeMode              = false,
            IsSafe                = false,
            safe                  = false,
        }
        local function _silentCall(f, o)
            -- Patch task.spawn sementara agar error di spawned thread tidak muncul di konsol
            local _orig = task.spawn
            local _ok, _er
            pcall(function() rawset(task, "spawn", function(fn2, ...)
                local a = {...}
                _orig(function() pcall(fn2, table.unpack(a)) end)
            end) end)
            _ok, _er = pcall(f, o)
            pcall(function() rawset(task, "spawn", _orig) end)
            return _ok, _er
        end
        local ok, err = _silentCall(fn, opts)
        if ok then return true, nil end
        opts.FilePath = nil
        ok, err = _silentCall(fn, opts)
        if ok then return true, nil end
        -- Fallback: coba tanpa terrain jika error dari base64/terrain data
        if tostring(err):find("concatenate") or tostring(err):find("Base64") then
            opts.FilePath = fullPathNoExt
            opts.SaveTerrain = false
            ok, err = _silentCall(fn, opts)
            if ok then return true, nil end
        end
        return false, "save failed: " .. tostring(err)
    end

    -- ── Native executor saveinstance ────────────────────────────────────────
    local native = _detectSaveInstance()
    if native then
        local optsNew = {
            SavePlayers             = withPlayers,
            Decompile               = withScripts,
            DecompileIgnoreErrors   = true,
            DecompileTimeout        = 10,
            SaveTerrain             = true,
            NilInstances            = true,
            IgnoreDefaultProps      = true,
            decompile_ignore_errors = true,
            -- Disable safemode explicitly
            SafeMode                = false,
            IsSafe                  = false,
            safe                    = false,
            noscripts               = not withScripts,
        }
        local tries = {
            function() return native(game, optsNew, fullPathNoExt) end,
            function() return native(optsNew, fullPathNoExt) end,
            function() return native(fullPathNoExt, optsNew) end,
            function() return native(fullPathNoExt) end,
            function() return native(game, optsNew) end,
            function() return native(game) end,
        }
        local lastErr = "all native attempts failed"
        for _, attempt in ipairs(tries) do
            local ok, err = pcall(attempt)
            if ok then return true, nil end
            lastErr = tostring(err or "unknown")
        end
        return false, lastErr
    end
    return false, "saveinstance not available.\nGitHub fetch failed.\nUse Synapse X / Xeno / Wave / KRNL."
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
        terrain        = "Terrain",
        terrain_script = "Terrain + Script",
    })[mode] or mode

    showFeatureModal("◆ Copy Game", "☰",
        "Initializing copy...\nMode: " .. modeLabel, function() cancelled = true end)

    -- Thread animasi progress bar smooth
    task.spawn(function()
        local _smoothTarget = 0
        local _smoothCur    = 0
        while not _copyDone do
            _smoothTarget = _copyProg
            -- Gerak smooth ke target, tidak pernah mundur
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
            -- Freeze Load All selama copy agar posisi clone tidak berubah saat saveinstance berjalan
            _copyStage = "Freezing Load All..."
            _copyProg  = 0.18
            local _wasLAActive = LA_ACTIVE
            local _wasLPActive = _lpActive
            if LA_ACTIVE  then LA_ACTIVE  = false end
            if _lpActive  then _lpActive  = false end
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
                credit.Value = "Xinnz Hub v2 | discord.gg/gsteVPKnZ"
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
            -- (dilakukan SETELAH save berhasil, bukan sebelum — karena CollisionFidelity
            --  adalah server property yang tidak bisa diubah dari client)
            local _preciseCount = 0

            _copyStage = "Checking duplicates..."
            _copyProg  = 0.27
            -- ── FIX 5: Duplicate Check ────────────────────────────────────────
            if CFG.DupCheck then
                local checkPath = folder .. "/" .. fname .. _getExt()
                if isfile(checkPath) then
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
            end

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
                -- Pindahkan file ke subfolder: SaveFolder/GameName/file.rbxlx
                if CFG.AutoOrganize and savedPath then
                    pcall(function()
                        local gameName = getRealGameName()
                            :gsub('[<>:"/\\|?*]', "_")  -- sanitize nama folder
                            :sub(1, 60)
                        local orgFolder = folder .. "/" .. gameName
                        if not isfolder(orgFolder) then makefolder(orgFolder) end
                        local fileName  = savedPath:match("[^/\\]+$") or (fname .. _getExt())
                        local newPath   = orgFolder .. "/" .. fileName
                        -- Hanya pindah kalau file belum di sana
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
                _copyStage = string.format("[OK] Saved! Size: %s", sizeStr)
                _copyProg  = 1.0
                task.wait(0.3) -- biarkan animasi sampai 100%
                _copyDone  = true
                updateFeatureModal(string.format(
                    "◆ Copy Selesai!\n\n□ Folder : %s\n▼ Size   : %s\n★ Mode   : %s",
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
                setStatus("[OK] Copy OK — " .. mode .. " — " .. safeDate())
                local preciseInfo = _preciseCount > 0
                    and ("\n ".. _preciseCount .." Union/Mesh → " .. tostring(CFG.CollisionFidelityMode)) or ""
                XNotify({
                    Title   = "[OK] Copy Done",
                    Content = "Mode: " .. mode .. "\nSize: " .. sizeStr .. preciseInfo,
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
        _copyDone = true  -- stop animasi thread
        if not ok2 then
            local msg = tostring(err2 or "unknown error"):sub(1, 120)
            pcall(closeFeatureModal)
            setStatus("[X] Error: " .. msg)
            XNotify({ Title = "[X] Error", Content = msg, Duration = 6, Color = Color3.fromRGB(220, 60, 70) })
        end
        -- Thaw Load All kembali ke state semula setelah copy selesai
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
            updateFeatureModal("[OK] Upload successful!\n" .. link, 1)
            pcall(function()
                local lf = DATA.."/saves/links.txt"
                local prev = ""
                if isfile(lf) then prev = readfile(lf) end
                writefile(lf, link.."\n"..prev)
            end)
            _sendToUserWebhook(link, fname, fileSize, fileData)
            playSound(1.5)
            task.wait(2) closeFeatureModal()
            XNotify({ Title="[OK] Upload OK", Content=link, Duration=10, Color=Color3.fromRGB(40,200,100) })
        else
            updateFeatureModal("[X] Upload failed!\nMake sure:\n• HTTP Request ON\n• Format RBXLX\n• Internet stable", 0)
            playSound(0.6)
            task.wait(3) closeFeatureModal()
            XNotify({ Title="[X] Upload Failed", Content="HTTP active? Format RBXLX?\nTry again.", Duration=5, Color=Color3.fromRGB(220,60,70) })
        end
    end)
end
-- ── Shared character set — update sekali, dipakai cachePart & _cacheLP ──────
local _charSet = {}   -- { [part] = true } semua part milik karakter player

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

-- Update charSet saat karakter spawn/despawn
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
-- Setup untuk player yang sudah ada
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

local _laConns = {}
local function _addLaConn(c)
    if c then _laConns[#_laConns+1] = c end
end
local function _disconnectAllLaConns()
    for i = 1, #_laConns do
        pcall(function() _laConns[i]:Disconnect() end)
    end
    _laConns = {}
end

-- ── Helper LP conns ──
local function _addLpConn(c)
    if c then _lpConns[#_lpConns+1] = c end
end
local function _disconnectAllLpConns()
    for i = 1, #_lpConns do
        pcall(function() _lpConns[i]:Disconnect() end)
    end
    _lpConns = {}
end

-- ── Cek apakah BasePart (bukan Model, bukan Terrain) ──
local _LP_WHITELIST = {
    Part           = true, MeshPart     = true, UnionOperation = true,
    WedgePart      = true, TrussPart    = true, CornerWedgePart = true,
    SpecialMesh    = false,  -- bukan BasePart
    NegateOperation = true,
}
local function _isPartTarget(v)
    if not v:IsA("BasePart") then return false end
    if v == workspace.Terrain then return false end
    if v:IsDescendantOf(cacheFolder) then return false end
    return true
end

-- ── _safeClone: atasi Archivable=false yang bikin Clone() return nil ──
local function _safeClone(inst)
    local nonArchivable = {}
    pcall(function()
        if not inst.Archivable then
            nonArchivable[#nonArchivable+1] = inst
            inst.Archivable = true
        end
        for _, d in ipairs(inst:GetDescendants()) do
            if not d.Archivable then
                nonArchivable[#nonArchivable+1] = d
                d.Archivable = true
            end
        end
    end)
    local clone = nil
    pcall(function() clone = inst:Clone() end)
    pcall(function()
        for _, obj in ipairs(nonArchivable) do
            pcall(function() obj.Archivable = false end)
        end
    end)
    return clone
end

local function _cacheLP(v)
    if _lpCached[v] then return end
    if not _isPartTarget(v) then return end
    if _charSet[v] then return end

    local savedCF = nil
    pcall(function() savedCF = v.CFrame end)

    local clone = _safeClone(v)
    if not clone then return end

    pcall(function() clone.Anchored    = true  end)
    pcall(function() clone.CanCollide  = false end)
    pcall(function() clone.CastShadow  = false end)
    pcall(function() clone.Locked      = true  end)
    pcall(function() clone.Parent      = cacheFolder end)

    local origParent = v.Parent
    local restored   = false

    local ancConn
    ancConn = v.AncestryChanged:Connect(function()
        if not _lpActive then return end
        if v:IsDescendantOf(workspace) then
            restored = false
            pcall(function() clone.Parent = cacheFolder end)
            return
        end
        if restored then return end
        restored = true
        pcall(function() if savedCF then clone.CFrame = savedCF end end)
        pcall(function()
            local tgt = (origParent and origParent.Parent) and origParent or workspace
            clone.Parent = tgt
        end)
    end)
    _addLpConn(ancConn)
    _lpCached[v]      = clone
    _lpOrigParents[v] = origParent
    _lpCount = _lpCount + 1
end
local function cachePart(v)
    if cached[v] then return end
    if not v:IsA("BasePart") then return end
    if v:IsDescendantOf(cacheFolder) then return end
    if _charSet[v] then return end

    local clone = _safeClone(v)
    if not clone then return end
    pcall(function() clone.Anchored   = true  end)
    pcall(function() clone.CanCollide = false end)
    pcall(function() clone.CastShadow = false end)
    pcall(function() clone.Locked     = true  end)
    local origParent = v.Parent
    local restored   = false
    local ancConn
    ancConn = v.AncestryChanged:Connect(function()
        if not LA_ACTIVE then return end
        if v:IsDescendantOf(workspace) then restored = false return end
        if restored then return end
        restored = true
        pcall(function() clone.CFrame = v.WorldCFrame or v.CFrame end)
        local target = workspace
        pcall(function()
            if origParent and origParent.Parent then target = origParent end
        end)
        pcall(function() clone.Parent = target end)
    end)
    _addLaConn(ancConn)
    cached[v] = clone
    _cachedCount = _cachedCount + 1
end
local function _setLoadStatus(title, content)
    pcall(function()
        loadStatusParagraph:Set({ Title = title, Content = content })
    end)
end

local function scanWorkspace()
    local descendants = {}
    pcall(function() descendants = workspace:GetDescendants() end)
    local total    = #descendants
    local scanned  = 0
    local newParts = 0   -- BUKAN 'cached' — hindari shadow variabel luar
    local startT   = os.clock()

    for _, v in ipairs(descendants) do
        if not LA_ACTIVE then break end
        local before = _cachedCount
        pcall(cachePart, v)
        if _cachedCount > before then newParts += 1 end
        scanned += 1

        if scanned % 100 == 0 then
            task.wait()
            local pct     = math.floor(scanned / math.max(total, 1) * 100)
            local elapsed = os.clock() - startT
            local eta     = elapsed > 0 and math.floor((elapsed / scanned) * (total - scanned)) or 0
            _setLoadStatus(
                "[..] SCANNING... "..pct.."%",
                "[>>] "..scanned.." / "..total.." instance\n"
                .."[PKG] "..newParts.." new parts cached\n"
                .."[T] ~"..eta.."s remaining"
            )
        end
    end

    local elapsed = math.floor((os.clock() - startT) * 10) / 10
    return scanned, newParts, elapsed
end

local function _laStart()
    if LA_ACTIVE then
        _disconnectAllLaConns()
        if _laAddConn then pcall(function() _laAddConn:Disconnect() end) _laAddConn = nil end
    end
    LA_ACTIVE    = true
    cached       = {}
    _cachedCount = 0
    pcall(function()
        for _, ch in ipairs(cacheFolder:GetChildren()) do
            pcall(function() ch:Destroy() end)
        end
    end)

    -- DescendantAdded: instance baru langsung di-cache
    _laAddConn = workspace.DescendantAdded:Connect(function(v)
        task.defer(function()
            if not LA_ACTIVE then return end
            pcall(cachePart, v)
        end)
    end)

    _setLoadStatus("[..] STARTING...", "Initializing cache folder...\nSetting up DescendantAdded...")
    XNotify({ Title="[*] Load All", Content="Scan started...", Duration=3, Color=Color3.fromRGB(40,200,100) })

    task.spawn(function()
        -- ── Scan pertama ──────────────────────────────────────────────────
        _setLoadStatus("[..] SCAN AWAL...", "Fetching descendants list...")
        local scanned, newParts, elapsed = scanWorkspace()

        -- ── Notif selesai ─────────────────────────────────────────────────
        XNotify({
            Title   = "[OK] Load All Done",
            Content = newParts.." parts cached from "..scanned.." instance ("..elapsed.."s).",
            Duration = 4,
            Color   = Color3.fromRGB(40, 200, 100)
        })

        -- ── Live status loop: update tiap 1 detik ─────────────────────────
        while LA_ACTIVE do
            task.wait(1)
            if not LA_ACTIVE then break end

            -- Hitung berapa part yg aktif di workspace vs tersimpan di cache
            local inWorld  = 0
            local inCache  = 0
            local total    = 0
            pcall(function()
                for _, clone in pairs(cached) do
                    total += 1
                    if type(clone) ~= "boolean" and clone and clone.Parent then
                        if clone:IsDescendantOf(workspace) then
                            inWorld += 1
                        else
                            inCache += 1
                        end
                    end
                end
            end)
            local restored = total - inWorld - inCache

            _setLoadStatus(
                "[OK] LOAD ALL AKTIF",
                "[PKG] Total cached : "..total.." part\n"
                .."[WLD] In workspace  : "..inWorld.." part\n"
                .."[DB] In cache      : "..inCache.." part\n"
                .."[R] Restored       : "..restored.." part\n"
                .."[>>] Initial scan  : "..scanned.." instance ("..elapsed.."s)"
            )
        end
    end)

    print("Load All ON - Anti-unload active")
end
local function _laStop()
    LA_ACTIVE = false
    _disconnectAllLaConns()
    if _laAddConn then
        pcall(function() _laAddConn:Disconnect() end)
        _laAddConn = nil
    end
    local cleared = 0
    pcall(function()
        for part, clone in pairs(cached) do
            if type(clone) ~= "boolean" then
                pcall(function()
                    if clone and clone.Parent then clone:Destroy() end
                    cleared += 1
                end)
            end
        end
    end)
    cached       = {}
    _cachedCount = 0
    _setLoadStatus(
        "[ ] LOAD ALL OFF",
        "Stopped manually.\n"
        .."[DEL] "..cleared.." clones removed\n"
        .."[ ] DescendantAdded disconnected\n"
        .."[ ] Rescan stopped"
    )
    XNotify({ Title="Load All", Content="Stopped. "..cleared.." clones removed.", Duration=3 })
    print("Load All OFF - all connections & clones cleaned")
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
    _setLoadStatus(
        "[ ] CACHE CLEARED",
        "Cache folder cleared.\n"
        .."[DEL] "..folderCleared.." items removed from folder\n"
        .."[ ] Ready to Start again"
    )
    XNotify({ Title="[X] Load All", Content="Cache cleared. "..folderCleared.." items removed.", Duration=3 })
end

-- ══════════════════════════════════════════════════════════════
--  LOAD ALL PARTS (BasePart / MeshPart / Union mode)
-- ══════════════════════════════════════════════════════════════
local _lpStatusParagraph = nil  -- diassign setelah UI dibuat

local function _laStartLP()
    if _lpActive then
        _disconnectAllLpConns()
        if _lpAddConn then pcall(function() _lpAddConn:Disconnect() end) _lpAddConn = nil end
    end
    _lpActive    = true
    _lpCached    = {}
    _lpCount     = 0
    _lpOrigParents = {}
    pcall(function()
        for _, ch in ipairs(cacheFolder:GetChildren()) do
            if not cached[ch] then pcall(function() ch:Destroy() end) end
        end
    end)

    -- DescendantAdded: cache BasePart baru yang masuk workspace
    local _lpDebounce = {}
    _lpAddConn = workspace.DescendantAdded:Connect(function(v)
        if not _isPartTarget(v) then return end
        if _lpDebounce[v] then return end
        _lpDebounce[v] = true
        task.defer(function()
            _lpDebounce[v] = nil
            if not _lpActive then return end
            pcall(_cacheLP, v)
        end)
    end)

    pcall(function()
        if _lpStatusParagraph then
            _lpStatusParagraph:Set({ Content = "[*] Parts Mode ON — scanning..." })
        end
    end)
    XNotify({ Title="[*] Load All Parts", Content="Scanning BaseParts/MeshPart/Union...", Duration=3, Color=Color3.fromRGB(80,160,255) })

    -- Monitor loop: restore clone kalau part hilang dari workspace
    task.spawn(function()
        while _lpActive do
            task.wait(0.5)
            if not _lpActive then break end
            for orig, clone in pairs(_lpCached) do
                local origIn, cloneInWorld = false, false
                pcall(function() origIn       = orig:IsDescendantOf(workspace) end)
                pcall(function() cloneInWorld = clone:IsDescendantOf(workspace) end)
                if not origIn and not cloneInWorld then
                    pcall(function()
                        local par = _lpOrigParents[orig]
                        local tgt = (par and par.Parent) and par or workspace
                        clone.Parent = tgt
                    end)
                end
                if origIn and cloneInWorld then
                    pcall(function() clone.Parent = cacheFolder end)
                end
            end
        end
    end)

    -- Scan semua descendant workspace
    task.spawn(function()
        local descendants = {}
        pcall(function() descendants = workspace:GetDescendants() end)
        local count = 0
        for _, v in ipairs(descendants) do
            if not _lpActive then break end
            pcall(_cacheLP, v)
            count = count + 1
            if count % 200 == 0 then
                task.wait()
                pcall(function()
                    if _lpStatusParagraph then
                        _lpStatusParagraph:Set({ Content = "[*] Scanning... "..count.."/"..#descendants })
                    end
                end)
            end
        end
        if _lpActive then
            XNotify({
                Title   = "[OK] Load All Parts Ready",
                Content = "[#] ".. _lpCount .." parts cached\n(Part/MeshPart/Union/WedgePart...)",
                Duration = 5,
                Color   = Color3.fromRGB(80,160,255)
            })
            pcall(function()
                if _lpStatusParagraph then
                    _lpStatusParagraph:Set({ Content = "[*] Parts Mode — ".._lpCount.." parts protected" })
                end
            end)
        end
        while _lpActive do
            task.wait(5)
            pcall(function()
                if _lpStatusParagraph then
                    _lpStatusParagraph:Set({ Content = "[*] Parts Mode — ".._lpCount.." parts protected" })
                end
            end)
        end
    end)

    print("Load All Parts ON")
end

local function _laStopLP()
    _lpActive = false
    _disconnectAllLpConns()
    if _lpAddConn then
        pcall(function() _lpAddConn:Disconnect() end)
        _lpAddConn = nil
    end
    -- Destroy semua clone LP
    for _, clone in pairs(_lpCached) do
        pcall(function() if clone and clone.Parent then clone:Destroy() end end)
    end
    _lpCached      = {}
    _lpCount       = 0
    _lpOrigParents = {}
    pcall(function()
        if _lpStatusParagraph then
            _lpStatusParagraph:Set({ Content = "[ ] Parts Mode OFF" })
        end
    end)
    XNotify({ Title="Load All Parts", Content="Stopped.\nAll part clones cleared.", Duration=3 })
    print("Load All Parts OFF")
end

-- ══════════════════════════════════════════════════════════════════════════════
--  TERRAIN LOAD v2 — Multi-chunk cache + smart monitoring
-- ══════════════════════════════════════════════════════════════════════════════

-- _terrainLogPara declared above (before UI) to avoid shadowing
local _terrainLogLines = {}    -- buffer log max 6 lines
local _tTick           = 0     -- monitor loop counter

-- ── Helper: update status paragraph utama ────────────────────────────────────
local function _tSetStatus(txt)
    pcall(function()
        if _terrainStatusPara then
            _terrainStatusPara:Set({ Content = txt })
        end
    end)
end

-- ── Helper: tambah 1 baris ke log paragraph ──────────────────────────────────
local function _tLog(line)
    table.insert(_terrainLogLines, line)
    if #_terrainLogLines > 6 then table.remove(_terrainLogLines, 1) end
    pcall(function()
        if _terrainLogPara then
            _terrainLogPara:Set({ Content = table.concat(_terrainLogLines, "\n") })
        end
    end)
end

local function _snapRegTerrain(r, res)
    -- Region3.Min/Max not supported on all executors; use CFrame+Size instead
    local half = r.Size / 2
    local pos  = r.CFrame.Position
    local minP = pos - half
    local maxP = pos + half
    local function snap(v)
        return Vector3.new(
            math.floor(v.X / res) * res,
            math.floor(v.Y / res) * res,
            math.floor(v.Z / res) * res
        )
    end
    return Region3.new(snap(minP), snap(maxP))
end

-- Cek apakah sebuah region punya voxel terisi, return true/false + error msg
local function _regionHasOccupancy(reg, res)
    local cm, co
    local ok, err = pcall(function() cm, co = workspace.Terrain:ReadVoxels(reg, res) end)
    if not ok then return false, tostring(err) end
    if not co  then return false, "ReadVoxels return nil" end
    for i = 1, #co do
        for j = 1, #co[i] do
            for k = 1, #co[i][j] do
                if co[i][j][k] > 0.01 then return true, nil end
            end
        end
    end
    return false, nil
end

-- Baca 1 chunk, return chunk data atau nil + pesan error
local function _readChunk(center, halfXZ, res, halfY)
    halfY = halfY or 512

    local function snap(v)
        return Vector3.new(
            math.floor(v.X / res) * res,
            math.floor(v.Y / res) * res,
            math.floor(v.Z / res) * res
        )
    end

    local minV = snap(center - Vector3.new(halfXZ, halfY, halfXZ))
    local maxV = snap(center + Vector3.new(halfXZ, halfY, halfXZ))

    -- Guard: tiap axis harus minimal 1 voxel
    if maxV.X - minV.X < res then maxV = Vector3.new(minV.X + res, maxV.Y, maxV.Z) end
    if maxV.Y - minV.Y < res then maxV = Vector3.new(maxV.X, minV.Y + res, maxV.Z) end
    if maxV.Z - minV.Z < res then maxV = Vector3.new(maxV.X, maxV.Y, minV.Z + res) end

    local reg = Region3.new(minV, maxV)
    local mat, occ
    local ok, err = pcall(function() mat, occ = workspace.Terrain:ReadVoxels(reg, res) end)
    if not ok  then return nil, "ReadVoxels error: " .. tostring(err) end
    if not mat then return nil, "ReadVoxels return nil" end

    -- Cek pakai MATERIAL dulu (lebih reliable dari occupancy)
    local hasData = false
    pcall(function()
        for i = 1, #mat do
            for j = 1, #mat[i] do
                for k = 1, #mat[i][j] do
                    if mat[i][j][k] ~= Enum.Material.Air then
                        hasData = true break
                    end
                end
                if hasData then break end
            end
            if hasData then break end
        end
    end)

    -- Fallback: cek occupancy dengan threshold sangat kecil
    if not hasData and occ then
        pcall(function()
            for i = 1, #occ do
                for j = 1, #occ[i] do
                    for k = 1, #occ[i][j] do
                        if occ[i][j][k] > 0 then
                            hasData = true break
                        end
                    end
                    if hasData then break end
                end
                if hasData then break end
            end
        end)
    end

    if not hasData then return nil, "empty (no terrain in this area)" end
    return { region = reg, resolution = res, materials = mat, occupancy = occ, center = center }, nil
end

-- Cek apakah center ini sudah di-cache
local function _chunkAlreadyCached(center, halfSize)
    if not _terrainCache then return false end
    for _, ch in ipairs(_terrainCache) do
        local d = ch.center - center
        if math.abs(d.X) < halfSize and math.abs(d.Z) < halfSize then return true end
    end
    return false
end

-- Cek terrain masih ada: sampel 5 points tersebar, return occupiedCount, totalCount
local function _terrainSampleCheck()
    if not _terrainCache or #_terrainCache == 0 then return 0, 0 end
    local res = _TERRAIN_RES
    local pad = res * 4
    local centers = {}
    for _, ch in ipairs(_terrainCache) do table.insert(centers, ch.center) end
    local n = #centers
    local picks = {}
    for _, idx in ipairs({ 1, math.max(1,math.floor(n*0.25)), math.max(1,math.floor(n*0.5)),
                            math.max(1,math.floor(n*0.75)), n }) do
        picks[#picks+1] = centers[idx]
    end
    -- Dedup
    local seen, unique = {}, {}
    for _, c in ipairs(picks) do
        local k = math.floor(c.X)..","..math.floor(c.Z)
        if not seen[k] then seen[k]=true; unique[#unique+1]=c end
    end
    local function snapV(v)
        return Vector3.new(
            math.floor(v.X / res) * res,
            math.floor(v.Y / res) * res,
            math.floor(v.Z / res) * res
        )
    end
    local occupied, total = 0, 0
    for _, c in ipairs(unique) do
        total += 1
        local sReg = Region3.new(snapV(c - Vector3.new(pad,pad,pad)), snapV(c + Vector3.new(pad,pad,pad)))
        local has, _ = _regionHasOccupancy(sReg, res)
        if has then occupied += 1 end
    end
    return occupied, total
end

-- Restore semua chunk, return restored, failed counts
local function _terrainWriteAll()
    if not _terrainCache then return 0, 0 end
    local restored, failed = 0, 0
    for _, ch in ipairs(_terrainCache) do
        local ok = pcall(function()
            workspace.Terrain:WriteVoxels(ch.region, ch.resolution, ch.materials, ch.occupancy)
        end)
        if ok then restored += 1 else failed += 1 end
    end
    return restored, failed
end


-- ═══════════════════════════════════════════════════════════════════════════
local function _terrainStart()
    _terrainActive   = true
    _terrainCache    = {}
    _terrainLogLines = {}
    _tTick           = 0

    local function ts() return string.format("%.1f", os.clock()) end

    -- Status dan scan spawn dulu — jalan terlepas dari hook berhasil atau tidak
    _tSetStatus("[..] STARTING -- initializing...")
    _tLog("[" .. ts() .. "] > Terrain Load started")
    XNotify({ Title="[*] Terrain Load", Content="Terrain scan started...", Duration=3, Color=Color3.fromRGB(80,210,160) })

    -- ── Hook terrain methods (best effort, tidak crash kalau gagal) ───────────
    local hookOk = false
    pcall(function()
        local t = workspace.Terrain
        local Enum_Air = Enum.Material.Air

        local origClear           = t.Clear
        local origFillBlock       = t.FillBlock
        local origFillBall        = t.FillBall
        local origFillCylinder    = t.FillCylinder
        local origFillWedge       = t.FillWedge
        local origReplaceMaterial = t.ReplaceMaterial

        _terrainOrigMethods = {
            Clear           = origClear,
            FillBlock       = origFillBlock,
            FillBall        = origFillBall,
            FillCylinder    = origFillCylinder,
            FillWedge       = origFillWedge,
            ReplaceMaterial = origReplaceMaterial,
        }

        -- Block Clear
        t.Clear = function(self, ...)
            _tLog("[" .. ts() .. "] [!] Blocked: Terrain:Clear()")
        end

        -- Block Fill* only if Air (terrain removal)
        local function guardFill(orig, name)
            return function(self, ...)
                local args = {...}
                if args[3] == Enum_Air then
                    _tLog("[" .. ts() .. "] [!] Blocked: Terrain:" .. name .. "() Air")
                    return
                end
                return orig(self, ...)
            end
        end
        t.FillBlock    = guardFill(origFillBlock,    "FillBlock")
        t.FillBall     = guardFill(origFillBall,     "FillBall")
        t.FillCylinder = guardFill(origFillCylinder, "FillCylinder")
        t.FillWedge    = guardFill(origFillWedge,    "FillWedge")

        -- Block ReplaceMaterial to Air
        t.ReplaceMaterial = function(self, region, res, src, dst)
            if dst == Enum_Air then
                _tLog("[" .. ts() .. "] [!] Blocked: ReplaceMaterial -> Air")
                return
            end
            return origReplaceMaterial(self, region, res, src, dst)
        end

        hookOk = true
    end)

    if hookOk then
        _tLog("[" .. ts() .. "] [OK] Terrain hooks active (Clear/Fill blocked)")
    else
        _tLog("[" .. ts() .. "] [WARN] Hooks not supported on this executor")
        _tLog("       Monitor loop will restore if terrain is cleared")
    end

    task.spawn(function()
        local res      = _TERRAIN_RES
        local HALF     = 256
        local PLR_HALF = 192

        -- 1. Check ReadVoxels support
        _tSetStatus("[..] Checking ReadVoxels support...")
        local function snapV(v)
            return Vector3.new(
                math.floor(v.X / res) * res,
                math.floor(v.Y / res) * res,
                math.floor(v.Z / res) * res
            )
        end
        local testReg = Region3.new(
            snapV(Vector3.new(-res*2, -res*2, -res*2)),
            snapV(Vector3.new( res*2,  res*2,  res*2))
        )
        local rvOk, rvErr = pcall(function()
            workspace.Terrain:ReadVoxels(testReg, res)
        end)
        if not rvOk then
            _tSetStatus("[X] ERROR -- ReadVoxels not supported!\n" .. tostring(rvErr):sub(1,60))
            _tLog("[ERR] ReadVoxels failed: " .. tostring(rvErr):sub(1,60))
            _tLog("[FIX] Switch to executor that supports ReadVoxels")
            _tLog("      (Synapse X / KRNL / Fluxus)")
            _terrainActive = false
            XNotify({ Title="[X] ReadVoxels Error", Content="Executor does not support ReadVoxels!\nSwitch to Synapse/KRNL/Fluxus.", Duration=6, Color=Color3.fromRGB(220,60,70) })
            return
        end
        _tLog("[" .. ts() .. "] [OK] ReadVoxels: supported")

        -- 2. Check WriteVoxels support
        _tSetStatus("[..] Checking WriteVoxels support...")
        local rvMat, rvOcc
        pcall(function() rvMat, rvOcc = workspace.Terrain:ReadVoxels(testReg, res) end)
        local wvOk, wvErr = pcall(function()
            if rvMat and rvOcc then
                workspace.Terrain:WriteVoxels(testReg, res, rvMat, rvOcc)
            end
        end)
        if not wvOk then
            _tLog("[WARN] WriteVoxels error: " .. tostring(wvErr):sub(1,50))
            _tLog("[WARN] Auto-restore may not work")
        else
            _tLog("[" .. ts() .. "] [OK] WriteVoxels: supported")
        end

        -- 3. Get terrain extents
        _tSetStatus("[..] Reading terrain extents...")
        local extentSz = Vector3.new(512, 256, 512)
        pcall(function() extentSz = workspace.Terrain:GetExtentsSize() end)
        _tLog("[" .. ts() .. "] Extents: "
            .. math.floor(extentSz.X) .. "x" .. math.floor(extentSz.Y)
            .. "x" .. math.floor(extentSz.Z) .. " studs")

        local hx = math.min(extentSz.X / 2 + 32, 1024)
        local hz = math.min(extentSz.Z / 2 + 32, 1024)

        -- Ambil posisi player (paling reliable untuk menemukan terrain)
        local playerPos = Vector3.new(0, 0, 0)
        pcall(function()
            local lp  = game:GetService("Players").LocalPlayer
            local chr = lp and lp.Character
            local hrp = chr and chr:FindFirstChild("HumanoidRootPart")
            if hrp then playerPos = hrp.Position end
        end)

        -- halfY: cover full terrain height dari posisi player
        local halfY = 512
        pcall(function()
            halfY = math.max(math.min(extentSz.Y / 2 + 128, 1024), 512)
        end)

        local px, py, pz = playerPos.X, playerPos.Y, playerPos.Z
        _tLog("[" .. ts() .. "] Player pos: "
            .. math.floor(px) .. "," .. math.floor(py) .. "," .. math.floor(pz))
        _tLog("[" .. ts() .. "] halfY: ±" .. math.floor(halfY))

        -- Scan dari posisi player + 4 sudut map
        local scanPoints = {
            Vector3.new(px,       py, pz),       -- tepat di player (pasti ada terrain)
            Vector3.new(px + hx,  py, pz + hz),
            Vector3.new(px - hx,  py, pz + hz),
            Vector3.new(px + hx,  py, pz - hz),
            Vector3.new(px - hx,  py, pz - hz),
        }

        -- 4. Scan all points in PARALLEL for speed
        local scanOK   = 0
        local scanFail = 0
        local pending  = #scanPoints
        local done     = false

        for i, pt in ipairs(scanPoints) do
            task.spawn(function()
                if not _terrainActive then
                    pending -= 1
                    return
                end
                if not _chunkAlreadyCached(pt, HALF) then
                    local chunk, err = _readChunk(pt, HALF, res, halfY)
                    if chunk then
                        table.insert(_terrainCache, chunk)
                        scanOK += 1
                        _tLog("[" .. ts() .. "] [OK] Chunk " .. i
                            .. ": " .. math.floor(pt.X) .. "," .. math.floor(pt.Z))
                    else
                        scanFail += 1
                        _tLog("[" .. ts() .. "] [ ] Chunk " .. i
                            .. ": " .. tostring(err or "empty"))
                    end
                else
                    _tLog("[" .. ts() .. "] [ ] Chunk " .. i .. ": already cached")
                end
                pending -= 1
                if pending <= 0 then done = true end
            end)
        end

        -- Wait for all parallel scans to finish (max 10s timeout)
        local elapsed = 0
        while not done and elapsed < 10 do
            task.wait(0.05)
            elapsed += 0.05
            _tSetStatus("[..] Scanning " .. #scanPoints .. " points in parallel...\n"
                .. "Done: " .. (#scanPoints - pending) .. "/" .. #scanPoints)
        end

        -- 5. Evaluate
        local n = #_terrainCache
        if n == 0 then
            _tSetStatus("[X] ERROR -- 0 chunks cached!\n"
                .. "Terrain may be empty or not streamed.\n"
                .. "[FIX] Walk to terrain area, then Start again.")
            _tLog("[ERR] All " .. scanFail .. " scans empty")
            _tLog("[FIX] Walk to terrain area, then Stop -> Start again")
            _terrainActive = false
            XNotify({ Title="[X] Terrain Empty",
                Content="0 chunks cached!\nWalk to terrain area then Start again.",
                Duration=7, Color=Color3.fromRGB(220,60,70) })
            return
        end

        _tLog("[" .. ts() .. "] Done: " .. n .. " chunks OK, " .. scanFail .. " empty")
        _tSetStatus("[*] ACTIVE -- " .. n .. " chunk(s) cached\n"
            .. "[OK] Scan: " .. scanOK .. "/5 points\n"
            .. "Walk around to cache more terrain chunks...")
        XNotify({ Title="[OK] Terrain Cached",
            Content=n .. " chunks saved!\nWalk around -> auto-cached instantly.",
            Duration=5, Color=Color3.fromRGB(40,200,100) })

        -- 6. Heartbeat-based instant walk caching
        -- Caches new chunk the moment player enters uncached area
        local lastRestoreTime   = "--"
        local lastRestoreResult = "--"
        local monitorFail       = 0
        local lastStatusUpdate  = 0
        local lastPlayerPos     = Vector3.new(0, -9999, 0)
        local MOVE_THRESHOLD    = PLR_HALF * 0.6  -- trigger new chunk scan after moving this far
        local RS = game:GetService("RunService")

        local walkConn
        walkConn = RS.Heartbeat:Connect(function()
            if not _terrainActive then
                walkConn:Disconnect()
                return
            end

            -- Quick player position check
            pcall(function()
                local lp  = game:GetService("Players").LocalPlayer
                local chr = lp and lp.Character
                local hrp = chr and chr:FindFirstChild("HumanoidRootPart")
                if not hrp then return end

                local pos  = hrp.Position
                local dist = (Vector3.new(pos.X, 0, pos.Z) - Vector3.new(lastPlayerPos.X, 0, lastPlayerPos.Z)).Magnitude

                -- Only scan if player moved far enough from last scan point
                if dist < MOVE_THRESHOLD then return end
                if _chunkAlreadyCached(pos, PLR_HALF) then
                    lastPlayerPos = pos
                    return
                end

                -- Moved into uncached area — cache it immediately
                lastPlayerPos = pos
                task.spawn(function()
                    local newChunk = _readChunk(pos, PLR_HALF, res, halfY)
                    if newChunk then
                        table.insert(_terrainCache, newChunk)
                        _tLog("[" .. ts() .. "] [OK] +chunk ("
                            .. math.floor(pos.X) .. "," .. math.floor(pos.Z) .. ")"
                            .. " total:" .. #_terrainCache)
                    end
                end)
            end)

            -- Update status every 2 seconds (not every heartbeat)
            local now = os.clock()
            if now - lastStatusUpdate < 2 then return end
            lastStatusUpdate = now
            _tTick += 1

            local totalChunks = #_terrainCache
            _tSetStatus(
                "[*] ACTIVE  tick#" .. _tTick .. "\n"
                .. "Cache   : " .. totalChunks .. " chunk(s)\n"
                .. "Restore : " .. lastRestoreResult .. " (" .. lastRestoreTime .. ")\n"
                .. "Walk around to auto-cache terrain"
            )

            -- Monitor check every 10 ticks
            if _tTick % 5 ~= 0 then return end
            local occ, tot = 0, 0
            local monOk, monErr = pcall(function() occ, tot = _terrainSampleCheck() end)
            if not monOk then
                monitorFail += 1
                _tLog("[" .. ts() .. "] [X] Monitor err x" .. monitorFail)
                return
            end

            if monOk and occ == 0 and tot > 0 then
                local restT = os.clock()
                _tLog("[" .. ts() .. "] [!] Terrain gone! Restoring " .. totalChunks .. " chunks...")
                _tSetStatus("[!] TERRAIN GONE! Restoring...\n"
                    .. "Cache  : " .. totalChunks .. " chunk(s)\n"
                    .. "Monitor: " .. occ .. "/" .. tot .. " empty")

                local restored, failed = 0, 0
                pcall(function() restored, failed = _terrainWriteAll() end)

                lastRestoreTime   = math.floor(os.clock() - restT) .. "s ago"
                lastRestoreResult = "[OK]" .. restored .. "/[X]" .. failed
                _tLog("[" .. ts() .. "] Restored: " .. restored .. " OK, " .. failed .. " failed")
                if failed > 0 then
                    _tLog("[FIX] WriteVoxels failed -> executor lacks permission")
                end
            end
        end)
    end)
    print("Terrain Load ON")
end

local function _terrainStop()
    _terrainActive = false
    _terrainCache  = nil

    -- Restore original terrain methods (unhook)
    if _terrainOrigMethods then
        pcall(function()
            local t = workspace.Terrain
            t.Clear           = _terrainOrigMethods.Clear
            t.FillBlock       = _terrainOrigMethods.FillBlock
            t.FillBall        = _terrainOrigMethods.FillBall
            t.FillCylinder    = _terrainOrigMethods.FillCylinder
            t.FillWedge       = _terrainOrigMethods.FillWedge
            t.ReplaceMaterial = _terrainOrigMethods.ReplaceMaterial
        end)
        _terrainOrigMethods = nil
        _tLog("[" .. string.format("%.1f", os.clock()) .. "] [OK] Hooks removed")
    end

    _tLog("[" .. string.format("%.1f", os.clock()) .. "] [] Stopped. Cache cleared.")
    _tSetStatus("[ ] OFF -- stopped manually")
    XNotify({ Title="Terrain Load", Content="Stopped. Cache cleared.", Duration=3 })
    print("Terrain Load OFF")
end

local function _terrainRestoreNow()
    if not _terrainCache or #_terrainCache == 0 then
        _tLog("["..string.format("%.1f", os.clock()).."] [X] RestoreNow: no cache found")
        XNotify({ Title="Terrain Restore", Content="No cache found!\nStart Load All first.", Duration=3, Color=Color3.fromRGB(220,180,40) })
        return
    end
    local n = #_terrainCache
    _tLog("["..string.format("%.1f", os.clock()).."] [R] Manual restore "..n.." chunks...")
    _tSetStatus("[R] Manual Restore — writing "..n.." chunks...")
    task.spawn(function()
        local restored, failed = 0, 0
        pcall(function() restored, failed = _terrainWriteAll() end)
        if failed == 0 then
            _tLog("["..string.format("%.1f", os.clock()).."] [OK] RestoreNow: "..restored.."/"..n.." OK")
            _tSetStatus("[OK] Restore done — "..restored.."/"..n.." chunks OK")
        else
            _tLog("["..string.format("%.1f", os.clock()).."] [!] RestoreNow: "..restored.." OK / "..failed.." FAILED")
            _tLog("[FIX] WriteVoxels failed -> executor lacks permission")
            _tSetStatus("[!] Partial restore!\n"..restored.." OK / "..failed.." failed\n[FIX] Executor lacks WriteVoxels permission")
        end
        task.wait(3)
        if _terrainActive and _terrainCache then
            _tSetStatus("[*] ACTIVE — "..#_terrainCache.." chunk(s) cached\n(see log for details)")
        end
    end)
end

-- ── Combined ─────────────────────────────────────────────────────────────────
local function _laStartLPTerrain()
    if _lpActive then
        XNotify({ Title="Parts+Terrain", Content="Already active!\nStop first before restarting.", Duration=3 })
        return
    end
    _laStartLP()
    task.wait(0.5)
    _terrainStart()
end

local function _laStopLPTerrain()
    _laStopLP()
    _terrainStop()
end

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
    -- MaxForce random sedikit tiap spawn biar gak fingerprint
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

    -- Sembunyikan BodyVelocity dengan nama random biar gak ke-detect by name
    local fakeNames = {"Wind","Force","Mover","Push","Drift","Glide","Float"}
    pcall(function() bv.Name = fakeNames[math.random(#fakeNames)] end)
    pcall(function() bg.Name = fakeNames[math.random(#fakeNames)] end)

    _createFlyControls()

    -- Rotate bv/bg name tiap beberapa detik
    local _nameTimer = 0

    -- Velocity smoothing agar gerak gak terlihat teleport/instant
    local _targetVel = Vector3.new(0,0,0)
    local _smoothVel = Vector3.new(0,0,0)
    local SMOOTH = 0.18  -- semakin kecil semakin smooth

    _flyConn = RS.Stepped:Connect(function(_, dt)
        if not _flyActive then return end
        if not hrp or not hrp.Parent then
            _flyActive = false
            return
        end

        hum.PlatformStand = true

        -- Rotate nama tiap ~3 detik
        _nameTimer = _nameTimer + dt
        if _nameTimer > 3 then
            _nameTimer = 0
            pcall(function() bv.Name = fakeNames[math.random(#fakeNames)] end)
            pcall(function() bg.Name = fakeNames[math.random(#fakeNames)] end)
        end

        -- Re-create jika di-destroy anti cheat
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

        -- Smooth interpolation agar velocity gak spike tiba-tiba
        _smoothVel = _smoothVel:Lerp(_targetVel, math.min(SMOOTH + dt * 2, 1))
        bv.Velocity = _smoothVel

        -- Sedikit noise kecil di velocity biar gak terlihat perfect/robotic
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

    -- Cache parts list once, update setiap 2 detik (bukan tiap frame)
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

        -- Refresh parts list setiap 2 detik bukan tiap frame
        local now = tick()
        if now - _ncRefreshTick > 2 then
            _refreshNcParts()
            _ncRefreshTick = now
        end

        -- Noclip: disable collision dari cached list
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
            bv.Velocity = dir.Unit * _flySpeed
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
Tabs.Main:AddSection({ Title = "Copy Options" })
Tabs.Main:AddButton({ Title = "[=] Copy Without Script",        Callback = function() doCopy("noscript", "Manual") end })
Tabs.Main:AddButton({ Title = "[=] Copy With Script",           Callback = function() doCopy("script",   "Manual") end })

Tabs.Main:AddSection({ Title = "Copy + Terrain" })
Tabs.Main:AddButton({ Title = "[T] Copy + Terrain (No Script)", Callback = function()
    if isCopying then XNotify({ Title="Busy", Content="Already copying, please wait.", Duration=3, Color=Color3.fromRGB(220,150,40) }) return end
    isCopying = true
    local _ctS, _ctP, _ctD = "Starting...", 0, false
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
            if CFG.PreciseCollision then pcall(function() _postProcessPrecise(fullPath..(_getExt and _getExt() or ".rbxlx")) end) end
            _ctS,_ctP,_ctD="[OK] Saved!",1.0,true task.wait(0.4) closeFeatureModal()
            XNotify({ Title="[OK] Copy+Terrain", Content="Saved with terrain!\n"..fname, Duration=4, Color=Color3.fromRGB(40,200,100) })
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
        if ok then
            _ctS2,_ctP2="Post-processing...",0.90
            if CFG.PreciseCollision then pcall(function() _postProcessPrecise(fullPath..(_getExt and _getExt() or ".rbxlx")) end) end
            _ctS2,_ctP2,_ctD2="[OK] Saved!",1.0,true task.wait(0.4) closeFeatureModal()
            XNotify({ Title="[OK] Copy+Terrain", Content="Saved with terrain + scripts!\n"..fname, Duration=4, Color=Color3.fromRGB(40,200,100) })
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
        Content=string.format("[OK] Success: %d\n[X] Failed: %d\n▼ Total size: %s", s.success or 0, s.fail or 0, fmtBytes(s.totalBytes or 0)),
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
Tabs.Main:AddToggle("AllowDecompile", { Title = "⚙ Try Decompile Scripts", Default = false,
    Callback = function(v)
        CFG._allowDecompile = v
        saveCFG()
        XNotify({
            Title   = "Decompile",
            Content = v and "ON — Script mode will attempt decompile\n(may produce empty scripts if protected)"
                        or "OFF — Scripts saved as placeholder\n(faster, no decompile errors)",
            Duration = 4,
        })
    end
})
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
    _laStart()
    task.wait(0.5)
    _terrainStart()   -- terrain sekalian di-cache saat Load All biasa aktif
end })
Tabs.LoadAll:AddButton({ Title = "[] Stop Load All", Callback = function()
    _laStop()
    _terrainStop()    -- stop terrain monitoring sekalian
end })
Tabs.LoadAll:AddSection({ Title = "[#] Load All Parts (BasePart/Mesh/Union)" })
do
    local lpPara = Tabs.LoadAll:AddParagraph({ Title = "Status", Content = "[ ] Parts Mode OFF" })
    _lpStatusParagraph = lpPara
end
Tabs.LoadAll:AddButton({ Title = "> Start Parts Mode", Callback = function()
    if _lpActive then
        XNotify({ Title="Parts Mode", Content="Already active!\nStop it first before restarting.", Duration=3 })
        return
    end
    _laStartLP()
    task.wait(0.5)
    _terrainStart()   -- terrain juga di-cache saat Parts Mode aktif
end })
Tabs.LoadAll:AddButton({ Title = "[] Stop Parts Mode",  Callback = function()
    if not _lpActive then
        XNotify({ Title="Parts Mode", Content="Not active.", Duration=2 }) return
    end
    _laStopLP()
    _terrainStop()    -- stop terrain sekalian
end })

Tabs.LoadAll:AddButton({ Title = "[R] Restore Terrain Now", Callback = function()
    _terrainRestoreNow()
end })
Tabs.LoadAll:AddButton({ Title = "▦ Parts Status", Callback = function()
    local total = 0
    for _ in pairs(_lpCached) do total = total + 1 end
    local inWorld = 0
    for _, cl in pairs(_lpCached) do
        pcall(function()
            if cl:IsDescendantOf(workspace) then inWorld = inWorld + 1 end
        end)
    end
    XShowModal({
        Title   = "Load All Parts Status",
        Icon    = "[#]",
        Content = string.format(
            "Status: %s\n[#] Parts cached: %d\n[*] Active in world: %d\n[ ] Hidden (cache): %d",
            _lpActive and "[*] Active" or "[ ] OFF",
            total, inWorld, total - inWorld),
        Progress = 1,
    })
    do local _autoCloseToken = _modalToken; task.delay(5, function() if _modalToken == _autoCloseToken then XCloseModal() end end) end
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
    local cacheChild  = 0
    pcall(function() cacheChild = #cacheFolder:GetChildren() end)
    for _ in pairs(cached) do cachedCount = cachedCount + 1 end
    XShowModal({
        Title   = "Load All Status",
        Icon    = "[+]",
        Content = string.format(
            "Status: %s\n[#] Parts cached: %d\n[=] Cache folder: %d items",
            LA_ACTIVE and "[*] Active" or "[ ] OFF",
            cachedCount,
            cacheChild),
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
            embeds = {{ title="[OK] Webhook Test", description="Webhook is connected to Xinnz Hub!", color=3066993 }}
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
        if ok then XNotify({Title="[OK] Webhook OK",Content="Test message sent!",Duration=4,Color=Color3.fromRGB(40,200,100)})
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
        if link then updateFeatureModal("[OK] Test upload successful!\n"..link,1) playSound(1.5) task.wait(2) closeFeatureModal() XNotify({Title="[OK] Test Upload OK",Content=link,Duration=8,Color=Color3.fromRGB(40,200,100)})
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
            local pingColor = ping < 80 and "[OK]" or ping < 150 and "[!]" or "[X]"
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
            pcall(function() statsP:Set({ Content = "[OK] Success: "..tostring(s.success or 0).."\n[X] Failed: "..tostring(s.fail or 0).."\n▼ Total: "..fmtBytes(s.totalBytes or 0) }) end)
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
                (e.success and "[OK] OK") or "[X] FAILED", e.date or "?"), Progress=1 })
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
local _ncToggleObj  -- forward declaration agar bisa diakses oleh closure _flyToggleObj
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
    Callback = function(v) _flySpeed = v end })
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
            XNotify({Title="▢ Fly Noclip",Content="ON — Speed: "..tostring(_flySpeed),Duration=3,Color=Color3.fromRGB(40,200,100)})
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
        Content=string.format("[UP] Fly Safe: %s\n▢ Fly Noclip: %s\nSpeed: %d",
            (_flyActive and not _ncActive) and "[*] ON" or "[ ] OFF",
            _ncActive and "[*] ON" or "[ ] OFF", _flySpeed), Progress=1 })
    do local _autoCloseToken = _modalToken; task.delay(5, function() if _modalToken == _autoCloseToken then XCloseModal() end end) end
end })
-- Keybind section dihapus (toggle UI tetap RightControl via CreateWindow)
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
Tabs.Settings:AddSection({ Title = "Automation" })
Tabs.Settings:AddToggle("PlayerTrigger",   { Title = "Player Count Trigger", Default = CFG.PlayerTrigger,  Callback = function(v) CFG.PlayerTrigger = v saveCFG() end })
Tabs.Settings:AddSlider("PlayerTriggerCount", { Title = "Player Threshold", Default = CFG.PlayerTriggerCount, Min = 1, Max = 20, Rounding = 1, Callback = function(v) CFG.PlayerTriggerCount = v saveCFG() end })
do
    local function _setTrigger(v) CFG.PlayerTriggerMode = v saveCFG() XNotify({Title="Trigger Mode", Content="Set: "..v, Duration=2}) end
    Tabs.Settings:AddButton({ Title = "Trigger: noscript",       Callback = function() _setTrigger("noscript")       end })
    Tabs.Settings:AddButton({ Title = "Trigger: script",         Callback = function() _setTrigger("script")         end })
    Tabs.Settings:AddButton({ Title = "Trigger: terrain",        Callback = function() _setTrigger("terrain")        end })
    Tabs.Settings:AddButton({ Title = "Trigger: terrain_script", Callback = function() _setTrigger("terrain_script") end })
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
local _carWKeyDown      = false
local _carWKeyConn      = nil
local _carWKeyEndConn   = nil
local _carMobileGui     = nil
local _carSeat          = nil
local _carSpeedKMH      = 150
local function _kmhToStuds(kmh) return kmh * (1000 / 3600) / 0.28 end

-- ── Cache BasePart agar tidak GetDescendants tiap frame ────────────────────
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

    -- Cek via Humanoid.SeatPart (paling cepat, tanpa scan)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        local sp = hum.SeatPart
        if sp and sp:IsA("VehicleSeat") then
            if _carSeat ~= sp then _clearPartCache() end
            _carSeat=sp return sp
        end
        -- Humanoid ada tapi SeatPart nil = tidak di mobil, skip scan
        if hum.SeatPart == nil then
            _carSeat=nil _clearPartCache() return nil
        end
    end

    -- Cek seat cache dulu sebelum scan penuh
    if _carSeat and _carSeat.Parent then
        if _carSeat.Occupant and _carSeat.Occupant.Parent==char then return _carSeat end
    end

    -- Fallback: scan workspace (dipanggil sudah di-throttle oleh Heartbeat)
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
local _CAR_ACCEL_RATE  = 22   -- studs/s² (diatur via slider)
local _CAR_BRAKE_RATE  = 18

-- ── Collision-safe car speed ─────────────────────────────────────────────────
-- Tidak paksa AssemblyLinearVelocity langsung (penyebab mobil terbang).
-- Deteksi tabrakan dengan bandingkan kecepatan aktual vs target.
-- Jika mobil terblokir → turunkan _currentCarSpeed ke kecepatan nyata.
local function _applyCarSpeed(dt)
    local seat = _carSeat
    if not seat or not seat.Parent then return end
    local part = _getCarPart(seat)
    if not part then return end

    local fwd         = seat.CFrame.LookVector
    local targetStuds = _kmhToStuds(_carSpeedKMH)

    -- ── Kecepatan maju aktual (proyeksi ke arah forward) ────────────────
    local actualVel    = part.AssemblyLinearVelocity
    local actualFwd    = actualVel:Dot(fwd)  -- bisa negatif jika mundur

    -- ── Deteksi collision: jika kecepatan aktual jauh di bawah target
    --    artinya ada sesuatu yang menghalangi → sync turun ke kecepatan nyata
    if _currentCarSpeed > 10 and actualFwd < _currentCarSpeed * 0.45 then
        -- Mobil terblokir/nabrak → turunkan speed ke kondisi nyata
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

    -- ── Terapkan lewat BodyVelocity saja (TIDAK override AssemblyLinearVelocity)
    --    MaxForce rendah agar fisika Roblox tetap menang saat nabrak tembok
    if not _carBV or _carBV.Parent ~= part then
        if _carBV then pcall(function() _carBV:Destroy() end) end
        _carBV          = Instance.new("BodyVelocity")
        _carBV.Name     = "XinnzCarBV"
        -- MaxForce Y = 0 agar tidak ikut campur gravitasi/lompat
        -- X/Z cukup untuk dorong maju tapi tidak tembus tembok
        _carBV.MaxForce = Vector3.new(8e4, 0, 8e4)
        _carBV.P        = 1e4
        _carBV.Velocity = Vector3.zero
        _carBV.Parent   = part
    end

    -- Target velocity: hanya komponen maju, biarkan fisika urus lateral
    _carBV.Velocity = fwd * _currentCarSpeed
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
local function _showCarBtn()
    if _carMobileGui then return end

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

    local PW = 110   -- total width (kecil)
    local cont = Instance.new("Frame", sg)
    cont.Name="CarCont" cont.Size=UDim2.fromOffset(PW, 160)
    cont.Position=UDim2.new(0.82, 0, 0.58, 0)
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
        cont.Position = UDim2.new(
            _barContPos.X.Scale, _barContPos.X.Offset + delta.X,
            _barContPos.Y.Scale, _barContPos.Y.Offset + delta.Y)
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
    if _carMobileGui then _carMobileGui:Destroy() _carMobileGui = nil end
    _carWKeyDown = false
end

-- ── _findSeat sudah dipindah ke atas (sebelum _applyCarSpeed) ──────────────

local function _monitorSeat(seat)
    if not seat:IsA("VehicleSeat") then return end
    seat:GetPropertyChangedSignal("Occupant"):Connect(function()
        local char = LocalPlayer.Character
        if seat.Occupant and seat.Occupant.Parent == char then
            if _carSeat ~= seat then _clearPartCache() end
            _carSeat = seat
            if _carSpeedActive then _showCarBtn() end
        elseif _carSeat == seat then
            -- Reset SEGERA saat keluar mobil — jangan tunggu Heartbeat scan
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
    _currentCarSpeed = 0  -- reset speed saat fitur dinyalakan
    if _findSeat() then _showCarBtn() end
    _carWKeyConn = UserInputService.InputBegan:Connect(function(inp, gpe)
        if gpe then return end
        if inp.KeyCode == Enum.KeyCode.W then _carWKeyDown = true end
    end)
    _carWKeyEndConn = UserInputService.InputEnded:Connect(function(inp)
        if inp.KeyCode == Enum.KeyCode.W then _carWKeyDown = false end
        -- TIDAK langsung destroy BV di sini → biarkan heartbeat ramp-down dulu (engine brake)
    end)
    -- Heartbeat jalan TERUS (bukan hanya saat W ditekan) agar deceleration smooth
    -- Throttle seat scan: workspace:GetDescendants() sangat berat jika dipanggil tiap frame
    local _seatScanTimer = 0
    local _SEAT_SCAN_INTERVAL = 0.5  -- scan max 2x per detik
    _carSpeedConn = RunService.Heartbeat:Connect(function(dt)
        -- Pastikan player di dalam mobil
        if not _carSeat or not _carSeat.Parent then
            -- Throttle scan agar tidak lag tiap frame saat di luar mobil
            _seatScanTimer = _seatScanTimer + dt
            if _seatScanTimer < _SEAT_SCAN_INTERVAL then
                -- Belum waktunya scan, brake saja jika masih ada speed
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
            _seatScanTimer = 0  -- reset timer saat di dalam mobil
        end
        -- Jika sudah berhenti total dan W tidak ditekan → tidak perlu komputasi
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
            Content = v and ("ON — ".. _carSpeedKMH .." km/h, tahan W!") or "OFF",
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
-- ══════════════════════════════════════════════════════════════════════
--  HITBOX EXPANDER  (wrapped in do...end — hemat slot lokal scope utama)
-- ══════════════════════════════════════════════════════════════════════
do
local _hitboxSize     = 1
local _hitboxEnabled  = false
local _hitboxConns    = {}
local _hitboxOrigSizes = {}   -- [part] = Vector3 ukuran asli

local function _applyHitboxToPlayer(player)
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            pcall(function()
                -- Simpan ukuran ASLI hanya pertama kali (jangan timpa dengan ukuran yang sudah diexpand)
                if not _hitboxOrigSizes[part] then
                    _hitboxOrigSizes[part] = part.Size
                end
                -- Selalu hitung dari ukuran asli, bukan dari ukuran sekarang
                part.Size = _hitboxOrigSizes[part] * _hitboxSize
            end)
        end
    end
end

local function _resetHitboxOfPlayer(player)
    local char = player.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
            pcall(function()
                if _hitboxOrigSizes[part] then
                    part.Size = _hitboxOrigSizes[part]
                    _hitboxOrigSizes[part] = nil
                end
            end)
        end
    end
end

local function _resetHitboxAll()
    for _, player in ipairs(Players:GetPlayers()) do
        pcall(_resetHitboxOfPlayer, player)
    end
    _hitboxOrigSizes = {}
end

local function _applyHitboxAll()
    for _, player in ipairs(Players:GetPlayers()) do
        pcall(_applyHitboxToPlayer, player)
    end
end

local function _refreshHitbox()
    -- Disconnect koneksi lama
    for _, c in ipairs(_hitboxConns) do pcall(function() c:Disconnect() end) end
    _hitboxConns = {}

    if not _hitboxEnabled then return end

    -- Terapkan ke semua player yang sudah ada
    _applyHitboxAll()

    -- Monitor player baru
    local c1 = Players.PlayerAdded:Connect(function(player)
        local c2 = player.CharacterAdded:Connect(function()
            task.wait(1)  -- tunggu karakter fully loaded
            if _hitboxEnabled then
                pcall(_applyHitboxToPlayer, player)
            end
        end)
        table.insert(_hitboxConns, c2)
    end)
    table.insert(_hitboxConns, c1)

    -- Monitor respawn player yang sudah ada
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local c3 = player.CharacterAdded:Connect(function()
                task.wait(1)
                if _hitboxEnabled then
                    pcall(_applyHitboxToPlayer, player)
                end
            end)
            table.insert(_hitboxConns, c3)
        end
    end

    XNotify({ Title="Hitbox Refreshed", Content="Diterapkan ke "..#Players:GetPlayers()-1 .." player", Duration=3, Color=Color3.fromRGB(0,200,255) })
end

Tabs.Misc:AddSection({ Title = "Hitbox Expander" })
Tabs.Misc:AddToggle("HitboxExpander", {
    Title = "Enable Hitbox Expander",
    Default = false,
    Callback = function(v)
        _hitboxEnabled = v
        if v then
            _refreshHitbox()
            XNotify({ Title="Hitbox ON", Content="Size x"..tostring(_hitboxSize), Duration=3, Color=Color3.fromRGB(40,255,120) })
        else
            -- Disconnect semua koneksi
            for _, c in ipairs(_hitboxConns) do pcall(function() c:Disconnect() end) end
            _hitboxConns = {}
            -- Kembalikan ukuran ASLI semua part
            _resetHitboxAll()
            XNotify({ Title="Hitbox OFF", Content="Ukuran dikembalikan ke normal", Duration=3, Color=Color3.fromRGB(255,80,80) })
        end
    end
})
Tabs.Misc:AddSlider("HitboxSizeSlider", {
    Title = "Hitbox Size (multiplier)",
    Default = 1,
    Min = 1,
    Max = 20,
    Rounding = 0.5,
    Callback = function(v)
        _hitboxSize = v
        if _hitboxEnabled then
            -- Re-apply dari ukuran asli (bukan tumpuk lagi)
            _applyHitboxAll()
        end
    end
})
Tabs.Misc:AddButton({ Title = "âº Refresh Hitbox", Callback = function()
    if not _hitboxEnabled then
        XNotify({ Title="Hitbox OFF", Content="Aktifkan dulu Hitbox Expander", Duration=3, Color=Color3.fromRGB(255,160,40) })
        return
    end
    _refreshHitbox()
end })
end -- do: Hitbox Expander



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
        XNotify({Title="Anti-AFK",Content="Already active!",Duration=3}) return
    end
    _G._antiAfk=true
    local VirtualUser=game:GetService("VirtualUser")
    Players.LocalPlayer.Idled:Connect(function()
        VirtualUser:Button2Down(Vector2.new(0,0),workspace.CurrentCamera.CFrame)
        task.wait(1)
        VirtualUser:Button2Up(Vector2.new(0,0),workspace.CurrentCamera.CFrame)
    end)
    XNotify({Title="Anti-AFK",Content="Anti-AFK enabled!",Duration=3,Color=Color3.fromRGB(80,200,120)})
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
    -- Nama sistem AC yang dikenal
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
    -- Nama umum di game populer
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

    -- Scan seluruh game tree (client-accessible)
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

            -- Cek Scripts / ModuleScripts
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

            -- Cek RemoteEvents / RemoteFunctions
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

            -- Cek Folders / Models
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
        lines[#lines+1] = "[OK] No anti-cheat detected"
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
        -- Animasi progress saat scan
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

        -- Simpan ke file (opsional)
        pcall(function()
            local fname = DATA .. "/ac_scan_" .. tostring(os.time()):sub(-6) .. ".txt"
            local header = "=== Xinnz AC Scan | " .. getRealGameName() .. " | " .. safeDate() .. " ===\n\n"
            writefile(fname, header .. text)
        end)

        -- Notif ringkas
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
                Title    = "[OK] No Anti-Cheat Detected",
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
    Title   = "◆ Xinnz Hub v2 Loaded",
    Content = "Game: "..tostring(getRealGameName()).."\nFormat: "..tostring(CFG.OutputFormat).."\nRightCtrl = Toggle UI",
    Duration = 6,
    Color   = Color3.fromRGB(110, 70, 220)
})
end -- do: AC Detector
if CFG.BackupEnabled then startScheduler() end
print("◆ Xinnz Hub v2 loaded — discord.gg/gsteVPKnZ")

