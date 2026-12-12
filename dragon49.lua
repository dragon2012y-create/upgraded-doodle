--==================================================
-- DRAGON HUB  |  UI อย่างเดียว (ยังไม่มีฟังก์ชัน)
--  - รันแล้ว UI จะยังไม่ขึ้น
--  - มือถือ: แตะ 3 นิ้วพร้อมกัน 2 ครั้ง เพื่อเปิด/ปิด
--  - คอม: กด RightControl เพื่อเปิด/ปิด
--  - ลากหน้าต่างได้ที่แถบด้านบน หรือไอคอนลูกศร 4 ทาง
--==================================================

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local CoreGui          = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local GUI_NAME = "DragonHubUI"

--------------------------------------------------
-- ลบของเก่าที่อาจรันค้างอยู่
--------------------------------------------------
local parentGui = (gethui and gethui()) or CoreGui
pcall(function()
    for _, n in ipairs({ GUI_NAME, GUI_NAME .. "_Cursor" }) do
        local old = parentGui:FindFirstChild(n)
        if old then old:Destroy() end
    end
end)
if getgenv and getgenv().DragonHubCleanup then
    pcall(getgenv().DragonHubCleanup)
end

local connections = {}
local function connect(sig, fn)
    local c = sig:Connect(fn)
    table.insert(connections, c)
    return c
end

--------------------------------------------------
-- สี / ขนาด
--------------------------------------------------
local C = {
    Bg        = Color3.fromRGB(22, 22, 22),
    Sidebar   = Color3.fromRGB(18, 18, 18),
    Line      = Color3.fromRGB(40, 40, 40),
    TabActive = Color3.fromRGB(34, 34, 34),
    Text      = Color3.fromRGB(235, 235, 235),
    SubText   = Color3.fromRGB(150, 150, 150),
    Red       = Color3.fromRGB(242, 96, 86),    -- แดงสวย
    Yellow    = Color3.fromRGB(248, 190, 66),   -- เหลืองทอง
    Green     = Color3.fromRGB(72, 226, 88),    -- เขียวสด
}
local W, H       = 760, 560
local SIDEBAR_W  = 250
local HEADER_H   = 60

local function new(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    for _, ch in ipairs(children or {}) do ch.Parent = o end
    return o
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function stroke(col, t) return new("UIStroke", { Color = col, Thickness = t or 1 }) end

--------------------------------------------------
-- ScreenGui + หน้าต่างหลัก
--------------------------------------------------
local ScreenGui = new("ScreenGui", {
    Name = GUI_NAME,
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999,
})
if syn and syn.protect_gui then pcall(syn.protect_gui, ScreenGui) end
ScreenGui.Parent = parentGui

local Main = new("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(W, H),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = C.Bg,
    BorderSizePixel = 0,
    Visible = false,                 -- รันแล้วยังไม่ขึ้น
    ClipsDescendants = true,
    Parent = ScreenGui,
}, { corner(14), stroke(C.Line, 1) })

-- ย่อ/ขยายให้พอดีจอ (มือถือ)
local UIPrefs = { Size = 100, Locked = false }   -- Size = % ขนาดหน้าต่าง, Locked = ล็อกไม่ให้ลาก
local Scale = new("UIScale", { Parent = Main })
local function updateScale()
    local vp  = workspace.CurrentCamera.ViewportSize
    local fit = math.min((vp.X - 40) / W, (vp.Y - 40) / H)
    local base = math.clamp(fit, 0.45, 1.2)
    -- คูณตามที่ผู้ใช้ปรับ แต่ไม่ให้ใหญ่เกินจอ
    Scale.Scale = math.clamp(base * UIPrefs.Size / 100, 0.3, math.max(fit, 0.3))
end
updateScale()
connect(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), updateScale)

--------------------------------------------------
-- แถบซ้าย (Sidebar)
--------------------------------------------------
local Sidebar = new("Frame", {
    Size = UDim2.new(0, SIDEBAR_W, 1, 0),
    BackgroundColor3 = C.Sidebar,
    BorderSizePixel = 0,
    Parent = Main,
})
new("Frame", { -- เส้นแบ่งขวา
    Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- ปุ่มไฟ 3 ดวง
local lights = new("Frame", {
    Size = UDim2.fromOffset(80, 16), Position = UDim2.fromOffset(16, 12),
    BackgroundTransparency = 1, Parent = Sidebar,
}, { new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 9) }) })
local function light(col)
    return new("TextButton", {
        Size = UDim2.fromOffset(16, 16), BackgroundColor3 = col, Text = "",
        AutoButtonColor = false, BorderSizePixel = 0, Parent = lights,
    }, { corner(8) })
end
-- เรียงเหมือนในรูป: เขียว | เหลือง | แดง
light(C.Green)
local MinBtn   = light(C.Yellow)
local CloseBtn = light(C.Red)

new("Frame", { -- เส้นใต้ปุ่มไฟ
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 40),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- ชื่อสคริปต์
local TitleArea = new("Frame", {
    Size = UDim2.new(1, 0, 0, 70), Position = UDim2.fromOffset(0, 41),
    BackgroundTransparency = 1, Parent = Sidebar,
})
new("TextLabel", {
    Text = "DRAGON HUB V.1", Font = Enum.Font.GothamBold, TextSize = 18,
    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,    -- ชิดซ้าย ติดกับรูป
    BackgroundTransparency = 1, Size = UDim2.new(1, -90, 0, 22),
    Position = UDim2.fromOffset(82, 24), Parent = TitleArea,           -- รูปกว้าง 54 เริ่มที่ 18 -> ชื่อเริ่มที่ 82 (ห่าง 10px)
})

-- รูปโลโก้สี่เหลี่ยมด้านซ้ายของชื่อ (รูปโหลดทีหลังตอนท้ายสคริปต์)
local LogoImg = new("ImageLabel", {
    Name = "Logo", Size = UDim2.fromOffset(54, 54), Position = UDim2.fromOffset(18, 8),
    BackgroundColor3 = Color3.fromRGB(14, 14, 14), BorderSizePixel = 0,
    ScaleType = Enum.ScaleType.Crop, Image = "", Parent = TitleArea,
}, { corner(10), stroke(C.Line, 1) })
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 111),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Sidebar,
})

-- รายการแท็บ
local TabList = new("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, -112 - 80), Position = UDim2.fromOffset(0, 120),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
    Parent = Sidebar,
}, {
    new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }),
    new("UIPadding", { PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
})

-- โปรไฟล์ผู้เล่น
local Profile = new("Frame", {
    Size = UDim2.new(1, 0, 0, 80), Position = UDim2.new(0, 0, 1, -80),
    BackgroundTransparency = 1, Parent = Sidebar,
})
new("Frame", {
    Size = UDim2.new(1, -28, 0, 1), Position = UDim2.fromOffset(14, 0),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Profile,
})
local Avatar = new("ImageLabel", {
    Size = UDim2.fromOffset(44, 44), Position = UDim2.fromOffset(20, 18),
    BackgroundColor3 = C.TabActive, BorderSizePixel = 0, Image = "", Parent = Profile,
}, { corner(22) })
task.spawn(function()
    local ok, img = pcall(Players.GetUserThumbnailAsync, Players, LocalPlayer.UserId,
        Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    if ok then Avatar.Image = img end
end)
new("TextLabel", {
    Text = LocalPlayer.DisplayName, Font = Enum.Font.GothamBold, TextSize = 15,
    TextColor3 = C.Text, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1,
    Size = UDim2.new(1, -90, 0, 18), Position = UDim2.fromOffset(74, 20), Parent = Profile,
})
new("TextLabel", {
    Text = "@" .. LocalPlayer.Name, Font = Enum.Font.Gotham, TextSize = 13,
    TextColor3 = C.SubText, TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd, BackgroundTransparency = 1,
    Size = UDim2.new(1, -90, 0, 16), Position = UDim2.fromOffset(74, 40), Parent = Profile,
})

--------------------------------------------------
-- ฝั่งขวา: หัวข้อ + พื้นที่เนื้อหา (ว่างไว้ก่อน)
--------------------------------------------------
local Right = new("Frame", {
    Size = UDim2.new(1, -SIDEBAR_W, 1, 0), Position = UDim2.fromOffset(SIDEBAR_W, 0),
    BackgroundTransparency = 1, Parent = Main,
})
local Header = new("Frame", {
    Size = UDim2.new(1, 0, 0, HEADER_H), BackgroundTransparency = 1, Parent = Right,
})
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, Parent = Header,
})
local PageTitle = new("TextLabel", {
    Text = "", Font = Enum.Font.GothamMedium, TextSize = 17, TextColor3 = C.SubText,
    TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
    Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(24, 0), Parent = Header,
})

