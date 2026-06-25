-- ============================================================
--  Xinnz Hub  |  WindUI Editional
-- ============================================================
local WindUI = loadstring(game:HttpGet(
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"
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

-- ── Safe Gradient helper ──────────────────────────────────────────────────
-- WindUI:Gradient() was removed / renamed in some newer WindUI builds.
-- _WG() tries it via pcall and falls back to a plain Color3 so themes
-- never crash regardless of which WindUI version is loaded.
local function _WG(stops, opts, fallback)
    local ok, res = pcall(function() return WindUI:Gradient(stops, opts) end)
    return (ok and res) or fallback
end

-- ── Custom Themes ─────────────────────────────────────────────────────────
-- Blood Red (primary theme)
WindUI:AddTheme({
    Name        = "Blood Red",
    Accent      = _WG({["0"]={Color=Color3.fromRGB(90,0,0),Transparency=0},["100"]={Color=Color3.fromRGB(255,0,0),Transparency=0}},{Rotation=45},Color3.fromRGB(180,0,0)),
    Outline     = Color3.fromRGB(255, 0, 0),
    Text        = Color3.fromRGB(255, 255, 255),
    Placeholder = Color3.fromRGB(140, 140, 140),
    Button      = _WG({["0"]={Color=Color3.fromRGB(150,0,0),Transparency=0},["100"]={Color=Color3.fromRGB(60,0,0),Transparency=0}},{Rotation=45},Color3.fromRGB(100,0,0)),
    Icon        = Color3.fromRGB(255, 60, 60),
    Background  = Color3.fromRGB(8, 8, 8),
})

WindUI:AddTheme({
    Name        = "Emerald",
    Accent      = _WG({["0"]={Color=Color3.fromHex("#001a0a"),Transparency=0},["100"]={Color=Color3.fromHex("#00512b"),Transparency=0}},{Rotation=45},Color3.fromHex("#003318")),
    Outline     = Color3.fromHex("#00ff88"),
    Text        = Color3.fromHex("#FFFFFF"),
    Placeholder = Color3.fromHex("#447a5a"),
    Button      = _WG({["0"]={Color=Color3.fromHex("#006633"),Transparency=0},["100"]={Color=Color3.fromHex("#00cc66"),Transparency=0}},{Rotation=45},Color3.fromHex("#009944")),
    Icon        = Color3.fromHex("#00ff88"),
})

WindUI:AddTheme({
    Name        = "Sunset Gold",
    Accent      = _WG({["0"]={Color=Color3.fromHex("#1a0e00"),Transparency=0},["100"]={Color=Color3.fromHex("#8b5e00"),Transparency=0}},{Rotation=45},Color3.fromHex("#4d3600")),
    Outline     = Color3.fromHex("#ffcc00"),
    Text        = Color3.fromHex("#FFFFFF"),
    Placeholder = Color3.fromHex("#887744"),
    Button      = _WG({["0"]={Color=Color3.fromHex("#cc7700"),Transparency=0},["100"]={Color=Color3.fromHex("#ffaa00"),Transparency=0}},{Rotation=45},Color3.fromHex("#dd8800")),
    Icon        = Color3.fromHex("#ffcc00"),
})

WindUI:AddTheme({
    Name        = "Cyber Pink",
    Accent      = _WG({["0"]={Color=Color3.fromHex("#1a001a"),Transparency=0},["100"]={Color=Color3.fromHex("#8b0057"),Transparency=0}},{Rotation=45},Color3.fromHex("#4d0035")),
    Outline     = Color3.fromHex("#ff00aa"),
    Text        = Color3.fromHex("#FFFFFF"),
    Placeholder = Color3.fromHex("#884466"),
    Button      = _WG({["0"]={Color=Color3.fromHex("#990066"),Transparency=0},["100"]={Color=Color3.fromHex("#ff0099"),Transparency=0}},{Rotation=45},Color3.fromHex("#cc0077")),
    Icon        = Color3.fromHex("#ff00cc"),
})

WindUI:AddTheme({
    Name        = "Arctic Ice",
    Accent      = _WG({["0"]={Color=Color3.fromHex("#001020"),Transparency=0},["100"]={Color=Color3.fromHex("#004080"),Transparency=0}},{Rotation=45},Color3.fromHex("#003060")),
    Outline     = Color3.fromHex("#00ccff"),
    Text        = Color3.fromHex("#e0f4ff"),
    Placeholder = Color3.fromHex("#557799"),
    Button      = _WG({["0"]={Color=Color3.fromHex("#005599"),Transparency=0},["100"]={Color=Color3.fromHex("#0099cc"),Transparency=0}},{Rotation=45},Color3.fromHex("#0077aa")),
    Icon        = Color3.fromHex("#00ccff"),
})

WindUI:AddTheme({
    Name        = "Toxic Green",
    Accent      = _WG({["0"]={Color=Color3.fromHex("#001400"),Transparency=0},["100"]={Color=Color3.fromHex("#1a5200"),Transparency=0}},{Rotation=45},Color3.fromHex("#0d3300")),
    Outline     = Color3.fromHex("#aaff00"),
    Text        = Color3.fromHex("#ddffcc"),
    Placeholder = Color3.fromHex("#557744"),
    Button      = _WG({["0"]={Color=Color3.fromHex("#336600"),Transparency=0},["100"]={Color=Color3.fromHex("#88cc00"),Transparency=0}},{Rotation=45},Color3.fromHex("#669900")),
    Icon        = Color3.fromHex("#aaff00"),
})

WindUI:AddTheme({
    Name        = "Royal Purple",
    Accent      = _WG({["0"]={Color=Color3.fromHex("#0d001a"),Transparency=0},["100"]={Color=Color3.fromHex("#4b0082"),Transparency=0}},{Rotation=45},Color3.fromHex("#29004d")),
    Outline     = Color3.fromHex("#cc66ff"),
    Text        = Color3.fromHex("#f0e0ff"),
    Placeholder = Color3.fromHex("#775588"),
    Button      = _WG({["0"]={Color=Color3.fromHex("#660099"),Transparency=0},["100"]={Color=Color3.fromHex("#aa33ff"),Transparency=0}},{Rotation=45},Color3.fromHex("#8800cc")),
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

    -- Fallback: scan every 3s (event sudah handle real-time, fallback tidak perlu sering)
    while true do
        task.wait(3)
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
-- ── Executor Detection ───────────────────────────────────────────────
local function _detectExecutor()
    local name = "Unknown"
    pcall(function()
        if identifyexecutor then
            name = identifyexecutor()
        elseif getexecutorname then
            name = getexecutorname()
        end
    end)
    if name == "Unknown" then
        pcall(function()
            if syn           then name = "Synapse X"
            elseif KRNL_LOADED then name = "KRNL"
            elseif fluxus    then name = "Fluxus"
            elseif ScriptWare then name = "Script-Ware"
            elseif solara    then name = "Solara"
            elseif Delta     then name = "Delta"
            elseif Electron  then name = "Electron"
            elseif AWP_LOADED then name = "AWP"
            elseif xeno       then name = "Xeno"
            elseif Velocity   then name = "Velocity"
            elseif velocity   then name = "Velocity"
            elseif Potassium  then name = "Potassium"
            elseif potassium  then name = "Potassium"
            elseif Medium     then name = "Medium"
            elseif medium     then name = "Medium"
            end
        end)
    end
    return name
end

local EXECUTOR_NAME = _detectExecutor()

-- Icon per executor (rbxassetid — update IDs as needed)
local _EXECUTOR_ICONS = {
    ["Synapse X"]   = "rbxassetid://18728897561",
    ["Synapse Z"]   = "rbxassetid://18728897561",
    ["KRNL"]        = "rbxassetid://10616145413",
    ["Fluxus"]      = "rbxassetid://10467554036",
    ["Script-Ware"] = "rbxassetid://10467568739",
    ["Solara"]      = "rbxassetid://18778344390",
    ["Delta"]       = "rbxassetid://18778399066",
    ["Electron"]    = "rbxassetid://18778371852",
    ["AWP"]         = "rbxassetid://18778361820",
    ["Xeno"]        = "rbxassetid://18778382345",
    ["Velocity"]    = "rbxassetid://18778410234",
    ["Potassium"]   = "rbxassetid://18778421567",
    ["Medium"]      = "rbxassetid://18778398123",
}
local EXECUTOR_ICON = _EXECUTOR_ICONS[EXECUTOR_NAME] or "rbxassetid://84945967838680"
-- ─────────────────────────────────────────────────────────────────────

local Window = WindUI:CreateWindow({
    Title       = '<font color="rgb(255,0,0)">XINNZ</font> <font color="rgb(255,80,80)">HUB</font> <font color="rgb(255,215,0)">PREMIUM</font>',
    Author      = "by Xinnz  |  " .. EXECUTOR_NAME,
    Icon        = EXECUTOR_ICON,
    IconSize    = 32,
    Folder      = "XinnzHub",
    Theme       = "Blood Red",

    Size        = UDim2.fromOffset(700, 420),
    MinSize     = Vector2.new(560, 350),
    MaxSize     = Vector2.new(860, 580),
    Resizable   = true,
    AutoScale   = true,

    Transparent = true,
    Acrylic     = true,
    NewElements = true,
    HasOutline  = true,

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

    User = { Enabled = false, Anonymous = true },
})

-- ── Tags & FPS monitor ────────────────────────────────────────────────────
local _fpsTag = Window:Tag({ Title = "FPS: --", Color = Color3.fromRGB(0, 255, 100) })
Window:Tag({ Title = "👤 " .. (game.Players.LocalPlayer and game.Players.LocalPlayer.Name or "?"),
    Color = Color3.fromRGB(255, 60, 60) })
Window:Tag({ Title = "👑 PREMIUM",  Color = Color3.fromRGB(255, 215, 0) })
Window:Tag({ Title = "🟢 WORKING",  Color = Color3.fromRGB(0, 255, 100) })

do
    local _fpsFrames, _fpsLast = 0, os.clock()
    game:GetService("RunService").Heartbeat:Connect(function()
        _fpsFrames += 1
        if os.clock() - _fpsLast >= 1 then
            local fps = _fpsFrames
            _fpsFrames = 0
            _fpsLast   = os.clock()
            pcall(function()
                _fpsTag:SetTitle("FPS: " .. fps)
                if fps >= 60 then
                    _fpsTag:SetColor(Color3.fromRGB(0, 255, 100))
                elseif fps >= 30 then
                    _fpsTag:SetColor(Color3.fromRGB(255, 255, 0))
                else
                    _fpsTag:SetColor(Color3.fromRGB(255, 0, 0))
                end
            end)
        end
    end)
end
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
    LoadAll  = wrapTab(Window:Tab({ Title = "Bypass Streaming", Icon = "layers"        })),
    Upload   = wrapTab(Window:Tab({ Title = "Upload",   Icon = "upload"        })),
    Info     = wrapTab(Window:Tab({ Title = "Info",     Icon = "info"          })),
    Player   = wrapTab(Window:Tab({ Title = "Player",   Icon = "user"          })),
    Settings = wrapTab(Window:Tab({ Title = "Settings", Icon = "settings"      })),
    Misc     = wrapTab(Window:Tab({ Title = "Misc",     Icon = "wrench"        })),
}

local statusParagraph     = Tabs.Main:AddParagraph({ Title = "STATUS",   Content = "◉ Ready" })
local function setStatus(msg)
    pcall(function() statusParagraph:Set({ Content = tostring(msg) }) end)
end
local loadStatusParagraph = Tabs.LoadAll:AddParagraph({ Title = "◈ Status", Content = "○ Bypass Streaming  OFF" })
local function _setLoadStatus(title, content)
    pcall(function() loadStatusParagraph:Set({ Title = title, Content = content }) end)
end

-- ══════════════════════════════════════════════════════════════════
-- PLAYER PROFILE CARD — Auto muncul saat execute
-- ══════════════════════════════════════════════════════════════════
do
    local _pName    = LocalPlayer.Name
    local _pDisplay = LocalPlayer.DisplayName
    local _pId      = LocalPlayer.UserId

    -- ── Info teks di Player Tab ─────────────────────────────────
    Tabs.Player:AddSection({ Title = "◈ My Profile" })
    Tabs.Player:AddParagraph({
        Title   = "👤 " .. _pDisplay .. "  (@" .. _pName .. ")",
        Content = "User ID   : " .. tostring(_pId)
            .. "\nAkun umur : " .. tostring(LocalPlayer.AccountAge or "?") .. " hari"
            .. "\nTeam      : " .. tostring(LocalPlayer.Team and LocalPlayer.Team.Name or "None"),
    })

    -- ── Avatar Card (floating, pojok kanan atas) ────────────────
    task.spawn(function()
        -- Ambil URL thumbnail avatar
        local thumbUrl = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(_pId) .. "&w=420&h=420"
        pcall(function()
            local url = Players:GetUserThumbnailAsync(
                _pId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
            if url and #url > 5 then thumbUrl = url end
        end)

        pcall(function()
            -- Hapus card lama kalau ada
            local old = PlayerGui:FindFirstChild("XinnzProfileCard")
            if old then old:Destroy() end

            local sg = Instance.new("ScreenGui")
            sg.Name           = "XinnzProfileCard"
            sg.ResetOnSpawn   = false
            sg.DisplayOrder   = 150
            sg.IgnoreGuiInset = true
            sg.Parent         = PlayerGui

            -- Card utama
            local card = Instance.new("Frame", sg)
            card.Size                   = UDim2.fromOffset(210, 66)
            card.Position               = UDim2.new(1, 10, 0, 10)  -- mulai di luar layar
            card.BackgroundColor3       = Color3.fromRGB(10, 8, 20)
            card.BackgroundTransparency = 0.08
            card.BorderSizePixel        = 0
            Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
            local cardStroke = Instance.new("UIStroke", card)
            cardStroke.Color     = Color3.fromRGB(200, 0, 0)
            cardStroke.Thickness = 1.5

            -- Tombol close [X]
            local closeBtn = Instance.new("TextButton", card)
            closeBtn.Size                   = UDim2.fromOffset(18, 18)
            closeBtn.Position               = UDim2.new(1, -22, 0, 4)
            closeBtn.BackgroundTransparency = 1
            closeBtn.Text                   = "✕"
            closeBtn.TextColor3             = Color3.fromRGB(160, 80, 80)
            closeBtn.Font                   = Enum.Font.GothamBold
            closeBtn.TextSize               = 11
            closeBtn.ZIndex                 = 10
            closeBtn.MouseButton1Click:Connect(function()
                TweenService:Create(card,
                    TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
                    { Position = UDim2.new(1, 10, 0, 10) }
                ):Play()
                task.delay(0.35, function() pcall(function() sg:Destroy() end) end)
            end)

            -- Lingkaran avatar
            local avatarBg = Instance.new("Frame", card)
            avatarBg.Size             = UDim2.fromOffset(52, 52)
            avatarBg.Position         = UDim2.fromOffset(7, 7)
            avatarBg.BackgroundColor3 = Color3.fromRGB(40, 0, 0)
            avatarBg.BorderSizePixel  = 0
            Instance.new("UICorner", avatarBg).CornerRadius = UDim.new(1, 0)
            local avatarStroke = Instance.new("UIStroke", avatarBg)
            avatarStroke.Color     = Color3.fromRGB(255, 40, 40)
            avatarStroke.Thickness = 1.5

            local avatarImg = Instance.new("ImageLabel", avatarBg)
            avatarImg.Size                   = UDim2.fromScale(1, 1)
            avatarImg.BackgroundTransparency = 1
            avatarImg.Image                  = thumbUrl
            avatarImg.ScaleType              = Enum.ScaleType.Crop
            Instance.new("UICorner", avatarImg).CornerRadius = UDim.new(1, 0)

            -- Display name
            local displayLbl = Instance.new("TextLabel", card)
            displayLbl.Size                   = UDim2.new(1, -72, 0, 24)
            displayLbl.Position               = UDim2.fromOffset(65, 7)
            displayLbl.BackgroundTransparency = 1
            displayLbl.Text                   = _pDisplay
            displayLbl.Font                   = Enum.Font.GothamBold
            displayLbl.TextSize               = 13
            displayLbl.TextColor3             = Color3.new(1, 1, 1)
            displayLbl.TextXAlignment         = Enum.TextXAlignment.Left
            displayLbl.TextTruncate           = Enum.TextTruncate.AtEnd

            -- @username
            local userLbl = Instance.new("TextLabel", card)
            userLbl.Size                   = UDim2.new(1, -72, 0, 18)
            userLbl.Position               = UDim2.fromOffset(65, 29)
            userLbl.BackgroundTransparency = 1
            userLbl.Text                   = "@" .. _pName
            userLbl.Font                   = Enum.Font.Gotham
            userLbl.TextSize               = 11
            userLbl.TextColor3             = Color3.fromRGB(220, 100, 100)
            userLbl.TextXAlignment         = Enum.TextXAlignment.Left
            userLbl.TextTruncate           = Enum.TextTruncate.AtEnd

            -- Badge bawah
            local badgeLbl = Instance.new("TextLabel", card)
            badgeLbl.Size                   = UDim2.new(1, -72, 0, 14)
            badgeLbl.Position               = UDim2.fromOffset(65, 46)
            badgeLbl.BackgroundTransparency = 1
            badgeLbl.Text                   = "✦ Xinnz Premium"
            badgeLbl.Font                   = Enum.Font.Gotham
            badgeLbl.TextSize               = 9
            badgeLbl.TextColor3             = Color3.fromRGB(255, 215, 0)
            badgeLbl.TextXAlignment         = Enum.TextXAlignment.Left

            -- Animasi slide masuk dari kanan
            task.wait(0.5)
            TweenService:Create(card,
                TweenInfo.new(0.45, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
                { Position = UDim2.new(1, -220, 0, 10) }
            ):Play()
        end)
    end)
end
-- ══════════════════════════════════════════════════════════════════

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
    -- Load All filter lists (comma-separated names, case-insensitive)
    LAWhitelist="",   -- if non-empty: ONLY cache instances whose name matches
    LABlacklist="Effect,Debris,Particle,Smoke,Fire,Sparkles,Trail,Explosion",  -- always skip these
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
    return ({RBXL=".rbxl",RBXLX=".rbxlx",RBXM=".rbxm",RBXMX=".rbxmx"})[(CFG.OutputFormat or "RBXLX"):upper()] or ".rbxlx"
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
            XNotify({Title="✕ Webhook",Content="HTTP request not found!",Duration=4,Color=Color3.fromRGB(220,60,70)})
            return
        end

        local embedJson = HS:JSONEncode({
            username   = "Xinnz Hub",
            avatar_url = "https://i.pinimg.com/736x/be/3b/1e/be3b1e0db11cd0eaf765dae647d939fd.jpg",
            embeds = {{
                title       = "✓ Game Copied",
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
            XNotify({Title="✓ Webhook Sent",Content="File sent to Discord!",Duration=4,Color=Color3.fromRGB(40,200,100)})
        else
            XNotify({Title="✕ Webhook Failed",Content="Check webhook URL / HTTP.",Duration=4,Color=Color3.fromRGB(220,60,70)})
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
                    Title   = "◈ Auto-Backup",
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
        task.wait(10)  -- check every 10 seconds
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
            XNotify({ Title="◎ Status", Content="Copying: " .. tostring(isCopying)
                .. "\nLA Active: " .. tostring(LA_ACTIVE), Duration=5 })
        elseif msg == "!help" then
            XNotify({ Title="◈ Chat Commands",
                Content="!copy — copy noscript\n!copy script\n!upload\n!status",
                Duration=8 })
        end
    end)
end)
-- ── Load All Variables (untuk kompatibiliti doCopy) ──
local LA_ACTIVE  = false
local _lpActive  = false
local _lpCached  = {}
local cacheFolder = Instance.new("Folder")
cacheFolder.Name = "_LoadAllCache"
cacheFolder.Archivable = true
cacheFolder.Parent = workspace

--[[
    LOAD ALL MODELS HYBRID v5.2 - FUNCTION ONLY
    Batch Processing + No Freeze + No Clone
    4-Layer Protection: Anti Stream Out 100%
    Folder: XinnzModels
    Part di-group sesuai Model asli!
--]]

local bypassActive            = false
local preservedFolder         = Instance.new("Folder")
preservedFolder.Name          = "XinnzModels"
preservedFolder.Parent        = workspace

local handled                 = {}
local trackedParts            = {}
local isProcessing            = false
local renderSteppedConnection = nil

-- Simpan Model asli tiap part
local partToModelMap = {}  -- [part] = modelContainer

local function lockPart(part)
    if not part or not part:IsA("BasePart") then return end
    part.Anchored = true
    -- CanCollide TIDAK diubah → cegah karakter jatuh nembus lantai
end

-- Cari atau buat Model container untuk part ini
local function getOrCreateModelContainer(part)
    if partToModelMap[part] then
        return partToModelMap[part]
    end

    local originalModel = part:FindFirstAncestorOfClass("Model")
    local containerName = originalModel and originalModel.Name or "UnknownModel"

    local container = preservedFolder:FindFirstChild(containerName)
    if not container or not container:IsA("Model") then
        container = Instance.new("Model")
        container.Name   = containerName
        container.Parent = preservedFolder
    end

    partToModelMap[part] = container
    return container
end

local function safeReparent(part)
    if handled[part] then return end
    if not part or not part.Parent then return end
    if part.Parent == preservedFolder then return end

    local currentParent = part.Parent
    if currentParent:IsA("Model") and currentParent.Parent == preservedFolder then
        trackedParts[part] = true
        return -- Sudah aman
    end

    local originalCFrame = part.CFrame
    handled[part] = true

    local container = getOrCreateModelContainer(part)
    part.Parent = container
    lockPart(part)
    part.CFrame = originalCFrame

    handled[part] = nil
    trackedParts[part] = true
end

local function secureAllParts()
    if isProcessing then return 0 end
    isProcessing = true
    local allParts = {}
    for _, part in ipairs(workspace:GetDescendants()) do
        if part:IsA("BasePart") then
            local model = part:FindFirstAncestorOfClass("Model")
            if model and model:FindFirstChild("Humanoid") then continue end
            local inXinnz = false
            local p = part.Parent
            while p do
                if p == preservedFolder then
                    inXinnz = true
                    break
                end
                p = p.Parent
            end
            if not inXinnz and not trackedParts[part] then
                table.insert(allParts, part)
            end
        end
    end
    local total = #allParts
    if total == 0 then isProcessing = false; return 0 end
    task.spawn(function()
        for i, part in ipairs(allParts) do
            if not bypassActive then break end
            pcall(function() safeReparent(part) end)
            if i % 50 == 0 then task.wait(0.01) end
        end
        isProcessing = false
    end)
    return total
end

function getPreservedCount()
    local count = 0
    pcall(function()
        for _, model in ipairs(preservedFolder:GetChildren()) do
            if model:IsA("Model") then
                for _, part in ipairs(model:GetDescendants()) do
                    if part:IsA("BasePart") then count = count + 1 end
                end
            end
        end
    end)
    return count
end

function getModelCount()
    local count = 0
    pcall(function()
        for _, child in ipairs(preservedFolder:GetChildren()) do
            if child:IsA("Model") then count = count + 1 end
        end
    end)
    return count
end

function enableBypass()
    if bypassActive then return end
    bypassActive = true
    LA_ACTIVE    = true

    if sethiddenproperty then
        pcall(function() sethiddenproperty(workspace, "StreamingMinRadius", math.huge) end)
    end

    renderSteppedConnection = RunService.RenderStepped:Connect(function()
        if bypassActive then
            pcall(function() workspace.StreamingMinDistance = math.huge end)
        end
    end)

    task.spawn(function()
        local models = {}
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("Model") then table.insert(models, d) end
        end
        for i, model in ipairs(models) do
            if not bypassActive then break end
            pcall(function() model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent end)
            if i % 100 == 0 then task.wait(0.01) end
        end
    end)

    secureAllParts()

    _setLoadStatus("◉ Status", "Bypass Streaming  ON")
    XNotify({
        Title    = "◉ Bypass Streaming",
        Content  = "Bypass Streaming ON | Parts: " .. getPreservedCount() .. " | Models: " .. getModelCount(),
        Duration = 3,
        Color    = Color3.fromRGB(40, 200, 100),
    })
    print("Bypass Streaming ON")
end

function disableBypass()
    bypassActive = false
    LA_ACTIVE    = false
    if renderSteppedConnection then
        renderSteppedConnection:Disconnect()
        renderSteppedConnection = nil
    end
    _setLoadStatus("○ Status", "Bypass Streaming  OFF")
    XNotify({
        Title    = "Bypass Streaming",
        Content  = "Bypass Streaming OFF. | Parts: " .. getPreservedCount() .. " | Models: " .. getModelCount(),
        Duration = 3,
    })
end

function toggleBypass()
    if bypassActive then disableBypass() else enableBypass() end
end

workspace.DescendantAdded:Connect(function(descendant)
    if not bypassActive then return end
    if descendant:IsA("Model") then
        pcall(function() descendant.ModelStreamingMode = Enum.ModelStreamingMode.Persistent end)
    end
    if descendant:IsA("BasePart") then
        local model = descendant:FindFirstAncestorOfClass("Model")
        if model and model:FindFirstChild("Humanoid") then return end
        task.wait(0.05)
        if descendant and descendant.Parent then
            local inXinnz = false
            local p = descendant.Parent
            while p do
                if p == preservedFolder then inXinnz = true; break end
                p = p.Parent
            end
            if not inXinnz then
                pcall(function() safeReparent(descendant) end)
            end
        end
    end
end)

workspace.DescendantRemoving:Connect(function(part)
    if not bypassActive then return end
    if not part:IsA("BasePart") then return end
    if handled[part] then return end
    local model = part:FindFirstAncestorOfClass("Model")
    if model and model:FindFirstChild("Humanoid") then return end
    pcall(function() safeReparent(part) end)
end)

-- Safety net tiap 10 detik
task.spawn(function()
    while true do
        task.wait(10)
        if bypassActive and not isProcessing then
            secureAllParts()
        end
    end
end)

local function _laStart() enableBypass()  end
local function _laStop()  disableBypass() end

local function _laStartLP() end
local function _laStopLP()  end
local _lpStatusParagraph = nil
local function isCacheable() return true end
local function _passesFilter() return true end
local _cachedCount = 0
local _classCount  = {}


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
            "https://raw.githubusercontent.com/luau/UniversalSynSaveInstance/main/saveinstance.luau",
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
    -- Most modern executors (Delta, AWP, Wave, Comet, KRNL, Synapse) expose saveinstance globally
    if saveinstance then return saveinstance end
    -- Synapse X legacy
    if syn and syn.save_instance then return syn.save_instance end
    if syn and syn.saveinstance  then return syn.saveinstance  end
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

    local ext        = _getExt()
    local cleanFname = fname:gsub("%.[a-zA-Z]+$", "")
    local fullPath   = folder .. "/" .. cleanFname .. ext

    local _restore, _mtRestore = _applySaveBypass()

    -- Inject BlurEffect credit (baked into saved file)
    local _creditBlur = nil
    pcall(function()
        local Lighting = game:GetService("Lighting")
        local old = Lighting:FindFirstChild("Xinnz Hub")
        if old then old:Destroy() end
        local blur = Instance.new("BlurEffect")
        blur.Name   = "XinnzBlur"
        blur.Size   = 56
        blur.Parent = Lighting
        _creditBlur = blur
    end)

    local ok, err = pcall(function()
        if mode == "terrain" then
            -- Copy + Terrain + Script
            local synsaveinstance = loadstring(
                game:HttpGet(
                    "https://raw.githubusercontent.com/verysigmapro/UniversalSynSaveInstance-With-Save-Terrain/refs/heads/main/saveinstance_rewrite.luau",
                    true),
                "saveinstance")()
            local SaveinstanceOptions = { usekonstantdecompiler = true, FilePath = fullPath }
            synsaveinstance(SaveinstanceOptions)
        else
            -- Copy + Script (standard UniversalSynSaveInstance)
            local Params = {
                RepoURL = "https://raw.githubusercontent.com/luau/UniversalSynSaveInstance/main/",
                SSI     = "saveinstance",
            }
            local synsaveinstance = loadstring(
                game:HttpGet(Params.RepoURL .. Params.SSI .. ".luau", true),
                Params.SSI)()
            local Options = {
                usekonstantdecompiler = true,
                FilePath = fullPath,
            }
            synsaveinstance(Options)
        end
    end)

    -- Clean up credit blur from live game (it's now baked into the file)
    task.wait(1)
    pcall(function() if _creditBlur then _creditBlur:Destroy() end end)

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
    local _copyStage = "Starting…"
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
                string.format("%s%s  %d%%",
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
            _copyStage = string.format("%d instances found", instCount)
            _copyProg  = 0.12
            task.wait(0.15)
            if cancelled then return end
            local fname  = applyTemplate(CFG.FilenameTemplate)
            local folder = CFG.SaveFolder
            local saveOk  = false
            local saveErr = "unknown"
            local savedPath = nil
            -- Freeze Load All during copy so no new clones appear during saveinstance
            _copyStage = "Freeze Load All…"
            _copyProg  = 0.18
            local _wasLAActive = LA_ACTIVE
            local _wasLPActive = _lpActive
            if LA_ACTIVE  then LA_ACTIVE  = false end
            if _lpActive  then _lpActive  = false end
            task.wait(0.15)
            -- Clone-based: no force-stream needed, all clones already exist in cacheFolder
            _copyStage = "Preparing to save…"
            _copyProg  = 0.22

            _copyStage = "Checking duplicates..."
            _copyProg  = 0.27
            -- ── FIX 5: Duplicate Check ────────────────────────────────────────
            if CFG.DupCheck then
                local checkPath = folder .. "/" .. fname .. _getExt()
                local fileExists = false
                pcall(function() fileExists = isfile(checkPath) end)
                if fileExists then
                    local sz = _getFileSize(checkPath)
                    updateFeatureModal("⚠ Duplicate detected!\n" .. fname .. _getExt()
                        .. "\n(" .. fmtBytes(sz) .. ")\nSkipping…", 0.5)
                    task.wait(2)
                    closeFeatureModal()
                    isCopying = false
                    XNotify({
                        Title   = "⚠ Duplicate Check",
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
                        _copyStage = string.format("⚠ Attempt %d  retrying…", attempt)
                        _copyProg  = 0.15
                        task.wait(2)
                    end
                end
            end  -- end save attempt loop

            if cancelled then return end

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
            end
            if saveOk then
                local sizeStr = fmtBytes(fileSize)
                _copyStage = string.format("✓ Saved  %s", sizeStr)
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
                setStatus("✓ Copy OK — " .. mode .. " — " .. safeDate())
                XNotify({
                    Title   = "✓ Copy Done",
                    Content = "Mode: " .. mode .. "\nSize: " .. sizeStr,
                    Duration = 6,
                    Color   = Color3.fromRGB(40, 200, 100)
                })
                if CFG.AutoUpload and doUploadSync then task.spawn(doUploadSync) end
            else
                local shortErr = tostring(saveErr):sub(1, 100)
                updateFeatureModal("✕ Copy failed\n" .. shortErr, 0)
                addStat(false, 0)
                pushHistory({
                    mode     = mode, trigger = trigger,
                    gameName = getRealGameName(), size = "0",
                    success  = false, date = safeDate(),
                })
                playSound(0.6)
                task.wait(2.5)
                closeFeatureModal()
                setStatus("✕ Copy failed — " .. mode)
                XNotify({
                    Title   = "✕ Copy Failed",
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
            setStatus("✕ Error: " .. msg)
            XNotify({ Title = "✕ Error", Content = msg, Duration = 6, Color = Color3.fromRGB(220, 60, 70) })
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
    showFeatureModal("Upload File", "↑", "Preparing upload…", function() cancelled = true end)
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
            updateFeatureModal("✕ File not found\nRun Copy first.", 0)
            task.wait(2) closeFeatureModal()
            XNotify({ Title="Upload", Content="Game file not found.\nRun Copy first.", Duration=4, Color=Color3.fromRGB(220,60,70) })
            return
        end
        updateFeatureModal("◌ Reading file…\n" .. latestFile:match("[^/\\]+$"), 0.3)
        task.wait(0.2)
        if cancelled then closeFeatureModal() return end
        local fileData = ""
        local readOk = false
        pcall(function()
            fileData = readfile(latestFile)
            readOk = fileData ~= nil and #fileData > 0
        end)
        if not readOk or #fileData < 10 then
            updateFeatureModal("✕ File empty or corrupt\nRedo Copy.", 0)
            task.wait(2) closeFeatureModal()
            XNotify({ Title="Upload", Content="File empty/corrupt. Redo Copy first.", Duration=4, Color=Color3.fromRGB(220,60,70) })
            return
        end
        local service = CFG.UploadService or "catbox.moe"
        local fname   = latestFile:match("[^/\\]+$") or ("xinnz." .. (tostring(CFG.OutputFormat) or "RBXLX"):lower())
        local fileSize = #fileData
        updateFeatureModal(string.format("↑ Uploading to %s…\n%s (%s)", service, fname, fmtBytes(fileSize)), 0.5)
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
            updateFeatureModal("⚠ Failed at " .. service .. "...\nFalling back to catbox.moe...", 0.4)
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
            updateFeatureModal("✓ Upload complete\n" .. link, 1)
            pcall(function()
                local lf = DATA.."/saves/links.txt"
                local prev = ""
                if isfile(lf) then prev = readfile(lf) end
                writefile(lf, link.."\n"..prev)
            end)
            _sendToUserWebhook(link, fname, fileSize, fileData)
            playSound(1.5)
            task.wait(2) closeFeatureModal()
            XNotify({ Title="✓ Upload Done", Content=link, Duration=10, Color=Color3.fromRGB(40,200,100) })
        else
            updateFeatureModal("✕ Upload failed\nHTTP on? Format RBXLX?\nCheck internet.", 0)
            playSound(0.6)
            task.wait(3) closeFeatureModal()
            XNotify({ Title="✕ Upload Failed", Content="HTTP active? Format RBXLX?\nTry again.", Duration=5, Color=Color3.fromRGB(220,60,70) })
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
    hint.Text                   = "↑ WASD + Q/E active"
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

Tabs.Main:AddSection({ Title = "Copy Options" })

-- Check executor decompile support
Tabs.Main:AddButton({ Title = "◎ Check Decompile Support", Callback = function()
    local function has(name)
        local ok = false
        pcall(function()
            local v = rawget(getfenv and getfenv(0) or _G, name)
            ok = type(v) == "function"
        end)
        if not ok then
            pcall(function()
                ok = type(_G[name]) == "function"
            end)
        end
        return ok
    end

    -- Core decompile functions
    local hasGetBytecode   = has("getscriptbytecode")
    local hasDecompile     = has("decompile")
    local hasGetSource     = has("getscriptsource")
    local hasGetScripts    = has("getrunningscripts") or has("getscripts")
    local hasIsLClosure    = has("islclosure") or has("is_l_closure")

    -- File & HTTP
    local hasWritefile     = has("writefile")
    local hasRequest       = has("request") or has("http_request") or has("syn") and type(syn) == "table"
    local hasReadfile      = has("readfile")

    -- Overall verdict
    local level
    local verdict
    if hasGetBytecode and hasDecompile then
        level   = "[FULL]"
        verdict = "Full decompile support.\nCopy + Script will include decompiled scripts."
    elseif hasGetBytecode then
        level   = "[PARTIAL]"
        verdict = "Bytecode extraction available.\nUSS will extract scripts without source decompile."
    elseif hasGetSource then
        level   = "[PARTIAL]"
        verdict = "getscriptsource available.\nSome script sources may be extracted."
    else
        level   = "[NONE]"
        verdict = "No decompile support detected.\nScripts will not be included in copy."
    end

    local function tick(b) return b and "[YES] " or "[ NO] " end

    local info = string.format(
        "[Decompile]\n" ..
        "%sgetscriptbytecode\n" ..
        "%sdecompile\n" ..
        "%sgetscriptsource\n" ..
        "%sgetrunningscripts\n" ..
        "%sislclosure\n\n" ..
        "[File & HTTP]\n" ..
        "%swritefile\n" ..
        "%sreadfile\n" ..
        "%sHTTP request\n\n" ..
        "[Verdict]\n" ..
        "%s\n%s",
        tick(hasGetBytecode), tick(hasDecompile), tick(hasGetSource),
        tick(hasGetScripts), tick(hasIsLClosure),
        tick(hasWritefile), tick(hasReadfile), tick(hasRequest),
        level, verdict
    )

    XShowModal({
        Title    = "Decompile Support Check",
        Icon     = "◎",
        Content  = info,
        Progress = 1,
    })
    do
        local t = _modalToken
        task.delay(12, function() if _modalToken == t then XCloseModal() end end)
    end
end })
Tabs.Main:AddButton({ Title = "◈ Copy Without Script", Callback = function()
    if isCopying then XNotify({ Title="Busy", Content="Already copying, please wait.", Duration=3, Color=Color3.fromRGB(220,150,40) }) return end
    isCopying = true
    local _done = false
    showFeatureModal("◈ Copy Without Script", "☰", "Initializing…", function() _done = true end)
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
        pcall(updateFeatureModal, ok and "✓ Saved!" or "✕ Failed!", ok and 1.0 or 0)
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
            XNotify({ Title="✓ Copy", Content="Saved without scripts!", Duration=4, Color=Color3.fromRGB(40,200,100) })
        else
            XNotify({ Title="✕ Copy Failed", Content=tostring(err):sub(1,120), Duration=5, Color=Color3.fromRGB(220,60,70) })
        end
        isCopying = false
    end)
end })
Tabs.Main:AddButton({ Title = "◈ Copy With Script", Callback = function()
    if isCopying then XNotify({ Title="Busy", Content="Already copying, please wait.", Duration=3, Color=Color3.fromRGB(220,150,40) }) return end
    isCopying = true
    local _done = false
    showFeatureModal("◈ Copy With Script", "☰", "Initializing…", function() _done = true end)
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
            -- BlurEffect credit
            local _cb = nil
            pcall(function()
                local L=game:GetService("Lighting"); local old=L:FindFirstChild("Xinnz Hub"); if old then old:Destroy() end
                local b=Instance.new("BlurEffect"); b.Name="XinnzBlur"; b.Size=56; b.Parent=L; _cb=b
            end)
            local _saveOk, _saveErr = pcall(function()
                synsaveinstance({ usekonstantdecompiler = true, FilePath = folder .. "/" .. fname })
            end)
            task.wait(1)
        pcall(function() if _cb then _cb:Destroy() end end)
            if not _saveOk then error(_saveErr) end
        end)
        _done = true
        pcall(updateFeatureModal, ok and "✓ Saved!" or "✕ Failed!", ok and 1.0 or 0)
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
            XNotify({ Title="✓ Copy", Content="Saved with scripts!", Duration=4, Color=Color3.fromRGB(40,200,100) })
        else
            XNotify({ Title="✕ Copy Failed", Content=tostring(err):sub(1,120), Duration=5, Color=Color3.fromRGB(220,60,70) })
        end
        isCopying = false
    end)
end })


Tabs.Main:AddSection({ Title = "Copy + Terrain" })

Tabs.Main:AddButton({ Title = "◈ Copy + Terrain  (No Script)", Callback = function()
    if isCopying then XNotify({Title="Busy",Content="Already copying.",Duration=3,Color=Color3.fromRGB(220,150,40)}) return end
    isCopying = true
    local _cS, _cP, _cD = "Starting…", 0, false
    showFeatureModal("◈ Copy + Terrain  (No Script)", "☰", "Starting…", function() _cD=true end)
    task.spawn(function()
        local sc=0
        while not _cD do
            if sc<_cP then sc=math.min(sc+0.01,_cP) end
            pcall(updateFeatureModal,("◈ Terrain  No Script\n\n▶ "..tostring(_cS)..
                "\n\n"..string.format("%s%s  %d%%",string.rep("█",math.floor(sc*20)),string.rep("░",20-math.floor(sc*20)),math.floor(sc*100))),sc)
            task.wait(0.05)
        end
    end)
    task.spawn(function()
        -- Build file path from CFG (SaveFolder + format extension)
        local folder   = CFG.SaveFolder
        local fname    = applyTemplate(CFG.FilenameTemplate):gsub("%.[a-zA-Z]+$","")
        local ext      = _getExt()
        local fullPath = folder.."/"..fname..ext
        pcall(function() if not isfolder(folder) then makefolder(folder) end end)

        _cS,_cP="Injecting credit…",0.1
        local _cb=nil
        pcall(function()
            local L=game:GetService("Lighting"); local old=L:FindFirstChild("XinnzBlur"); if old then old:Destroy() end
            local b=Instance.new("BlurEffect"); b.Name="XinnzBlur"; b.Size=56; b.Parent=L; _cb=b
        end)
        _cS,_cP="Saving terrain (no script)…",0.35
        local ok,err=pcall(function()
            local synsaveinstance=loadstring(game:HttpGet("https://raw.githubusercontent.com/verysigmapro/UniversalSynSaveInstance-With-Save-Terrain/refs/heads/main/saveinstance_rewrite.luau",true),"saveinstance")()
            local SaveinstanceOptions={usekonstantdecompiler=true, Decompile=false, FilePath=fullPath}
            synsaveinstance(SaveinstanceOptions)
        end)
        task.wait(1)
        pcall(function() if _cb then _cb:Destroy() end end)
        _cS,_cP,_cD=ok and "✓ Done!" or "✕ Failed!",ok and 1.0 or 0,true
        task.wait(0.4); closeFeatureModal()
        isCopying=false
        if ok then XNotify({Title="✓ Copy + Terrain",Content="Saved!\n"..fname..ext,Duration=4,Color=Color3.fromRGB(40,200,100)})
        else     XNotify({Title="✕ Copy + Terrain",Content=tostring(err):sub(1,120),Duration=5,Color=Color3.fromRGB(220,60,70)}) end
    end)
end })

Tabs.Main:AddButton({ Title = "◈ Copy + Terrain + Script", Callback = function()
    if isCopying then XNotify({Title="Busy",Content="Already copying.",Duration=3,Color=Color3.fromRGB(220,150,40)}) return end
    isCopying = true
    local _cS2, _cP2, _cD2 = "Starting…", 0, false
    showFeatureModal("◈ Copy + Terrain + Script", "☰", "Starting…", function() _cD2=true end)
    task.spawn(function()
        local sc=0
        while not _cD2 do
            if sc<_cP2 then sc=math.min(sc+0.01,_cP2) end
            pcall(updateFeatureModal,("◈ Terrain + Script\n\n▶ "..tostring(_cS2)..
                "\n\n"..string.format("%s%s  %d%%",string.rep("█",math.floor(sc*20)),string.rep("░",20-math.floor(sc*20)),math.floor(sc*100))),sc)
            task.wait(0.05)
        end
    end)
    task.spawn(function()
        -- Build file path from CFG (SaveFolder + format extension)
        local folder   = CFG.SaveFolder
        local fname    = applyTemplate(CFG.FilenameTemplate):gsub("%.[a-zA-Z]+$","")
        local ext      = _getExt()
        local fullPath = folder.."/"..fname..ext
        pcall(function() if not isfolder(folder) then makefolder(folder) end end)

        _cS2,_cP2="Injecting credit…",0.1
        local _cb2=nil
        pcall(function()
            local L=game:GetService("Lighting"); local old=L:FindFirstChild("XinnzBlur"); if old then old:Destroy() end
            local b=Instance.new("BlurEffect"); b.Name="XinnzBlur"; b.Size=56; b.Parent=L; _cb2=b
        end)
        _cS2,_cP2="Saving terrain + script…",0.35
        local ok2,err2=pcall(function()
            local synsaveinstance=loadstring(game:HttpGet("https://raw.githubusercontent.com/verysigmapro/UniversalSynSaveInstance-With-Save-Terrain/refs/heads/main/saveinstance_rewrite.luau",true),"saveinstance")()
            local SaveinstanceOptions={usekonstantdecompiler=true, FilePath=fullPath}
            synsaveinstance(SaveinstanceOptions)
        end)
        task.wait(1)
        pcall(function() if _cb2 then _cb2:Destroy() end end)
        _cS2,_cP2,_cD2=ok2 and "✓ Done!" or "✕ Failed!",ok2 and 1.0 or 0,true
        task.wait(0.4); closeFeatureModal()
        isCopying=false
        if ok2 then XNotify({Title="✓ Copy + Terrain + Script",Content="Saved!\n"..fname..ext,Duration=4,Color=Color3.fromRGB(40,200,100)})
        else      XNotify({Title="✕ Copy + Terrain",Content=tostring(err2):sub(1,120),Duration=5,Color=Color3.fromRGB(220,60,70)}) end
    end)
end })

Tabs.Main:AddButton({ Title = "▦ View Statistics", Callback = function()
    local s = loadStats()
    XShowModal({ Title="Copy Statistics", Icon="▦",
        Content=string.format("✓ Success: %d    ✕ Failed: %d\nTotal: %s", s.success or 0, s.fail or 0, fmtBytes(s.totalBytes or 0)),
        Progress=1 })
    do local _autoCloseToken = _modalToken; task.delay(4, function() if _modalToken == _autoCloseToken then XCloseModal() end end) end
end })
Tabs.Main:AddSection({ Title = "Settings" })
Tabs.Main:AddToggle("IgnorePlayers", { Title = "Ignore Players", Default = CFG.IgnorePlayers, Callback = function(v) CFG.IgnorePlayers = v saveCFG() end })
Tabs.Main:AddToggle("AutoOrganize",  { Title = "Auto-Organize File", Default = CFG.AutoOrganize, Callback = function(v) CFG.AutoOrganize = v saveCFG() end })
Tabs.Main:AddToggle("DupCheck",      { Title = "Duplicate Check", Default = CFG.DupCheck, Callback = function(v) CFG.DupCheck = v saveCFG() end })
Tabs.Main:AddSlider("RetryAttempts", { Title = "Retry Attempts", Default = CFG.RetryAttempts, Min = 1, Max = 5, Rounding = 1, Callback = function(v) CFG.RetryAttempts = v saveCFG() end })
do
    Tabs.Main:AddDropdown("OutputFormat", {
        Title    = "Output Format",
        Values   = {"RBXLX", "RBXL", "RBXM", "RBXMX"},
        Default  = CFG.OutputFormat,
        Callback = function(v)
            CFG.OutputFormat = v or "RBXLX"
            saveCFG()
            XNotify({ Title="Format", Content="Output: "..(v or "RBXLX"), Duration=2 })
        end
    })
end
Tabs.LoadAll:AddSection({ Title = "Control" })
Tabs.LoadAll:AddButton({ Title = "> Start Bypass Streaming", Callback = function()
    if LA_ACTIVE then
        XNotify({ Title="Bypass Streaming", Content="Already active!\nStop it first before restarting.", Duration=3 })
        return
    end
    _laStart()
end })
Tabs.LoadAll:AddButton({ Title = "○ Stop Bypass Streaming", Callback = function()
    if not LA_ACTIVE then
        XNotify({ Title="Bypass Streaming", Content="Not active.", Duration=2 })
        return
    end
    _laStop()
end })

Tabs.Upload:AddSection({ Title = "Webhook" })
Tabs.Upload:AddToggle("WebhookEnabled", { Title = "Send Link to Webhook", Default = CFG.WebhookEnabled,
    Callback = function(v) CFG.WebhookEnabled = v saveCFG() end })
Tabs.Upload:AddButton({ Title = "◎ Test Webhook", Callback = function()
    if WEBHOOK_URL == "" or WEBHOOK_URL == "PASTE_WEBHOOK_URL_HERE" then
        XNotify({Title="Webhook",Content="Webhook URL not set in script!",Duration=3,Color=Color3.fromRGB(220,60,70)})
        return
    end
    task.spawn(function()
        local HS = game:GetService("HttpService")
        local payload = HS:JSONEncode({
            username = "Xinnz Hub",
            avatar_url = "https://i.pinimg.com/736x/be/3b/1e/be3b1e0db11cd0eaf765dae647d939fd.jpg",
            embeds = {{ title="✓ Webhook Test", description="Webhook is connected to Xinnz Hub!", color=3066993 }}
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
        if ok then XNotify({Title="✓ Webhook OK",Content="Test message sent!",Duration=4,Color=Color3.fromRGB(40,200,100)})
        else XNotify({Title="✕ Webhook Failed",Content="Check URL or HTTP request.",Duration=4,Color=Color3.fromRGB(220,60,70)}) end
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
Tabs.Upload:AddButton({ Title = "↑ Upload Now", Callback = function() doUploadSync() end })
Tabs.Upload:AddButton({ Title = "→ View Links", Callback = function()
    local lf=DATA.."/saves/links.txt" local content="No links yet."
    if isfile(lf) then local lines={} for line in readfile(lf):gmatch("[^\n]+") do table.insert(lines,line) if #lines>=5 then break end end content=#lines>0 and table.concat(lines,"\n") or "No links yet." end
    XShowModal({Title="Upload Links (last 5)",Icon="→",Content=content,Progress=1}) do local _autoCloseToken = _modalToken; task.delay(8, function() if _modalToken == _autoCloseToken then XCloseModal() end end) end
end })
Tabs.Upload:AddButton({ Title = "◎ Test Upload", Callback = function()
    local tc='<?xml version="1.0"?><roblox version="4"><Item class="Model"><Properties><string name="Name">XinnzTest</string></Properties></Item></roblox>'
    local cancelled=false
    showFeatureModal("Test Upload","✕","Running test upload…",function() cancelled=true end)
    task.spawn(function()
        updateFeatureModal("Sending test file to catbox.moe...",0.4)
        local tn="xinnz_test_"..tostring(os.time())..".rbxlx"
        local bd="XBound"..tostring(os.time()) local CR="\r\n"
        local body="--"..bd..CR..'Content-Disposition: form-data; name="reqtype"'..CR..CR.."fileupload"..CR.."--"..bd..CR..'Content-Disposition: form-data; name="fileToUpload"; filename="'..tn..'"'..CR.."Content-Type: application/octet-stream"..CR..CR..tc..CR.."--"..bd.."--"..CR
        local ok2,resp=httpReq({Url="https://catbox.moe/user/api.php",Method="POST",Headers={["Content-Type"]="multipart/form-data; boundary="..bd},Body=body})
        local b2=getRespBody(resp) local link=nil
        if ok2 and not isHTMLResp(b2) then link=b2:match("^%s*(https?://[^%s\r\n]+)") end
        if link then updateFeatureModal("✓ Upload successful!\n"..link,1) playSound(1.5) task.wait(2) closeFeatureModal() XNotify({Title="✓ Test Upload OK",Content=link,Duration=8,Color=Color3.fromRGB(40,200,100)})
        else updateFeatureModal("✕ Upload failed.\nEnable HTTP requests.",0) playSound(0.6) task.wait(2) closeFeatureModal() XNotify({Title="✕ Test Upload Failed",Content="Switch format to RBXLX.",Duration=5,Color=Color3.fromRGB(220,60,70)}) end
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
        task.wait(5)
        pcall(function()
            local ping = math.floor(Players.LocalPlayer:GetNetworkPing() * 1000)
            local pingColor = ping < 80 and "✓" or ping < 150 and "⚠" or "✕"
            pingP:Set({ Content = pingColor .. " " .. ping .. " ms" })
        end)
    end
end)
local function refreshInfoTab()
    task.spawn(function()
        local cnt=countInst() local gn=getRealGameName() local s=loadStats()
        task.defer(function()
            pcall(function() gameNameP:Set({ Content = gn }) end)
            pcall(function() instancesP:Set({ Content = tostring(cnt) .. " instances" }) end)
            pcall(function() statsP:Set({ Content = "✓ Success: "..tostring(s.success or 0).."\n✕ Failed: "..tostring(s.fail or 0).."\nTotal: "..fmtBytes(s.totalBytes or 0) }) end)
        end)
    end)
end
Tabs.Info:AddSection({ Title = "History" })
Tabs.Info:AddButton({ Title = "↺ Refresh Info", Callback = function()
    refreshInfoTab()
    XNotify({ Title = "Info", Content = "Data updated!", Duration = 2 })
end })
Tabs.Info:AddButton({ Title = "◈ Recent History", Callback = function()
    local h = loadHistory()
    if #h == 0 then
        XShowModal({ Title="History", Icon="◈", Content="No copy history yet.", Progress=1 })
    else
        local e = h[1]
        XShowModal({ Title="Last Copy", Icon="◈",
            Content=string.format("Game: %s\nMode: %s\nSize: %s\nStatus: %s\nDate: %s",
                e.gameName or "?", e.mode or "?", e.size or "?",
                (e.success and "✓ OK") or "✕ FAILED", e.date or "?"), Progress=1 })
    end
    do local _autoCloseToken = _modalToken; task.delay(6, function() if _modalToken == _autoCloseToken then XCloseModal() end end) end
end })
Tabs.Info:AddButton({ Title = "✕ Clear History", Callback = function()
    Window:Dialog({ Title="Delete History", Content="Are you sure you want to clear all copy history?",
        Buttons={
            { Title="Delete", Callback=function() saveHistory({}) XNotify({Title="History",Content="History cleared!",Duration=3}) end },
            { Title="Cancel", Callback=function() end }
        }
    })
end })
Tabs.Player:AddSection({ Title = "Fly" })
Tabs.Player:AddSlider("FlySafeSpeed", { Title = "↑ Fly Safe Speed", Default = 32, Min = 5, Max = 2000, Rounding = 1,
    Callback = function(v) _flySpeed = v end })
local _ncToggleObj  -- forward declaration so it can be accessed by the _flyToggleObj closure
local _flyToggleObj = Tabs.Player:AddToggle("FlySafeActive", { Title = "↑ Fly Safe ON/OFF", Default = false,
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
            XNotify({Title="↑ Fly Safe",Content="ON — Speed: "..tostring(_flySpeed),Duration=3,Color=Color3.fromRGB(40,200,100)})
        else
            _flyStop()
            XNotify({Title="↑ Fly Safe",Content="OFF",Duration=2})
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
        Content=string.format("↑ Fly Safe: %s  (%d)\n↗ Fly Noclip: %s  (%d)",
            (_flyActive and not _ncActive) and "◉ ON" or "○ OFF", _flySpeed,
            _ncActive and "◉ ON" or "○ OFF", _ncSpeed), Progress=1 })
    do local _autoCloseToken = _modalToken; task.delay(5, function() if _modalToken == _autoCloseToken then XCloseModal() end end) end
end })
-- Keybind section removed (UI toggle remains RightControl via CreateWindow)
Tabs.Settings:AddSection({ Title = "Appearance" })
Tabs.Settings:AddDropdown("ThemeSelector", {
    Title   = "Theme",
    Values  = {"Blood Red","Midnight Moon","Emerald","Sunset Gold","Cyber Pink","Arctic Ice","Toxic Green","Royal Purple","Dark","Light","Rose","Plant","Indigo","Sky","Violet","Amber"},
    Default = "Blood Red",
    Callback = function(v)
        pcall(function() WindUI:SetTheme(v) end)
        XNotify({ Title = "◐ Theme", Content = v, Duration = 2 })
    end
})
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
Tabs.Settings:AddButton({ Title = "↺ Reset Defaults", Callback = function()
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
Tabs.Misc:AddButton({ Title = "☀ Toggle Fullbright", Callback = function()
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
-- ── Tap Teleport ────────────────────────────────────────────────────
do
    local _tapTpActive    = false
    local _tapTpConn      = nil  -- UserInputService connection (PC)
    local _tapTpTouchConn = nil  -- TouchTapInWorld connection (Mobile)

    local function _tapTpEnable()
        if _tapTpActive then return end
        _tapTpActive = true
        local lp  = Players.LocalPlayer
        local UIS = game:GetService("UserInputService")
        local cam = workspace.CurrentCamera

        -- PC: left click on world
        _tapTpConn = UIS.InputBegan:Connect(function(inp, gpe)
            if gpe then return end
            if not _tapTpActive then return end
            if inp.UserInputType ~= Enum.UserInputType.MouseButton1 then return end

            local char = lp.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not root then return end

            local sp  = Vector2.new(inp.Position.X, inp.Position.Y)
            local ray = cam:ViewportPointToRay(sp.X, sp.Y)
            local rc  = workspace:Raycast(
                ray.Origin, ray.Direction * 1000,
                RaycastParams.new())

            if rc then
                root.CFrame = CFrame.new(rc.Position + Vector3.new(0, 3, 0))
            end
        end)

        -- Mobile: tap on world
        _tapTpTouchConn = UIS.TouchTapInWorld:Connect(function(pos, gpe)
            if gpe then return end
            if not _tapTpActive then return end

            local char = lp.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if not root then return end

            local ray = cam:ViewportPointToRay(pos.X, pos.Y)
            local rc  = workspace:Raycast(
                ray.Origin, ray.Direction * 1000,
                RaycastParams.new())

            if rc then
                root.CFrame = CFrame.new(rc.Position + Vector3.new(0, 3, 0))
            end
        end)

        XNotify({ Title="◎ Tap Teleport", Content="ON — tap/click anywhere to teleport.", Duration=3, Color=Color3.fromRGB(40,200,100) })
    end

    local function _tapTpDisable()
        if not _tapTpActive then return end
        _tapTpActive = false
        if _tapTpConn      then pcall(function() _tapTpConn:Disconnect()      end); _tapTpConn      = nil end
        if _tapTpTouchConn then pcall(function() _tapTpTouchConn:Disconnect() end); _tapTpTouchConn = nil end
        XNotify({ Title="◎ Tap Teleport", Content="OFF", Duration=2 })
    end

    Tabs.Misc:AddSection({ Title = "Teleport" })
    Tabs.Misc:AddToggle("TapTeleport", {
        Title   = "◎ Tap Teleport",
        Default = false,
        Callback = function(v)
            if v then _tapTpEnable() else _tapTpDisable() end
        end
    })
end

Tabs.Misc:AddSection({ Title = "Player" })
Tabs.Misc:AddSection({ Title = "Game" })
Tabs.Misc:AddButton({ Title = "↺ Rejoin Server", Callback = function()
    Window:Dialog({ Title="Rejoin", Content="Rejoin the current server?",
        Buttons={
            { Title="Rejoin", Callback=function()
                game:GetService("TeleportService"):Teleport(game.PlaceId,Players.LocalPlayer)
            end },
            { Title="Cancel", Callback=function() end }
        }
    })
end })
Tabs.Misc:AddButton({ Title = "◎ Game Info", Callback = function()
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
    "dabovetoreprotect","dabovetoreguard","dabovetoresecurity",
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
        lines[#lines+1] = "✓ No anti-cheat detected"
        lines[#lines+1] = "Scanned: " .. r.scanned .. " objects"
        lines[#lines+1] = ""
        lines[#lines+1] = "⚠ Not a 100% guarantee"
        lines[#lines+1] = "Server-side AC cannot be detected"
        return table.concat(lines, "\n"), false
    end

    lines[#lines+1] = "⚠ ANTI-CHEAT DETECTED!"
    lines[#lines+1] = string.format("Hits: %d   Scanned: %d", totalHits, r.scanned)
    lines[#lines+1] = ""

    if #r.scripts > 0 then
        lines[#lines+1] = "── Scripts AC (" .. #r.scripts .. ") ──"
        for i, s in ipairs(r.scripts) do
            if i > 4 then lines[#lines+1] = "   ... +" .. (#r.scripts - 4) .. " more" break end
            local tag = s.class == "LocalScript" and "L" or s.class == "ModuleScript" and "M" or "S"
            lines[#lines+1] = tag .. " " .. s.name
            lines[#lines+1] = "   " .. s.path:sub(1, 55)
        end
        lines[#lines+1] = ""
    end

    if #r.remotes > 0 then
        lines[#lines+1] = "── Remotes AC (" .. #r.remotes .. ") ──"
        for i, s in ipairs(r.remotes) do
            if i > 3 then lines[#lines+1] = "   ... +" .. (#r.remotes - 3) .. " more" break end
            lines[#lines+1] = "↺ " .. s.name
            lines[#lines+1] = "   " .. s.path:sub(1, 55)
        end
        lines[#lines+1] = ""
    end

    if #r.folders > 0 then
        lines[#lines+1] = "── Folders AC (" .. #r.folders .. ") ──"
        for i, s in ipairs(r.folders) do
            if i > 3 then lines[#lines+1] = "   ... +" .. (#r.folders - 3) .. " more" break end
            lines[#lines+1] = "⚡ " .. s.name
            lines[#lines+1] = "   " .. s.path:sub(1, 55)
        end
    end

    return table.concat(lines, "\n"), true
end

Tabs.Misc:AddSection({ Title = "Security" })
Tabs.Misc:AddButton({ Title = "◎ Anti-Cheat Detector", Callback = function()
    XShowModal({
        Title    = "Anti-Cheat Detector",
        Icon     = "◎",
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
                Title    = "⚠ Anti-Cheat Detected",
                Content  = string.format(
                    "%d scripts · %d remotes · %d folders\nBe careful using exploit features!",
                    #results.scripts, #results.remotes, #results.folders),
                Duration = 8,
                Color    = Color3.fromRGB(240, 160, 30),
            })
        else
            XNotify({
                Title    = "✓ No Anti-Cheat Detected",
                Content  = "Scanned " .. results.scanned .. " objects\n⚠ Not a 100% guarantee",
                Duration = 5,
                Color    = Color3.fromRGB(40, 200, 100),
            })
        end
    end)
end })

Tabs.Misc:AddButton({ Title = "◈ View Last Scan Result", Callback = function()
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
            Icon     = "◈",
            Content  = content:sub(1, 500),
            Progress = 1,
        })
        do local _autoCloseToken = _modalToken; task.delay(10, function() if _modalToken == _autoCloseToken then XCloseModal() end end) end
    else
        XNotify({
            Title   = "○ No Scan Yet",
            Content = "Run the Anti-Cheat Detector first!",
            Duration = 3,
        })
    end
end })
-- ============================================================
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
    Title   = "👑 Xinnz Hub Premium",
    Content = "Game: "..tostring(getRealGameName()).."\nFormat: "..tostring(CFG.OutputFormat).."\nRightCtrl = Toggle UI",
    Duration = 6,
    Color   = Color3.fromRGB(255, 215, 0)
})
end -- do: AC Detector
if CFG.BackupEnabled then startScheduler() end
print("◆ Xinnz Hub v1.5 loaded — discord.gg/gsteVPKnZ")