-- ไอคอนลาก (ลูกศร 4 ทาง วาดจากเส้น)
local MoveIcon = new("Frame", {
    Size = UDim2.fromOffset(28, 28), Position = UDim2.new(1, -46, 0.5, -14),
    BackgroundTransparency = 1, Parent = Header,
})
new("Frame", { Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 0.5, -1),
    BackgroundColor3 = C.SubText, BorderSizePixel = 0, Parent = MoveIcon })
new("Frame", { Size = UDim2.new(0, 2, 1, 0), Position = UDim2.new(0.5, -1, 0, 0),
    BackgroundColor3 = C.SubText, BorderSizePixel = 0, Parent = MoveIcon })

local Content = new("Frame", {
    Size = UDim2.new(1, 0, 1, -HEADER_H), Position = UDim2.fromOffset(0, HEADER_H),
    BackgroundTransparency = 1, Parent = Right,
})
-- เส้นแบ่งกลาง ซ้าย | ขวา
new("Frame", {
    Size = UDim2.new(0, 1, 1, -32), Position = UDim2.new(0.5, 0, 0, 16),
    BackgroundColor3 = C.Line, BorderSizePixel = 0, ZIndex = 2, Parent = Content,
})

--------------------------------------------------
-- ระบบแท็บ
--------------------------------------------------
local Tabs, current = {}, nil
local order = 0

local function separator()
    order += 1
    new("Frame", {
        Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1,
        LayoutOrder = order, Parent = TabList,
    }, {
        new("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.fromOffset(0, 6),
            BackgroundColor3 = C.Line, BorderSizePixel = 0 }),
    })
end

local function selectTab(tab)
    for _, t in ipairs(Tabs) do
        local on = (t == tab)
        t.Page.Visible = on
        TweenService:Create(t.Button, TweenInfo.new(0.15), {
            BackgroundTransparency = on and 0 or 1,
        }):Play()
        t.Label.TextColor3 = on and C.Text or C.SubText
        t.Icon.TextColor3  = on and C.Text or C.SubText
    end
    current = tab
    PageTitle.Text = tab.Name
end

local function addTab(name, icon)
    order += 1
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = C.TabActive,
        BackgroundTransparency = 1, Text = "", AutoButtonColor = false,
        BorderSizePixel = 0, LayoutOrder = order, Parent = TabList,
    }, { corner(12) })
    local ic = new("TextLabel", {
        Text = icon, Font = Enum.Font.GothamBold, TextSize = 18, TextColor3 = C.SubText,
        BackgroundTransparency = 1, Size = UDim2.fromOffset(30, 52),
        Position = UDim2.fromOffset(14, 0), Parent = btn,
    })
    local lb = new("TextLabel", {
        Text = name, Font = Enum.Font.GothamMedium, TextSize = 15, TextColor3 = C.SubText,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, -56, 1, 0), Position = UDim2.fromOffset(52, 0), Parent = btn,
    })

    -- หน้าว่างของแท็บนี้ มีคอลัมน์ซ้าย/ขวาเตรียมไว้ใส่ฟังก์ชันทีหลัง
    local page = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = 2, ScrollBarImageColor3 = C.Line,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(),
        Visible = false, Parent = Content,
    }, { new("UIPadding", {
        PaddingTop = UDim.new(0, 16), PaddingLeft = UDim.new(0, 16),
        PaddingRight = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16),
    }) })
    local function column(x)
        return new("Frame", {
            Size = UDim2.new(0.5, -16, 0, 0), Position = UDim2.new(x, x == 0 and 0 or 16, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Parent = page,
        }, { new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }) })
    end

    local tab = { Name = name, Button = btn, Label = lb, Icon = ic, Page = page,
                  Left = column(0), Right = column(0.5) }
    table.insert(Tabs, tab)
    connect(btn.MouseButton1Click, function() selectTab(tab) end)
    return tab
end

-- หัวข้อทั้งหมด
-- ถ้าจะเพิ่มทีหลัง ใช้แบบนี้:
--   T.ชื่อ = addTab("ชื่อหัวข้อ", "ไอคอน")
--   separator()          -- เส้นคั่น
local T = {}
T.Home = addTab("ฟาร์ม", "🏠")
-- เอารูปบ้านออก ใส่รูปสี่เหลี่ยมแทน (โหลดรูปตอนท้ายสคริปต์)
T.Home.Icon.Text = ""
local HomeIcon = new("ImageLabel", {
    Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(14, 11),
    BackgroundColor3 = Color3.fromRGB(14, 14, 14), BorderSizePixel = 0,
    ScaleType = Enum.ScaleType.Crop, Image = "", Parent = T.Home.Button,
}, { corner(6) })
T.Teleport = addTab("เทเลพอร์ต", "📍")
T.Settings = addTab("การตั้งค่า", "⚙️")
-- เอารูปฟันเฟืองออก ใส่รูปสี่เหลี่ยมแทน (โหลดรูปตอนท้ายสคริปต์)
T.Settings.Icon.Text = ""
local SettingsIcon = new("ImageLabel", {
    Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(14, 11),
    BackgroundColor3 = Color3.fromRGB(14, 14, 14), BorderSizePixel = 0,
    ScaleType = Enum.ScaleType.Crop, Image = "", Parent = T.Settings.Button,
}, { corner(6) })
selectTab(T.Home)

--------------------------------------------------
-- ชิ้นส่วน UI: การ์ด / สวิตช์ / สไลเดอร์ / ช่องสี
--------------------------------------------------
local CARD_BG  = Color3.fromRGB(27, 27, 27)
local TRACK    = Color3.fromRGB(45, 45, 45)
local RAINBOW  = (function()
    local k = {}
    for i = 0, 6 do
        table.insert(k, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6, 1, 1)))
    end
    return ColorSequence.new(k)
end)()

local function card(tab, side, title)
    local f = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = CARD_BG, BackgroundTransparency = 0.2, BorderSizePixel = 0, Parent = tab[side],
    }, {
        corner(12), stroke(C.Line, 1),
        new("UIPadding", { PaddingTop = UDim.new(0, 14), PaddingBottom = UDim.new(0, 14),
            PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14) }),
        new("UIListLayout", { Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder }),
    })
    new("TextLabel", {
        Text = title, Font = Enum.Font.GothamBold, TextSize = 15, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 0, Parent = f,
    })
    return { Frame = f, Page = tab.Page, Order = 0 }
end

local function nextOrder(cd) cd.Order += 1 return cd.Order end

-- สวิตช์เปิด/ปิด
local function toggle(cd, text, default, onChange)
    local row = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, Text = "",
        AutoButtonColor = false, LayoutOrder = nextOrder(cd), Parent = cd.Frame,
    })
    new("TextLabel", {
        Text = text, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, -60, 1, 0), Parent = row,
    })
    local track = new("Frame", {
        Size = UDim2.fromOffset(48, 26), Position = UDim2.new(1, -48, 0.5, -13),
        BackgroundColor3 = TRACK, BorderSizePixel = 0, Parent = row,
    }, { corner(13) })
    local knob = new("Frame", {
        Size = UDim2.fromOffset(20, 20), Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Color3.fromRGB(110, 110, 110), BorderSizePixel = 0, Parent = track,
    }, { corner(10) })

    local value = default
    local function set(v)
        value = v
        local ti = TweenInfo.new(0.15)
        TweenService:Create(knob, ti, {
            Position = v and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = v and Color3.new(1, 1, 1) or Color3.fromRGB(110, 110, 110),
        }):Play()
        TweenService:Create(track, ti, {
            BackgroundColor3 = v and Color3.fromRGB(80, 80, 80) or TRACK,
        }):Play()
        onChange(v)
    end
    connect(row.MouseButton1Click, function() set(not value) end)
    set(default)
    return set
end

-- สไลเดอร์ (rainbowBar = true จะเป็นแถบสีรุ้งไว้เลือกสี)
local function slider(cd, text, minV, maxV, default, fmt, onChange, rainbowBar)
    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, 44), BackgroundTransparency = 1,
        LayoutOrder = nextOrder(cd), Parent = cd.Frame,
    })
    new("TextLabel", {
        Text = text, Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text,
        TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
        Size = UDim2.new(1, -56, 0, 18), Parent = holder,
    })
    local valLb = new("TextLabel", {
        Text = "", Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = C.SubText,
        TextXAlignment = Enum.TextXAlignment.Right, BackgroundTransparency = 1,
        Size = UDim2.fromOffset(56, 18), Position = UDim2.new(1, -56, 0, 0), Parent = holder,
    })
    local bar = new("Frame", {
        Size = UDim2.new(1, -12, 0, 8), Position = UDim2.fromOffset(6, 30),
        BackgroundColor3 = rainbowBar and Color3.new(1, 1, 1) or TRACK,
        BorderSizePixel = 0, Parent = holder,
    }, { corner(4) })
    local fill
    if rainbowBar then
        new("UIGradient", { Color = RAINBOW, Parent = bar })
    else
        fill = new("Frame", {
            Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(200, 200, 200),
            BorderSizePixel = 0, Parent = bar,
        }, { corner(4) })
    end
    local knob = new("Frame", {
        Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1),
        BorderSizePixel = 0, Parent = bar,
    }, { corner(9), stroke(Color3.fromRGB(20, 20, 20), 2) })
    -- พื้นที่แตะใหญ่ขึ้น กดง่ายบนมือถือ
    local hit = new("TextButton", {
        Text = "", BackgroundTransparency = 1, Size = UDim2.new(1, 16, 0, 32),
        Position = UDim2.fromOffset(-8, -12), Parent = bar,
    })

    local function set(v, silent)
        v = math.clamp(math.floor(v + 0.5), minV, maxV)
        local a = (v - minV) / (maxV - minV)
        knob.Position = UDim2.fromScale(a, 0.5)
        if fill then fill.Size = UDim2.fromScale(a, 1) end
        valLb.Text = fmt(v)
        if not silent then onChange(v) end
    end
    local function fromX(x)
        local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        set(minV + a * (maxV - minV))
    end

    local active
    connect(hit.InputBegan, function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseButton1
            and i.UserInputType ~= Enum.UserInputType.Touch then return end
        active = i
        cd.Page.ScrollingEnabled = false
        fromX(i.Position.X)
    end)
    connect(UserInputService.InputChanged, function(i)
        if not active then return end
        if active.UserInputType == Enum.UserInputType.Touch then
            if i ~= active then return end
        elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        fromX(i.Position.X)
    end)
    connect(UserInputService.InputEnded, function(i)
        if active and (i == active or i.UserInputType == Enum.UserInputType.MouseButton1) then
            active = nil
            cd.Page.ScrollingEnabled = true
        end
    end)

    set(default, true)
    return set
end

--------------------------------------------------
-- เคอร์เซอร์เมาส์
--------------------------------------------------
local Cursor = {
    Enabled = false,                 -- รันแล้วปิดไว้ก่อน
    Color   = Color3.new(1, 1, 1),
    Rainbow = false,
    Speed   = 3,
    Size    = 32,
}

local CursorGui = new("ScreenGui", {
    Name = GUI_NAME .. "_Cursor", ResetOnSpawn = false, IgnoreGuiInset = true,
    DisplayOrder = 1000, Parent = parentGui,
})
local CursorImg = new("ImageLabel", {
    Image = "rbxasset://textures/Cursors/KeyboardMouse/ArrowFarCursor.png",
    BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.fromOffset(64, 64), Visible = false, ZIndex = 10, Parent = CursorGui,
})

local CursorCard = card(T.Settings, "Left", "เคอร์เซอร์เมาส์")

toggle(CursorCard, "เปิดเคอร์เซอร์", false, function(v)
    Cursor.Enabled = v
    -- แสดงเคอร์เซอร์เฉพาะตอนเปิดใช้งาน และ UI เปิดอยู่เท่านั้น
    CursorImg.Visible = v and Main.Visible
    if not (v and Main.Visible) then UserInputService.MouseIconEnabled = true end
end)

-- แถว "สี" + วงกลมแสดงสีปัจจุบัน
local colorRow = new("Frame", {
    Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1,
    LayoutOrder = nextOrder(CursorCard), Parent = CursorCard.Frame,
})
new("TextLabel", {
    Text = "สี", Font = Enum.Font.Gotham, TextSize = 14, TextColor3 = C.Text,
    TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1,
    Size = UDim2.new(1, -40, 1, 0), Parent = colorRow,
})
local Preview = new("Frame", {
    Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -22, 0, 0),
    BackgroundColor3 = Cursor.Color, BorderSizePixel = 0, Parent = colorRow,
}, { corner(11), stroke(C.Line, 1) })

-- ช่องสีสำเร็จรูป + สายรุ้ง
local swatchGrid = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1, LayoutOrder = nextOrder(CursorCard), Parent = CursorCard.Frame,
}, { new("UIGridLayout", {
    CellSize = UDim2.fromOffset(26, 26), CellPadding = UDim2.fromOffset(7, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}) })

local PRESETS = {
    Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 60, 60),  Color3.fromRGB(255, 150, 40),
    Color3.fromRGB(255, 230, 50),  Color3.fromRGB(60, 220, 90),  Color3.fromRGB(50, 220, 230),
    Color3.fromRGB(60, 120, 255),  Color3.fromRGB(150, 80, 255), Color3.fromRGB(255, 90, 200),
    Color3.fromRGB(120, 120, 120), Color3.fromRGB(10, 10, 10),
}
local swatchStrokes = {}
local function markSwatch(sel)
    for s, st in pairs(swatchStrokes) do
        st.Color = (s == sel) and Color3.new(1, 1, 1) or C.Line
        st.Thickness = (s == sel) and 2 or 1
    end
end
local function makeSwatch(col, isRainbow, order)
    local b = new("TextButton", {
        Text = "", AutoButtonColor = false, BorderSizePixel = 0,
        BackgroundColor3 = isRainbow and Color3.new(1, 1, 1) or col,
        LayoutOrder = order, Parent = swatchGrid,
    }, { corner(13) })
    if isRainbow then new("UIGradient", { Color = RAINBOW, Rotation = 45, Parent = b }) end
    swatchStrokes[b] = stroke(C.Line, 1)
    swatchStrokes[b].Parent = b
    connect(b.MouseButton1Click, function()
        Cursor.Rainbow = isRainbow
        if not isRainbow then Cursor.Color = col end
        markSwatch(b)
    end)
    return b
end
local firstSwatch
for i, col in ipairs(PRESETS) do
    local b = makeSwatch(col, false, i)
    if i == 1 then firstSwatch = b end
end
makeSwatch(nil, true, #PRESETS + 1)   -- ช่องสายรุ้ง
markSwatch(firstSwatch)

-- เลือกสีเองได้ทุกสีจากแถบสีรุ้ง
slider(CursorCard, "ปรับสีเอง", 0, 360, 0, function(v) return v .. "°" end, function(v)
    Cursor.Rainbow = false
    Cursor.Color = Color3.fromHSV(v / 360, 1, 1)
    markSwatch(nil)
end, true)

slider(CursorCard, "ความเร็วสายรุ้ง", 1, 10, Cursor.Speed, tostring, function(v)
    Cursor.Speed = v
end)

slider(CursorCard, "ขนาด", 16, 64, Cursor.Size, function(v) return v .. "px" end, function(v)
    Cursor.Size = v
end)

connect(game:GetService("RunService").RenderStepped, function()
    local col = Cursor.Rainbow
        and Color3.fromHSV((os.clock() * Cursor.Speed * 0.1) % 1, 1, 1)
        or Cursor.Color
    Preview.BackgroundColor3 = col
    -- ถ้า UI ถูกปิด -> ซ่อนเคอร์เซอร์ที่เราทำ และคืนเคอร์เซอร์เดิมของเกม
    if not (Cursor.Enabled and Main.Visible) then
        if CursorImg.Visible then CursorImg.Visible = false end
        if not UserInputService.MouseIconEnabled then
            UserInputService.MouseIconEnabled = true
        end
        return
    end
    CursorImg.Visible = true
    UserInputService.MouseIconEnabled = false
    local pos = UserInputService:GetMouseLocation()
    CursorImg.Position = UDim2.fromOffset(pos.X, pos.Y)
    CursorImg.Size = UDim2.fromOffset(Cursor.Size * 2, Cursor.Size * 2)
    CursorImg.ImageColor3 = col
end)

--------------------------------------------------
-- กันโปรดีดออกแมพ (Anti-Fling)
--------------------------------------------------
local RunService = game:GetService("RunService")

local AntiFling = {
    Enabled    = true,    -- รันแล้วเปิดไว้เลย
    MaxLinear  = 300,     -- ความเร็วเกินนี้ = โดนดีด
    MaxAngular = 100,     -- หมุนเร็วเกินนี้ = โดนดีด
    LastSafe   = nil,     -- ตำแหน่งปลอดภัยล่าสุด
    LastSave   = 0,
    Hum        = nil,
}

local function getChar()
    local ch   = LocalPlayer.Character
    local hum  = ch and ch:FindFirstChildOfClass("Humanoid")
    local root = ch and ch:FindFirstChild("HumanoidRootPart")
    return hum, root
end

-- ปิดท่าล้ม/แร็กดอลตอนเปิดระบบ เพื่อไม่ให้ตัวเราม้วนไปกับแรงดีด
local function setRagdollStates(hum, enabled)
    if not hum then return end
    pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, enabled) end)
    pcall(function() hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, enabled) end)
end

local function setAntiFling(v)
    AntiFling.Enabled  = v
    AntiFling.LastSafe = nil
    AntiFling.Hum      = nil
    local hum = getChar()
    setRagdollStates(hum, not v)
end

-- 1) ไม่ชนผู้เล่นคนอื่น (ฝั่งเรา) คนที่พุ่งมาจะทะลุตัวเราแทนที่จะดีดเรา
connect(RunService.Stepped, function()
    if not AntiFling.Enabled then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            for _, part in ipairs(plr.Character:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end
end)

-- 2) ถ้าโดนดีดแรงผิดปกติ -> หยุดความเร็ว + วาร์ปกลับตำแหน่งปลอดภัย
connect(RunService.Heartbeat, function()
    if not AntiFling.Enabled then return end
    local hum, root = getChar()
    if not (hum and root) or hum.Health <= 0 then return end

    if hum ~= AntiFling.Hum then
        AntiFling.Hum = hum
        AntiFling.LastSafe = nil
        setRagdollStates(hum, false)
    end

    local lin = root.AssemblyLinearVelocity.Magnitude
    local ang = root.AssemblyAngularVelocity.Magnitude
    local fellOut = root.Position.Y < workspace.FallenPartsDestroyHeight + 30

    if lin > AntiFling.MaxLinear or ang > AntiFling.MaxAngular or fellOut then
        root.AssemblyLinearVelocity  = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if AntiFling.LastSafe then
            root.CFrame = AntiFling.LastSafe
        end
        return
    end

    local now = os.clock()
    if now - AntiFling.LastSave > 0.2 and lin < AntiFling.MaxLinear * 0.5 then
        AntiFling.LastSave = now
        AntiFling.LastSafe = root.CFrame
    end
end)

local AntiCard = card(T.Settings, "Right", "กันโปรดีดออกแมพ")
toggle(AntiCard, "เปิดกันโปรดีดออกแมพ", true, setAntiFling)
new("TextLabel", {
    Text = "กันคนอื่นหวี่ง/ดีดเราออกแมพ ถ้าโดนแรงผิดปกติจะหยุดตัวและพากลับจุดเดิม",
    Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.SubText,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 34), LayoutOrder = nextOrder(AntiCard), Parent = AntiCard.Frame,
})

--------------------------------------------------
-- ปรับ UI: ขนาด + ล็อก/ปลดล็อกตำแหน่ง
--------------------------------------------------
local UICard = card(T.Settings, "Right", "ปรับ UI")

-- ขนาดจะมีผลตอนปล่อยนิ้ว/เมาส์ (กันสไลเดอร์สั่นเพราะหน้าต่างขยายตามระหว่างลาก)
local pendingSize
slider(UICard, "ขนาด UI", 50, 150, UIPrefs.Size, function(v) return v .. "%" end, function(v)
    pendingSize = v
end)
connect(UserInputService.InputEnded, function(i)
    if pendingSize and (i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch) then
        UIPrefs.Size = pendingSize
        pendingSize = nil
        updateScale()
    end
end)

toggle(UICard, "ล็อก UI (ห้ามลากย้าย)", false, function(v)
    UIPrefs.Locked = v
end)

--------------------------------------------------
-- พื้นหลัง UI เป็นรูป (รูปฝังอยู่ในสคริปต์นี้เลย ไม่ต้องอัปโหลด)
--------------------------------------------------
-- ถ้าอยากใช้รูปอื่น: อัปโหลดเป็น Image บน Roblox แล้วใส่ "rbxassetid://เลขไอดี" ตรงนี้
local BG_ASSET_ID = ""

local BG_B64 = [=[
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
2H0kD1iigN3hfaKKB//Z
]=]

local function b64decode(s)
    s = s:gsub("%s+", "")
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local lookup = { [61] = 0 }   -- "=" ถือเป็น 0
    for i = 1, 64 do lookup[string.byte(chars, i)] = i - 1 end
    local pad = (s:sub(-2) == "==") and 2 or (s:sub(-1) == "=" and 1 or 0)
    local out, n = {}, 0
    for i = 1, #s, 4 do
        local a, b, c, d = string.byte(s, i, i + 3)
        local v = lookup[a] * 262144 + lookup[b] * 4096 + lookup[c] * 64 + lookup[d]
        n += 1
        out[n] = string.char(v // 65536, (v // 256) % 256, v % 256)
    end
    local res = table.concat(out)
    return pad > 0 and res:sub(1, #res - pad) or res
end

local function loadBgAsset()
    if BG_ASSET_ID ~= "" then return BG_ASSET_ID end
    local getAsset = getcustomasset or getsynasset
    if not (writefile and getAsset) then return nil end   -- executor ไม่รองรับ
    local ok, res = pcall(function()
        writefile("dragonhub_bg2.jpg", b64decode(BG_B64))
        return getAsset("dragonhub_bg2.jpg")
    end)
    return ok and res or nil
end

-- โลโก้สี่เหลี่ยม (ฝังรูปไว้ในสคริปต์เหมือนพื้นหลัง)
-- ถ้าอยากใช้รูปอื่น ใส่ "rbxassetid://เลขไอดี" ตรงนี้
local LOGO_ASSET_ID = ""
local LOGO_B64 = [=[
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
8AcUUUDiG8tCPjmh/wCo0UUUH//Z
]=]

task.spawn(function()
    if LOGO_ASSET_ID ~= "" then
        LogoImg.Image = LOGO_ASSET_ID
        return
    end
    local getAsset = getcustomasset or getsynasset
    if not (writefile and getAsset) then return end
    local ok, res = pcall(function()
        writefile("dragonhub_logo.jpg", b64decode(LOGO_B64))
        return getAsset("dragonhub_logo.jpg")
    end)
    if ok and res then LogoImg.Image = res end
end)

-- ไอคอนปุ่ม "ฟาร์ม" (รูปสี่เหลี่ยม ฝังไว้ในสคริปต์)
-- ถ้าอยากใช้รูปอื่น ใส่ "rbxassetid://เลขไอดี" ตรงนี้
local HOME_ASSET_ID = ""
local HOME_B64 = [=[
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
]=]

task.spawn(function()
    if HOME_ASSET_ID ~= "" then
        HomeIcon.Image = HOME_ASSET_ID
        return
    end
    local getAsset = getcustomasset or getsynasset
    if not (writefile and getAsset) then return end
    local ok, res = pcall(function()
        writefile("dragonhub_home.jpg", b64decode(HOME_B64))
        return getAsset("dragonhub_home.jpg")
    end)
    if ok and res then HomeIcon.Image = res end
end)

-- ไอคอนปุ่ม "การตั้งค่า" (รูปสี่เหลี่ยม ฝังไว้ในสคริปต์)
-- ถ้าอยากใช้รูปอื่น ใส่ "rbxassetid://เลขไอดี" ตรงนี้
local SETTINGS_ASSET_ID = ""
local SETTINGS_B64 = [=[
/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAYEBAUEBAYFBQUGBgYHCQ4JCQgICRINDQoOFRIWFhUSFBQXGiEcFxgfGRQUHScdHyIjJSUlFhwpLCgkKyEkJST/
2wBDAQYGBgkICREJCREkGBQYJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCQkJCT/wAARCAC0ALQDASIAAhEBAxEB/8QA
HAAAAAcBAQAAAAAAAAAAAAAAAAECBAUGBwMI/8QAShAAAgEDAQUEBwQHBAcJAQAAAQIDAAQRBQYSITFBE1FhcQcUIjKBkaFCUrHBFSNicoLR4UOSorIkJTNT
Y/DxFhdEVFVkc3Sjs//EABoBAAEFAQAAAAAAAAAAAAAAAAUAAQIDBAb/xAAqEQACAgEEAQMDBAMAAAAAAAAAAQIDEQQSITEyEyJBM1FhBRRxsSOBkf/aAAwD
AQACEQMRAD8A6+j7s9M0k3D+9cTLEufD/qaR6TdYWKKLToiAWPayY69386hrjWU0220i3VvZhRZ3x3sc/h+NQG0mrHWdUnugTuMx3R3LyH0qwREA5v4Tz3Ud
vwFTWsXvaR2turZWCFV4d59o/U/SoND/AKa37MQHzY/yruxzToRxu/bjWMZzI6r9cn6Cu7kbjbxAUg5PhXB/au4l6IrOfwH502fe1i/t9MiLLHMd6Rl59mOJ
Pl0HfTSeEPGO54RFm9F7LpxKMLZDuMx4b54Ajy5VZ/CobanSzpEzWQi7JYpC0a9yOoZfx+lSdrOLm1hmBB7RA30qMHnkeUXF4Z2o88aIUKmRELOrTvAM76qG
49xz/Kn+jE/puId1vKfqgqDu5PVdUtZTwSVTCx+OR+NTWi5OuR//AFpR/iSq5v2su0/1EaRomlxajolxFJgF5iyN90gAA1U9b0NLtJLK7QLLG3st1RuhB7vx
FXrZorHoquzBV33Yk9BmoTW9UstSYNDDKJU4CU4AYeIobCTU2GZxTjyZh6i0c0kJYx3ER3XVuJHcQRgkHpS9y+T3WV/Nv5j86sWvaMdSiW4tiI7+Efq3PJx1
RvD8DVcs9SSZzBOht7lDutG/A5rfCeUB76XW/wAHBri9tZjK9pvRyYDbrAe1yB5/D5U6WeVh7VpIh7t9f504kjWRGRwCrAgg9RXCGQqxtpGzIgypP206Hz6H
+tWIoCWSVm9qEoveXBNcruTsngn6K4Rv3W4fju05IzTbUIDPYXEXVozjzAyPqKkIdcqLNN7K6N5aQz4HtqCfPrXenyIVQpNClkQ61tv9YzoDkI24PgMflUfm
jkkaVyzsSxOST1NFTCOcXG8n8FQfia7nAyTgAdT0pvb8bq6x3oP8NMdauRHCYpSGZxwjB4Ad57/KmzgRxn1ISmeVMGEkJGx+3j8Rkmrj6NNAMkn6Qu+dyd8s
5xiJTz8Mn8qp+zukPrV9HDJn1aBQZT0C/d8z/M1oZv0VTFaI82AFKxcEGOhY8Kz2yysG3SV872RPpja3utRs7u1feDxmGQgcN5SSPox+VR0EXZW1oVULHcW0
c8YA4YI3WHwZWrttTaaxqOmSyNawCK2Pb4hYu4AHEk4A5E8u6umj9nqWwVrcxsGuNHupIJ1HMQSEFSfAMR9ajCe3CHur3Tk/9nHFHiiB445UdasmEjddgMlg
XHOJg/w5H8akdk7wXd/bux/WdhLG3n7J/KhJGsqNG/usCp8jULso72O0ttDIcHeeFh47pA/L51CfRbS8TRsF5fGz2RhQMq9s7hixwMAk4/CorStB2k1UdqUs
tOtyMqZ1d3fyTIwPPHlVs2fgguNItmlhjkaGR2QuuShzzHjUwPOhLtcXhB7ZnllQ/wCxurqvDUdPlbuMLp9Qxqn7Z7H3xxLcWDR3CjC3Ns3aI/gwwD8ccK2A
HFGQsilGCspGCCMg0o3yTIzpjNbWearfWLqxka3uFL7hwytwZafyXFvqcSiGYRXCHejLcCp/keRrY9ovR9o+0UJWSM28v2ZIxxU1lO03ou17Z4PNDF+k7NeP
a265dB+0nP4jIrdXqYy4YKu0U4crlDax1AXJMMy9lcpwZCeflTvGT4VTC7b/AGiuSynnniMVM2W0GFCXIJHSQc/iK0pmMVs/JuRz2h/snOPLJH5VLbpqAsbh
E1yVkYNHK7KD354j61YaWRCKFChTZEcQMUoUMUBxp8iI6bUFsbi86yNubq9/s1EJFcapfJDGDLcTNy/PyH5V31v2dRf9xTmrnsdoiWNgt28e9d3QB5cVQ+6o
8+Z86hOeEXUVepLBI7KbIFgti7qye/JgeyfFvvHoBy/GtBs9ntNs1AEAkK8Mvx+nKlaRpw0y0CEDtn9qQ+Pd8Kf5NDLLHKXAcrrUVwF2ULRPC0SGJ1KsgGAw
IwRWXbAWkeibUbQ7EagC1tdITEGP+0UDp4mNgf4a025urexhae6njghXm8hwP6nwrPfSXbXCLpe22lQzR3FhKFcyIULR59liOYXJI48cNTQk+vuQuj1NfBWr
i0m069uLC4/21rIYmP3scm+IwfjRVcNr7ODaLRLTa7S13gYQZ0A4mLv80OQfDPdVOVgRRGqzfH8gfUVenLjph1C6qh0/UrbVIx7KyIX8CDz+I4fCpqudzBHd
QPBKMo4watZSnh5Nd2TmWXS2CnIWUkeRAIqSuL+zs5Eiuby3gdwSqyyBCwHdk8apnop1Fns5tLuJA1zbooP7ajgrDzGPiDTHbraPWzfI2y8N3qFuikTv+jxN
bqf2HIyT34yKETh72joFavTUjQ4L60uJOyhu7eWQDe3Y5VY478A05FYTo3pC1xNXtrC81PTdnreaXcnu20tf1APNioGT/Wpj0ga3NpOnxS6N6W4doJ5X3WtL
G2EJVcH2t5cgDOBg8eNOqW+Sp6uK+DWrq7trCIz3lxDbRLxLzOEA+Jqvf952y7Xvq0Gq27hT+smZtyNR4E+8fL51nWrbOaNtLoukQbKabtHq+uELLqOr6izJ
ACV9qNQ/Dg3IjoObZqwbOehiwtQs20E3r0uONtCSsSnxb3m+gpShGPbHjdZPxRJXWibGekS5ma1tZXkRcvqdohiQt0XeIxI3wPLiap+u+hXV7AST6Tdw6lGo
Ldi47OYjw6MfiK1bRNB0/Zy1NppscsVuW3hG8zOFP7O8TgeAqR3qUb5RftfBKWmhYveuTyshe3mbKskkb8VYYKkdCDyNXJHEiK68mGRSfS9AsO3l2yjdM9vB
K3id0gn/AA020iXtdOh45KgofhROEt0UwHbDZNx+w6POhQPOhUyByowKAoGkIYHS/wBKbRW8LA9j2QklIH2VJ4fHgPjWk6Jrmzdi63F/q1nDMADFFKSpQd+C
P+lZxLbp68zm9vLbfgbHq5JLsCMKFHPnyFOtH9F20usHtbiFbCJjnfu2O+R+6Mn54rHfLnDYR0uYx9qy2apJ6QtlE56/YnHRWLH6Cm49JOkXAb9FWmq6uy8x
Z2jFf7xwK72Gxlqmh6dpGqGDULewH6tPVkjVnyTvtj2mbj1OPCp+CCO3iSKGNYo1GFRBuqPICsTcF0EY+o/Lgx7U/SZe/pFlsNF9Xvd7dWS+3p7hM9FU4C+Q
FWPZXVddk0+a117ZHWb5rsMtxdkrmZTnAKMV3VAOAF86ut/pFtfTRXRXsr2DPY3aAdpFnngnmD1B4GkR6o9pIINVEcDscJcLkQzHzPuN+y3wJqXqLHCIquSe
ZMzfQ9ZuvRjqzabqUF62z96WkgM0XtxccE7vU9GUcxgjx77TbOx6SV1PTGSfRbrDxSRtvLDn7JP3e4/A9K0XW9Csdo9Nk07UYt+F+KkcGjboynoRWWy2m1Po
smlCouqaFLkOrKTC4P3h/Zt9D41bXbzldme+nCxLmP8AQxoiQDjIyeQprd7Q6LIwnsYrm2RzhrWQb/Z+KuOa+B4jxpTiG/hBSQEc1dDxU0QjNNZBM4bXgfWF
9c6Xex31lII7iLIBIyGB5qw6qev861bZvauw2giWOEi3u0XL2pPFfFfvL4j44rDRqk1lL2N7GT3SL1HfUjBcxzFJYJjvod5WjYhkPeMcQapupVn4Zo0+plVx
8G8T2tvdri4ginHdLGHH1qt63sPp95daNPY2FlbepailzL2cSpvx4O8DgceIWqxp/pWutIEcWt2r3tv7vrUOBKp/aXk3mMVc9I242c13C2erW/an+ylPZv8A
JsfSh8q51sKwuqtXZNEk8zXW1t/WpCpbdAGSaRuEjeAJHeKQRxqrp8l75WEKnVI5mSN99R9qkA8aBXhQFIkkYb6Y3DbdyD7tlAP8x/OofZyXet5Y/uvn5j+l
P/SzLv8ApB1ED7EFuv8A+efzqH2bfFzMn3kB+R/rRij6aOd1L/yy/knjzoVD6xq8tndiGI8AgJ4df+cUKtKR3p0/rNjDKT7RXDeY4Gnltb3F9dR2lpEZriU4
RB17yT0A6mobZYXF/KdNtYWnuXbejiXrnmSeQA5knlW07LbMQ7OWeZCkt/MB284HD9xc8lH1PE1nuvUFx2atNpna8voLZnZCz0BFnkCXOoke1cEe53qg+yPq
etTk08dvG0krqiDmzHArleXcVlbvPMxCL0HMnuFUnVdXn1CVWk3ipYLFDGCxJPIADm1Dop2PLDXtgtqLDcbXWyEiCCSXH2mO6Ki7rbW5Vwv6mInkioXbzxxP
xxStN2Tu7xVl1GRrOM8ewiIMh/ebiF8hk+NWXT9KstLQrZ28cOfeYDLN5seJ+NO3CPSyNiTK9YbWXKsHnK3ML9RgY8iKsVrqFhqcZRZIpFfg8TgZI6gqedML
7ZLTryRpolks5mOWktyFDHvKnKn5VHHYu8VsxalA69O0gKt8w2PpTZg/wOty/Jz0F9Q0SFLISmWa3BWaymbgRvHDxMeIBGMc16cKtNhqltqSOIiQ6cJYZBh0
z0Yd3jxBqtSbE3d4EW51UIqe60MZ7RP3WJ9k/CpGLZUQXlrcxane71uwIMhV2ZeqFsA7p6g5+daLbKbIdYl/ZGCnF/g5at6ONl9YlMsumrbytze1YxE+YHD6
VDr6GtHgnEttqmqQjquUbPzFWPTr1ztNq9izExiOCeMHpkFW+oU/GpusvqSjwmSdNc+WjLtb9FuohGFpLDqEXHAJ7KVfnwPzFUe92P2i0h2d9J1BAvKRIiw+
a5r0TmjDleRx5VYtXNdmeegrfK4PNJ1O6hUx3ce+uMESoVNMJWgkYlAoXopbOK9RyLHMMSxpID99QfxqPudmtCvAfWNG0+XPU265+gqf7vPaKX+nfZnnS01X
UNPwbPULu3xy7KdlHyzU3Z+kza2xwF1qWdR0uUWT6kZ+talf+ifZK/B3LGSyc/atpSuPgciqjrHoPuYlaTR9US4xyhul3G+DDh8wKmrq5dkHproeLGtr6a9f
hI9bsdOulHPCtET8QSPpVj0z026NcELqOn3lkfvpiVPpg/Ssm1fQdR0G59X1OyntJT7vaDg37p5H4UxGRwPGrvRrksop/dXQeG/+k7txqdrre1+panZXAngu
GXszulcKqhRwPfjNM9Cfs9QXJABVgfln8qjmAI5UI5nhbeRs8CM9RkYrRBYWDJOW6Tk/kdTMLy4mnIJ3nOPLp9KFLsF34WI5b35ChUyJvmzmzGmbLWfq2nw+
0w/WTvxklPex/IcBT6W/t4Z1gllWN3RnXe4AhefHlw7ueK6JKkqho3V1PJlOQfjXC+sLbUrdre7hWWJuOD0PeDzB8RQJvLyzp1FJYRVtd1n9JTARtu20Wd3P
DJ6sajNhtUS+2vy4HZG2kW1BHEMCCW8yufh5mrHc7B6ZdRNC1zqSxsMFVuOY7uIzXC39HOm2lzFdW1/qsM0Lb8brOuVOCOq9xNaFZBRcTPOFjkmi3A4o81Dv
ZXVrC8r65elI1LEvHExwP4BUBDtXqVjN2t1JHdWgOXBiCSInUgrwJA44I44qlQclwXuWOy8AmlCkqVZQ6MGVgCCORB5EUKrJC+FGKQKVSEQOqaXqdvqf6W0l
o5ZMYltpG3RMvDIz0PDIPQ+FT0TmSNXZGjLAEq3NfA4o6A4U7eRJYDoYoUM1EcGaItR0k04gBjRhqTRE4pCyIvbK01S1a0v7aK6t35xyrvDz8D4isb9I3o3X
ZmE6tpTM+m7wEsTtl7ck4BB+0pJx3itoDZqqbf3SyQ2WlnDdtIbiVTyKIOAPmzD5Vq0m52KEfkzaiqM4PcYJnhXPHtEDgTxp7q9j+i9TntMndQ5TPVTxH8vh
TFjl1+IorjDwwA1h4HVpLqFvERBbdqjMTvAZ48vyoVPaQm5p0ORxYFvmaFSwMbfbWFpZF/VbaKDfILCNQoOPKu8sywxSSvndRS5wMnAGTR0PMAjuPWufOoIl
drdOeNZIu2lV1DKQmOBGRzohtba/+Xn+lVbXNnta0e2zpcUN3axggHBaVF6Dc+1gdQenKq1Fr+pAZPqkmDj3GXj8+FaoURmuDJZqPTeJGjaptDDeWL28Ecoa
TAYsAAB1qvkDuyPGobT9WvdQuWtt23gIj3w2C+eODgcOXD51MRoY4wrSNIw5s2Mn5VYobOB1Yprci1bFXxk0xtPdsyWDCNc8zEeMZ+Ayv8NWHFZ7ol7+jdds
5y27FOfVJc8sN7h+Dgf3jWgg8DmslscSL4PKDBo80gUrIxVZMVmjzSM1xu76CxTtLiTcXO6MKWJPdgA0hZHNDNRtvr+nXMixrcFJGOFWWNoyx8N4DNSGaYfI
ZNETQovjTjANJJoyedFTjhNIkUbSSOERVLMzHgoHEk1m19qDavqM+osCFlIWFTzSIe6PM5LHxNS+1uurfO+kWhzbxsBdSA8HI/sx4A+98u+oGj/6XpXBerL5
6Md9mXtRUdvIVF1Zzj3njZD8CCPxNVRj7fkM1ZNvbhW1C1hVsmOEswHQs3D8KriISQOZYgfOrLvqPAHu82W+0HZWsKcsIv4UKWBgAd3ChUSo24kVzeeKJo1k
dVMrbiAn3mwTgeOAflRk1G65ZXF7aRtZyLHd20q3EJb3SwyN09wIJGfGueR07fBLLUJr+xum68WmKm1uz/4iEDLfvDk3x4+NNdN2uWTMV/C8MsZ3H4cUYcwy
9D5cKsFtdw3Sb8EqSL3qc1JKUHlEWozWGZVf7Ma3oGoQTvHG0MT59aQkxsvIqeqkjv4cOdTQYEZB4Hke+tB3geeKzPUrm00e71USMkFrb3jrGo6AhW3VHmxw
BWqFrn2U+lGpcdBaoxTT7h1OCiF1PcV4j6gVqSuXAdgQWAJB6E1S9mNGg1lI9RuJopYFIZbZCDhuYMniPu9/PNXPeqm6WXgtri+xdCk5oZqgtwcryOaa3aO3
m7CRsDtAMlRniR44zjxrrYWtrZwiJO0jRRkAEsWJ5kk8z3k0KPNIbAbKHGGG8M5weNKFJz40M0hYDJ40RoiaRLNHBE8srrHGgLM7nAUd5NSQhdU3aXaaa6ju
LHSJzGgVlkvEPEnB9mM+fNvl31x1raKXWQ1vbF4bA8GPuvcD8VTw5nrgcKi0UKFRQFXlgDAArRXV8sqnPPCGOmY/R1qVAAMKH6CnNM9HONMt16ou4f4SR+VO
84rrIcxRhM62oj3No7wl2cndOT09kcB4CmlgvaXsC97j+dOtpm3tob49zgfJRXLRV3tRjPRQx+lC5+TBtnkyz5oUVCpEDa6FV/UdpXtrt4beON1Q4LNnieuK
62W1FvOdy5QwN97mtc/6csZOmU0c9qNAl1GH1vTiiajEBgN7s6j7Dfkeh8DVOtdS1SOU9laCKVDus3b7pQjoVxkHwrTldXUMjKyniCDkGoXaTQfXomvbNQL+
JeXIXCj7DeP3T0Pgasrsx7WQlDPKEWe0xtNAu9Q1Aq72o5Lw7RiPZUeJPCsqnWS5a5uLhjJc3BeSRyebtzx3Dp8Kf6nqn6QlEMLk2sJDn9uQjr+6DjzJ7qag
4IrdRUo5l9wVrL9zUF8E/pzsIba9t5ZIJ2iQ9rE263Ic+/yNT2m7c6hb3htNQt0u4hGJBLFhJSM4OVPsnHDljnVb0Rw+lW37ClPkSPyrpdN2N1aXHRZOyf8A
dfh/m3aJarTwsq3Y5NVdjWDTNM13T9WGLW4VpB70TgrIvmp41IZrMZYUk3Sy5K8VPVT4HmKkLPaLVtOAAmW9iH9ncH2seDjj8wa5+VH2Nis+5fs0M+FQNjtl
plyVjuWexlP2ZxhSfBhwNTiurqGVgVPEEHINUuLXZYmn0KzQzSSaiNZ2kttLJgQes3mOEKngni5+yPqadLPQ7eCQ1DUrXS7c3N1KscY4DqWPQKOZPgKo+rap
c67KDOpitEO9HbZzk9GfvPhyHieNcLie4v7n1u8l7WbkvRYx3KOg+p60VaYVY5ZROeQ/Hvos4NDOKQTxq4gR9h7CTxj+zuZV/wAWfzp0eNNIBuahfJ0Z0lH8
SAfippyONdDp3muLMz7M319i2u6gf+OR8sU42eXenlf7qgfM/wBKY6y+dZ1A/wDuH/GpTZ1MW0sn3nx8h/WhsvJgufkyWoUnJ76FSyRLHfyOiRRoxDzyrHvD
mAeJI8cA03kQ6Qm9CHlgZwOzZizhmOPZJ5+RpVzcINUtIXOMI8mTy3jhVH+aulwDLfWoOdyMPJ4b2Ao/E0NwHCX2a1aZryOG3Z2jdwrxupGPHB5Va9X1a30P
TLjUblgsVum9+8eijxJwKh9lLNd2W8bmD2aeHeahPSA41q5fSQcxW8J3h07Zxw/urj+9VcKfWtUYlzk415KVbp2cQQgBuJbH3icn6k11ppptwbm0jkbg+N1x
3MOBp0SMUS6OefZK7Pn/AFeyE+7PIB88/nTu+iNzazRKcMyEKe49PrimGz7Zju0+7Nn5qtSmaJ1+6tL8BOHimd7W4F1bQzjlKgf5iumKZaU27DLb/wC4mdR+
6faH0antAZx2ycTUuUEyBgQQCDzBorbtrA5sbme171jf2T/CeH0pWaFQwSwOJdZ1udDE+plYyMExxKjn+Lp8KaxRJEMKMZOSeZJ7yeppdCmUUhB0WTQ+NFmp
CDJpJxQJp5o9n6/qEUTDMY9t/If84+NM3jkWOcEPdWk9pqkcssbJHdW2ULfaKN/J66IeNWXb6Aep6feAcYLoRnHRZFK/iFqsxn2l86M/p1u+n+CmyO2WDL9U
9rVr4jrcSf5jU9oqbmmx97kt9ar9+f8AWN6f+PJ/mNWezj7KzgTGMRj8KzN8sDz8mdcnpmhUdqF1PHOFhQsAozjof+cUKfDJKtst0MKXcl48ihkdhCB3qg4/
4i1HFd+qYgu5MHkkzcFkHTJ5Bu/NK37fSbJBNMkcca4MjnGT1PmTmoODaJNe1L1C2Rls9xmkkbg0gHQdw4+dYYQc5bUFpTjHvs01dVsdn9FXfuIJZghZYY3D
NK547oA8eFU2HtvaluH37iVzLK4+054n4dB4AVzt7S3tFCwQRxD9hQK7daLaXSKnLzlsjOxyKeo9R16/s+SSP20Y8+P5/Sn1NNsV9U1WxvlHvIVP8J/kadKQ
yhhxBGRWeyO2TQLtjiTQ/wBnziW+H7UZ/wAP9KlzUNoR/wBKvF/ZjP8AmFSzsFBJIAHEk9K3UP2I31P2IRZsI9UuE/3sKSfFSVP0IqRzSLPZ+4kudLv5maEX
sj26Rke7EULhiO8lM46DHjUzquz8llH20DNLGB7WR7S+PlQTUWwdrcfk1wi8ETkUeaQRmjqA6YrNDNJzQzSHFUVAUDSHCNWrZWy7G0e6Ye1McL+6P5n8Krdj
ZyX93Hbpkbx4n7o6mr9FEkMaRoMIihVHcBVF0sLBOtfJGbUWUl/s7qEEQBl7EyRj9tPbX6rVAs7kXUaSbrRscFkbmpIBwfgRWqDg2cZ8Kqtxsc9xp6C2KQX9
ozxQu3uTxBjuK+PAgZ5jHdwq/Qaz0HiXTGuq3PKMKvhnUbod87j/ABGrXjACjoAKrM0Mi61LFOoSUXTK6g5AbfORnrVmkcIGbPIE1sznlHPS8mSGh2kM1o88
qAmWViM9w9kf5aFO9KiMWmWiEcREpOe8jJ/GhRSEFtQSikkkZteXtzqEna3U7ysePtHgPIdKmdiADqUp6iDh8xQoUM0/mjBW82LJdqIc6FCi4QK9tvGraZbu
R7Sz4HxU5/CmekOX06Esc4BHwBoUKHaj6jMOo8yU0M41C7/+KM/VqseiWkWpa9a2lyu/AUeZk6OUxgHwyeI64oUKextaZ4Num6iXTWh7WnP1W/hx4Z3gfoTU
lQoVzj+Ap8sqe0djBZ3SNAu4JQWKjkD4VE0KFbK/Eol2ChQoVMQY6URoUKQizbIwp2M9xj9ZvBM9wxmrAKFCsVnky6HQdKj99fOhQqtlqPN1+AdrbzP/AKhL
/wD0apa74W8v7uPyoUKN1dI5efm/5LQQF9kcAOAoUKFGAiz/2Q==
]=]

task.spawn(function()
    if SETTINGS_ASSET_ID ~= "" then
        SettingsIcon.Image = SETTINGS_ASSET_ID
        return
    end
    local getAsset = getcustomasset or getsynasset
    if not (writefile and getAsset) then return end
    local ok, res = pcall(function()
        writefile("dragonhub_settings.jpg", b64decode(SETTINGS_B64))
        return getAsset("dragonhub_settings.jpg")
    end)
    if ok and res then SettingsIcon.Image = res end
end)

local BG = { Enabled = true, Bright = 30 }   -- Bright = ความสว่างของรูป (%)

local BgImg = new("ImageLabel", {
    Name = "Background", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
    ScaleType = Enum.ScaleType.Crop, ZIndex = 0, Visible = false, Parent = Main,
}, { corner(14) })

local bgReady = false
function BG.Apply()
    local show = BG.Enabled and bgReady
    BgImg.Visible = show
    local g = math.floor(255 * BG.Bright / 100)
    BgImg.ImageColor3 = Color3.fromRGB(g, g, g)
    Sidebar.BackgroundTransparency = show and 0.35 or 0
end
BG.Apply()

task.spawn(function()
    local asset = loadBgAsset()
    if asset then
        BgImg.Image = asset
        bgReady = true
    end
    BG.Apply()
end)

local BgCard = card(T.Settings, "Right", "พื้นหลัง UI")
toggle(BgCard, "เปิดรูปพื้นหลัง", true, function(v)
    BG.Enabled = v
    BG.Apply()
end)
slider(BgCard, "ความสว่างรูป", 5, 80, BG.Bright, function(v) return v .. "%" end, function(v)
    BG.Bright = v
    BG.Apply()
end)

--------------------------------------------------
-- AFK: กันเด้งออกเซิร์ฟ (Roblox เตะคนที่ไม่ขยับประมาณ 20 นาที)
--------------------------------------------------
local AFK = { Enabled = true }   -- รันแล้วเปิดไว้เลย

connect(LocalPlayer.Idled, function()
    if not AFK.Enabled then return end
    pcall(function()
        local vu = game:GetService("VirtualUser")
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end)
end)

local AFKCard = card(T.Settings, "Right", "AFK")
toggle(AFKCard, "เปิดกันเด้งออกเซิร์ฟ", true, function(v)
    AFK.Enabled = v
end)
new("TextLabel", {
    Text = "ยืน AFK ได้นาน ๆ โดยไม่โดนเตะเพราะไม่ขยับ (กันได้เฉพาะระบบเตะของ Roblox)",
    Font = Enum.Font.Gotham, TextSize = 12, TextColor3 = C.SubText,
    TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top, BackgroundTransparency = 1,
    Size = UDim2.new(1, 0, 0, 34), LayoutOrder = nextOrder(AFKCard), Parent = AFKCard.Frame,
})

--------------------------------------------------
-- เปิด/ปิด UI
--------------------------------------------------
local function setVisible(v) Main.Visible = v end
local function toggleUI() setVisible(not Main.Visible) end

connect(CloseBtn.MouseButton1Click, function() setVisible(false) end)
connect(MinBtn.MouseButton1Click,   function() setVisible(false) end)

connect(UserInputService.InputBegan, function(i, gp)
    if not gp and i.KeyCode == Enum.KeyCode.RightControl then toggleUI() end
end)

--------------------------------------------------
-- ลากหน้าต่าง (ระบบเดียว ไม่เด้ง)
--------------------------------------------------
do
    local dragging, dragInput, startPos, startMouse

    local function clampPos(x, y)
        local vp = ScreenGui.AbsoluteSize
        local sz = Main.AbsoluteSize
        x = math.clamp(x, sz.X / 2, math.max(sz.X / 2, vp.X - sz.X / 2))
        y = math.clamp(y, sz.Y / 2, math.max(sz.Y / 2, vp.Y - sz.Y / 2))
        return x, y
    end

    local function beginDrag(i)
        if dragging or UIPrefs.Locked then return end
        if i.UserInputType ~= Enum.UserInputType.MouseButton1
            and i.UserInputType ~= Enum.UserInputType.Touch then return end
        dragging, dragInput = true, i
        local abs = Main.AbsolutePosition - ScreenGui.AbsolutePosition + Main.AbsoluteSize / 2
        startPos = abs
        startMouse = Vector2.new(i.Position.X, i.Position.Y)
    end

    connect(Header.InputBegan, beginDrag)
    connect(TitleArea.InputBegan, beginDrag)

    connect(UserInputService.InputChanged, function(i)
        if not dragging then return end
        if dragInput.UserInputType == Enum.UserInputType.Touch then
            if i ~= dragInput then return end
        elseif i.UserInputType ~= Enum.UserInputType.MouseMovement then
            return
        end
        local d = Vector2.new(i.Position.X, i.Position.Y) - startMouse
        local x, y = clampPos(startPos.X + d.X, startPos.Y + d.Y)
        Main.Position = UDim2.fromOffset(x, y)
    end)

    connect(UserInputService.InputEnded, function(i)
        if dragging and (i == dragInput or i.UserInputType == Enum.UserInputType.MouseButton1) then
            dragging = false
        end
    end)
end

--------------------------------------------------
-- แตะ 3 นิ้ว "พร้อมกัน" 2 ครั้ง เพื่อเปิด/ปิด (มือถือ)
--------------------------------------------------
do
    local REQUIRED_FINGERS = 3
    local REQUIRED_TAPS    = 2
    local SIMUL_WINDOW     = 0.2   -- นิ้วทั้ง 3 ต้องแตะลงภายในเวลานี้
    local MAX_HOLD         = 0.5   -- นิ้วที่นับเป็น "แตะ" ต้องปล่อยภายในเวลานี้
    local TAP_GAP          = 1.0   -- เวลาสูงสุดระหว่างการแตะ 3 นิ้วรอบที่ 1 กับ 2

    -- นิ้วที่ค้างอยู่ (เช่น นิ้วที่เดินด้วยจอยสติ๊ก) จะไม่ถูกนับ เพราะไม่ใช่การ "แตะ"
    -- นับเฉพาะนิ้วที่แตะแล้วปล่อยเร็ว จึงแตะ 3 นิ้วระหว่างเดินได้
    local down = {}            -- [input] = เวลาที่แตะลง (นิ้วที่ยังไม่ปล่อย)
    local taps = {}            -- { start = เวลาที่แตะลง } ของนิ้วที่แตะเร็วและปล่อยแล้ว
    local tapCount, lastTap = 0, 0

    connect(UserInputService.InputBegan, function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch then return end
        down[input] = os.clock()
    end)

    connect(UserInputService.InputEnded, function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch then return end
        local startT = down[input]
        down[input] = nil
        if not startT then return end

        local now = os.clock()
        if now - startT > MAX_HOLD then return end   -- ค้างนาน = นิ้วเดิน/ลาก ไม่ใช่การแตะ
        table.insert(taps, { start = startT })

        -- ทิ้งการแตะเก่า
        for i = #taps, 1, -1 do
            if now - taps[i].start > 2 then table.remove(taps, i) end
        end

        -- ยังมีนิ้วที่เพิ่งแตะลงพร้อมกันและยังไม่ปล่อย -> รอให้ปล่อยครบก่อนค่อยนับ
        for _, t in pairs(down) do
            if math.abs(t - startT) <= SIMUL_WINDOW then return end
        end

        -- รวมนิ้วที่แตะลงพร้อมกัน (ภายใน SIMUL_WINDOW)
        local group = {}
        for i, tp in ipairs(taps) do
            if math.abs(tp.start - startT) <= SIMUL_WINDOW then table.insert(group, i) end
        end
        for k = #group, 1, -1 do table.remove(taps, group[k]) end

        if #group ~= REQUIRED_FINGERS then
            tapCount = 0
            return
        end

        if now - lastTap > TAP_GAP then tapCount = 0 end
        lastTap = now
        tapCount += 1
        if tapCount >= REQUIRED_TAPS then
            tapCount = 0
            toggleUI()
        end
    end)
end

--------------------------------------------------
-- เก็บกวาดเมื่อรันซ้ำ
--------------------------------------------------
local function cleanup()
    pcall(setAntiFling, false)
    for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
    pcall(function() ScreenGui:Destroy() end)
    pcall(function() CursorGui:Destroy() end)
    UserInputService.MouseIconEnabled = true
end
if getgenv then getgenv().DragonHubCleanup = cleanup end

-- ไว้ใช้ตอนเพิ่มฟังก์ชันทีหลัง: T.<ชื่อ>.Left / T.<ชื่อ>.Right คือคอลัมน์ซ้าย/ขวาของแต่ละแท็บ
return T
