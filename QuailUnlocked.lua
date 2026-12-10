loadstring(" function LPH_NO_VIRTUALIZE(f) return f end;\n")()
local getgenv = getgenv or function()
    return _G
end

if getgenv().__quailKeySysLoaded then
    return
end

getgenv().__quailKeySysLoaded = true

if not game:IsLoaded() then
    game.Loaded:Wait()
end
local QuailUI = loadstring([[
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local Player = Players.LocalPlayer
local Mouse = Player:GetMouse()
local ExecutorName = "" pcall(function()
    if identifyexecutor then
        ExecutorName = identifyexecutor():lower()
    elseif getexecutorname then
        ExecutorName = getexecutorname():lower()
    end
end
)
local _mobileExecutorSet = {
    ["delta"] = true,
    ["codex"] = true,
    ["cryptic"] = true,
    ["arceus x"] = true,
    ["arceus neo"] = true,
    ["arceusx"] = true,
    ["arceusneo"] = true,
    ["hydrogen"] = true
}
local IsMobile = false
if ExecutorName ~= "" then
    IsMobile = _mobileExecutorSet[ExecutorName] == true
    if not IsMobile then
        for name in pairs(_mobileExecutorSet) do
            if ExecutorName:find(name, 1, true) then
                IsMobile = true
                break
            end
        end
    end
end
if not IsMobile then
    local touch = UserInputService.TouchEnabled
    local mouse = UserInputService.MouseEnabled
    if touch and not mouse then
        IsMobile = true
    end
end
local IsConsole = not IsMobile and UserInputService.GamepadEnabled and not UserInputService.MouseEnabled
local IsPC = not IsMobile and not IsConsole
local function GetSafeParent()
    local ok, r = pcall(function()
        if gethui then
            return gethui()
        end
    end
    )
    if ok and r then
        return r
    end
    local ok2, r2 = pcall(function()
        return game:GetService("CoreGui")
    end
    )
    if ok2 and r2 then
        return r2
    end
    return Player:WaitForChild("PlayerGui")
end
local FS = {} FS.writefile = writefile or function()
end
FS.readfile = readfile or function()
    return "{}"
end
FS.isfile = isfile or function()
    return false
end
FS.isfolder = isfolder or function()
    return false
end
FS.makefolder = makefolder or function()
end
FS.delfile = delfile or function()
end
FS.listfiles = listfiles or function()
    return {}
end
local Theme = {
    Accent = Color3.fromRGB(60, 130, 255),
    AccentDark = Color3.fromRGB(40, 100, 220),
    AccentLight = Color3.fromRGB(90, 160, 255),
    AccentGlow = Color3.fromRGB(60, 130, 255),
    Background = Color3.fromRGB(10, 10, 16),
    Surface = Color3.fromRGB(16, 16, 24),
    SurfaceLight = Color3.fromRGB(22, 22, 33),
    SurfaceHover = Color3.fromRGB(28, 28, 42),
    Card = Color3.fromRGB(18, 18, 28),
    CardHover = Color3.fromRGB(24, 24, 36),
    CardBorder = Color3.fromRGB(32, 32, 50),
    Border = Color3.fromRGB(35, 35, 52),
    BorderLight = Color3.fromRGB(45, 45, 65),
    Text = Color3.fromRGB(230, 232, 240),
    TextSub = Color3.fromRGB(170, 175, 195),
    TextDim = Color3.fromRGB(120, 125, 145),
    TextMuted = Color3.fromRGB(80, 85, 105),
    ToggleOn = Color3.fromRGB(60, 130, 255),
    ToggleOff = Color3.fromRGB(45, 45, 65),
    Danger = Color3.fromRGB(240, 60, 70),
    Success = Color3.fromRGB(40, 200, 110),
    Warning = Color3.fromRGB(255, 175, 40)
}
local Anim = {
    Instant = TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    Fast = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    Normal = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    Smooth = TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    Bounce = TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
}
local Util = {} function Util.Tween(obj, info, props)
    if not obj or not obj.Parent then
        return nil
    end
    local tween = TweenService:Create(obj, info, props) tween:Play()
    return tween
end
function Util.Create(class, props, children)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            pcall(function()
                inst[k] = v
            end
            )
        end
    end
    for _, child in ipairs(children or {}) do
        child.Parent = inst
    end
    if props and props.Parent then
        inst.Parent = props.Parent
    end
    return inst
end
function Util.Ripple(button, x, y)
    local circle = Util.Create("Frame", {
        Parent = button, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.88, Position = UDim2.new(0, x - button.AbsolutePosition.X, 0, y - button.AbsolutePosition.Y), Size = UDim2.new(0, 0, 0, 0), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = button.ZIndex + 5
    }
    , {
        Util.Create("UICorner", {
            CornerRadius = UDim.new(1, 0)
        }
        )
    }
    )
    local ms = math.max(button.AbsoluteSize.X, button.AbsoluteSize.Y) * 2.5
    local tw = Util.Tween(circle, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, ms, 0, ms), BackgroundTransparency = 1
    }
    )
    if tw then
        tw.Completed:Connect(function()
            circle:Destroy()
        end
        )
    end
end
function Util.ResolveImage(url)
    if not url or url == "" then
        return ""
    end
    if url:sub(1, 4) ~= "http" then
        return url
    end
    local resolvers = {
        getcustomasset,
        getsynasset
    }
    for _, resolver in ipairs(resolvers) do
        if type(resolver) == "function" then
            local fileName = "QuailUniversal/cache/" .."logo.png" pcall(function()
                if not FS.isfolder("QuailUniversal/cache") then
                    FS.makefolder("QuailUniversal/cache")
                end
                if not FS.isfile(fileName) then
                    local resp = (syn and syn.request or http_request or request) ({
                        Url = url, Method = "GET"
                    }
                    )
                    if resp and resp.Body then
                        FS.writefile(fileName, resp.Body)
                    end
                end
            end
            )
            local ok, asset = pcall(resolver, fileName)
            if ok and asset then
                return asset
            end
        end
    end
    return url
end
local GuiInset = GuiService:GetGuiInset()
local Library = {} Library.__index = Library
Library.ConfigFolder = "QuailUniversal" Library.Destroyed = false
function Library:EnsureConfigFolder()
    if not FS.isfolder(self.ConfigFolder) then
        FS.makefolder(self.ConfigFolder)
    end
end
function Library:CreateKeySystem(options)
    options = options or {}
    local title = options.Title or "QUAIL UNIVERSAL"
    local subtitle = options.Subtitle or "Authentication"
    local scriptId = options.ScriptId or ""
    local lootlabsUrl = options.LootlabsUrl or ""
    local linkvertiseUrl = options.LinkvertiseUrl or ""
    local workInkUrl = options.WorkInkUrl or ""
    local getKeyUrl = options.GetKeyUrl or ""
    local discordUrl = options.DiscordUrl or ""
    local logoUrl = Util.ResolveImage(options.LogoUrl or "")
    local savedPath = options.SavedKeyPath or(self.ConfigFolder .."/_key.txt")
    local onSuccess = options.OnSuccess or function()
    end
    local onFail = options.OnFail or function()
    end
    self:EnsureConfigFolder()
    local savedKey = ""
    if FS.isfile(savedPath) then
        local ok, k = pcall(FS.readfile, savedPath)
        if ok and k then
            savedKey = k:gsub("%s+", "")
        end
    end
    if savedKey ~= "" and scriptId ~= "" then
        local autoValid = false
        local ok, api = pcall(function()
            return loadstring(game:HttpGet("https://sdkapi-public.luarmor.net/library.lua")) ()
        end
        )
        if ok and api then
            api.script_id = scriptId
            local ok2, st = pcall(function()
                return api.check_key(savedKey)
            end
            )
            if ok2 and st and st.code == "KEY_VALID" then
                autoValid = true
            end
        end
        if autoValid then
            task.spawn(onSuccess, savedKey)
            return nil
        end
        pcall(function()
            FS.delfile(savedPath)
        end
        ) savedKey = ""
    end
    local hasBrandedLinks = lootlabsUrl ~= "" or linkvertiseUrl ~= "" or workInkUrl ~= ""
    local hasLegacyGetKey = not hasBrandedLinks and getKeyUrl ~= ""
    local hasDiscord = discordUrl ~= ""
    local pW = IsMobile and 320 or 390
    local numBrandedLinks = (lootlabsUrl ~= "" and 1 or 0) + (linkvertiseUrl ~= "" and 1 or 0) + (workInkUrl ~= "" and 1 or 0)
    local pH
    if numBrandedLinks >= 3 then
        pH = IsMobile and 455 or 485
    elseif hasBrandedLinks then
        pH = IsMobile and 410 or 440
    else
        pH = IsMobile and 340 or 370
    end
    local sg = Util.Create("ScreenGui", {
        Parent = GetSafeParent(), Name = HttpService:GenerateGUID(false):sub(1, 8), ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, DisplayOrder = 999998
    }
    ) self._keyGui = sg
    local bg = Util.Create("Frame", {
        Parent = sg, BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.35, Size = UDim2.new(1, 0, 1, 0)
    }
    )
    local panel = Util.Create("Frame", {
        Parent = sg, BackgroundColor3 = Theme.Background, Size = UDim2.new(0, pW * 0.92, 0, pH * 0.92), Position = UDim2.new(0.5, 0, 0.5, 0), AnchorPoint = Vector2.new(0.5, 0.5), ClipsDescendants = true
    }
    , {
        Util.Create("UICorner", {
            CornerRadius = UDim.new(0, 12)
        }
        ), Util.Create("UIStroke", {
            Color = Theme.Border, Thickness = 1
        }
        )
    }
    ) panel.BackgroundTransparency = 0.5
    Util.Tween(panel, Anim.Bounce, {
        Size = UDim2.new(0, pW, 0, pH), BackgroundTransparency = 0
    }
    )
    local accentBar = Util.Create("Frame", {
        Parent = panel, BackgroundColor3 = Theme.Accent, Size = UDim2.new(1, 0, 0, 24), Position = UDim2.new(0, 0, 0, 0), BorderSizePixel = 0
    }
    , {
        Util.Create("UICorner", {
            CornerRadius = UDim.new(0, 12)
        }
        )
    }
    ) Util.Create("Frame", {
        Parent = accentBar, BackgroundColor3 = Theme.Background, Size = UDim2.new(1, 0, 1, - 3), Position = UDim2.new(0, 0, 0, 3), BorderSizePixel = 0
    }
    , {
        Util.Create("UICorner", {
            CornerRadius = UDim.new(0, 10)
        }
        )
    }
    ) Util.Create("UIGradient", {
        Parent = accentBar, Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(50, 115, 240)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(90, 160, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(50, 115, 240))
        }
        )
    }
    )
    local yOff = 20
    if logoUrl ~= "" then
        local logoSize = IsMobile and 48 or 52
        local logoContainer = Util.Create("Frame", {
            Parent = panel, BackgroundTransparency = 1, Size = UDim2.new(0, logoSize + 4, 0, logoSize + 4), Position = UDim2.new(0.5, 0, 0, yOff), AnchorPoint = Vector2.new(0.5, 0)
        }
        ) Util.Create("ImageLabel", {
            Parent = logoContainer, BackgroundTransparency = 1, Image = logoUrl, Size = UDim2.new(1, 0, 1, 0), ScaleType = Enum.ScaleType.Fit
        }
        ) yOff = yOff + logoSize + 12
    end
    Util.Create("TextLabel", {
        Parent = panel, BackgroundTransparency = 1, Text = title, TextColor3 = Theme.Text, TextSize = IsMobile and 18 or 20, Font = Enum.Font.GothamBold, Size = UDim2.new(1, - 40, 0, 24), Position = UDim2.new(0, 20, 0, yOff), TextXAlignment = Enum.TextXAlignment.Center
    }
    ) Util.Create("TextLabel", {
        Parent = panel, BackgroundTransparency = 1, Text = subtitle, TextColor3 = Theme.TextDim, TextSize = IsMobile and 11 or 12, Font = Enum.Font.Gotham, Size = UDim2.new(1, - 40, 0, 16), Position = UDim2.new(0, 20, 0, yOff + 26), TextXAlignment = Enum.TextXAlignment.Center
    }
    ) Util.Create("Frame", {
        Parent = panel, BackgroundColor3 = Theme.Border, BackgroundTransparency = 0.5, Size = UDim2.new(1, - 60, 0, 1), Position = UDim2.new(0, 30, 0, yOff + 52), BorderSizePixel = 0
    }
    )
    local keyLinksEndY = yOff + 60
    if hasBrandedLinks then
        local linkSectionY = yOff + 62
        Util.Create("TextLabel", {
            Parent = panel, BackgroundTransparency = 1, Text = "Get your key from one of these links", TextColor3 = Theme.TextSub, TextSize = IsMobile and 10 or 11, Font = Enum.Font.Gotham, TextWrapped = true, Size = UDim2.new(1, - 40, 0, 14), Position = UDim2.new(0, 20, 0, linkSectionY), TextXAlignment = Enum.TextXAlignment.Center
        }
        ) Util.Create("TextLabel", {
            Parent = panel, BackgroundTransparency = 1, Text = "Copy the link and paste it in your browser", TextColor3 = Theme.TextMuted, TextSize = IsMobile and 9 or 10, Font = Enum.Font.Gotham, TextWrapped = true, Size = UDim2.new(1, - 40, 0, 12), Position = UDim2.new(0, 20, 0, linkSectionY + 16), TextXAlignment = Enum.TextXAlignment.Center
        }
        )
        local linkBtnY = linkSectionY + 36
        local linkBtnH = IsMobile and 34 or 36
        local linkBtnGap = 8
        local sidePad = 20
        local hasLL = lootlabsUrl ~= ""
        local hasLK = linkvertiseUrl ~= ""
        local hasWI = workInkUrl ~= ""
        local numLinks = (hasLL and 1 or 0) + (hasLK and 1 or 0) + (hasWI and 1 or 0)
        local llColor = Color3.fromRGB(134, 25, 252)
        local llColorHover = Color3.fromRGB(107, 17, 224)
        local lkColor = Color3.fromRGB(255, 129, 20)
        local lkColorHover = Color3.fromRGB(224, 108, 10)
        local wiColor = Color3.fromRGB(0, 153, 116)
        local wiColorHover = Color3.fromRGB(20, 173, 136)
        local btnTextColor = Color3.new(1, 1, 1)
        local statusLabelY
        local function _createKeyLinkBtn(props)
            local btn = Util.Create("TextButton", {
                Parent = panel, BackgroundColor3 = props.Color, Size = props.Size, Position = props.Position, Text = props.Label, TextColor3 = btnTextColor, TextSize = IsMobile and 11 or 13, Font = Enum.Font.GothamBold, AutoButtonColor = false
            }
            , {
                Util.Create("UICorner", {
                    CornerRadius = UDim.new(0, 8)
                }
                )
            }
            ) btn.MouseEnter:Connect(function()
                Util.Tween(btn, Anim.Fast, {
                    BackgroundColor3 = props.ColorHover
                }
                )
            end
            ) btn.MouseLeave:Connect(function()
                Util.Tween(btn, Anim.Fast, {
                    BackgroundColor3 = props.Color
                }
                )
            end
            ) btn.MouseButton1Click:Connect(function()
                if setclipboard then
                    setclipboard(props.Url)
                end
                Util.Ripple(btn, btn.AbsolutePosition.X + btn.AbsoluteSize.X * 0.5, btn.AbsolutePosition.Y + btn.AbsoluteSize.Y * 0.5)
            end
            )
            return btn
        end
        if numLinks == 3 then
            local fullW = pW - sidePad * 2
            local halfW = (fullW - linkBtnGap) / 2
            local row2Y = linkBtnY + linkBtnH + linkBtnGap
            _createKeyLinkBtn({
                Color = lkColor, ColorHover = lkColorHover, Url = linkvertiseUrl, Label = "Linkvertise (Recommended)", Size = UDim2.new(0, fullW, 0, linkBtnH), Position = UDim2.new(0, sidePad, 0, linkBtnY)
            }
            ) _createKeyLinkBtn({
                Color = llColor, ColorHover = llColorHover, Url = lootlabsUrl, Label = "Lootlabs", Size = UDim2.new(0, halfW, 0, linkBtnH), Position = UDim2.new(0, sidePad, 0, row2Y)
            }
            ) _createKeyLinkBtn({
                Color = wiColor, ColorHover = wiColorHover, Url = workInkUrl, Label = "Work.ink", Size = UDim2.new(0, halfW, 0, linkBtnH), Position = UDim2.new(0, sidePad + halfW + linkBtnGap, 0, row2Y)
            }
            ) statusLabelY = row2Y + linkBtnH + 8
        elseif numLinks == 2 then
            local halfW = (pW - sidePad * 2 - linkBtnGap) / 2
            local providers = {}
            if hasLK then
                providers[# providers + 1] = {
                    Color = lkColor,
                    ColorHover = lkColorHover,
                    Url = linkvertiseUrl,
                    Label = "Linkvertise"
                }
            end
            if hasLL then
                providers[# providers + 1] = {
                    Color = llColor,
                    ColorHover = llColorHover,
                    Url = lootlabsUrl,
                    Label = "Lootlabs"
                }
            end
            if hasWI then
                providers[# providers + 1] = {
                    Color = wiColor,
                    ColorHover = wiColorHover,
                    Url = workInkUrl,
                    Label = "Work.ink"
                }
            end
            for i, p in ipairs(providers) do
                local xPos = (i == 1) and sidePad or(sidePad + halfW + linkBtnGap) _createKeyLinkBtn({
                    Color = p.Color, ColorHover = p.ColorHover, Url = p.Url, Label = p.Label, Size = UDim2.new(0, halfW, 0, linkBtnH), Position = UDim2.new(0, xPos, 0, linkBtnY)
                }
                )
            end
            statusLabelY = linkBtnY + linkBtnH + 8
        elseif numLinks == 1 then
            local p
            if hasLK then
                p = {
                    Color = lkColor,
                    ColorHover = lkColorHover,
                    Url = linkvertiseUrl,
                    Label = "Linkvertise"
                }
            elseif hasLL then
                p = {
                    Color = llColor,
                    ColorHover = llColorHover,
                    Url = lootlabsUrl,
                    Label = "Lootlabs"
                }
            else
                p = {
                    Color = wiColor,
                    ColorHover = wiColorHover,
                    Url = workInkUrl,
                    Label = "Work.ink"
                }
            end
            _createKeyLinkBtn({
                Color = p.Color, ColorHover = p.ColorHover, Url = p.Url, Label = p.Label, Size = UDim2.new(1, - sidePad * 2, 0, linkBtnH), Position = UDim2.new(0, sidePad, 0, linkBtnY)
            }
            ) statusLabelY = linkBtnY + linkBtnH + 8
        end
        keyLinksEndY = statusLabelY or(linkBtnY + linkBtnH + 8)
    end
    local statusLabel = Util.Create("TextLabel", {
        Parent = panel, BackgroundTransparency = 1, Text = "", TextColor3 = Theme.TextDim, TextSize = 11, Font = Enum.Font.Gotham, Size = UDim2.new(1, - 40, 0, 16), Position = UDim2.new(0, 20, 0, keyLinksEndY), TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true
    }
    )
    if hasBrandedLinks then
        local function _connectStatusFeedback(parent, url, label)
            for _, child in ipairs(parent:GetChildren()) do
                if child:IsA("TextButton") and child.Text == label then
                    child.MouseButton1Click:Connect(function()
                        statusLabel.Text = label .." link copied to clipboard" statusLabel.TextColor3 = Theme.Success
                        task.delay(3, function()
                            if statusLabel and statusLabel.Parent and statusLabel.Text:find("copied") then
                                Util.Tween(statusLabel, Anim.Fast, {
                                    TextTransparency = 1
                                }
                                ) task.delay(0.2, function()
                                    if statusLabel and statusLabel.Parent then
                                        statusLabel.Text = "" statusLabel.TextTransparency = 0
                                    end
                                end
                                )
                            end
                        end
                        )
                    end
                    )
                    break
                end
            end
        end
        if linkvertiseUrl ~= "" then
            local lkLabel = numBrandedLinks == 3 and "Linkvertise (Recommended)" or "Linkvertise" _connectStatusFeedback(panel, linkvertiseUrl, lkLabel)
        end
        if lootlabsUrl ~= "" then
            _connectStatusFeedback(panel, lootlabsUrl, "Lootlabs")
        end
        if workInkUrl ~= "" then
            _connectStatusFeedback(panel, workInkUrl, "Work.ink")
        end
    end
    local inputY = keyLinksEndY + 22
    local inputBg = Util.Create("Frame", {
        Parent = panel, BackgroundColor3 = Theme.SurfaceLight, Size = UDim2.new(1, - 40, 0, 36), Position = UDim2.new(0, 20, 0, inputY)
    }
    , {
        Util.Create("UICorner", {
            CornerRadius = UDim.new(0, 8)
        }
        ), Util.Create("UIStroke", {
            Color = Theme.Border, Thickness = 1
        }
        )
    }
    )
    local keyInput = Util.Create("TextBox", {
        Parent = inputBg, BackgroundTransparency = 1, Size = UDim2.new(1, - 20, 1, 0), Position = UDim2.new(0, 10, 0, 0), Text = savedKey, PlaceholderText = "Enter your key...", PlaceholderColor3 = Theme.TextMuted, TextColor3 = Theme.Text, TextSize = 13, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false
    }
    ) keyInput.Focused:Connect(function()
        Util.Tween(inputBg:FindFirstChildOfClass("UIStroke"), Anim.Fast, {
            Color = Theme.Accent
        }
        )
    end
    ) keyInput.FocusLost:Connect(function()
        Util.Tween(inputBg:FindFirstChildOfClass("UIStroke"), Anim.Fast, {
            Color = Theme.Border
        }
        )
    end
    )
    local valBtnY = inputY + 46
    local valBtn = Util.Create("TextButton", {
        Parent = panel, BackgroundColor3 = Theme.Accent, Size = UDim2.new(1, - 40, 0, 36), Position = UDim2.new(0, 20, 0, valBtnY), Text = "Validate", TextColor3 = Color3.new(1, 1, 1), TextSize = 14, Font = Enum.Font.GothamBold, AutoButtonColor = false
    }
    , {
        Util.Create("UICorner", {
            CornerRadius = UDim.new(0, 8)
        }
        )
    }
    )
    local bottomY = valBtnY + 66
    local promoY = valBtnY + 40
    local promoFrame = Util.Create("Frame", {
        Parent = panel, BackgroundColor3 = Color3.fromRGB(40, 35, 18), Size = UDim2.new(1, - 40, 0, 22), Position = UDim2.new(0, 20, 0, promoY)
    }
    , {
        Util.Create("UICorner", {
            CornerRadius = UDim.new(0, 6)
        }
        ), Util.Create("UIStroke", {
            Color = Color3.fromRGB(200, 165, 50), Thickness = 1, Transparency = 0.45
        }
        )
    }
    ) Util.Create("TextLabel", {
        Parent = promoFrame, BackgroundTransparency = 1, Text = "Lifetime keys are sold for 5\226\130\172 (~$6) on our Discord", TextColor3 = Color3.fromRGB(230, 195, 80), TextSize = IsMobile and 10 or 11, Font = Enum.Font.GothamMedium, Size = UDim2.new(1, - 12, 1, 0), Position = UDim2.new(0, 6, 0, 0), TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = true
    }
    )
    if hasLegacyGetKey and hasDiscord then
        local btnGap = 8
        local btnW = (pW - 40 - btnGap) / 2
        local gkBtn = Util.Create("TextButton", {
            Parent = panel, BackgroundColor3 = Theme.SurfaceLight, Size = UDim2.new(0, btnW, 0, 32), Position = UDim2.new(0, 20, 0, bottomY), Text = "Get Key", TextColor3 = Theme.TextSub, TextSize = 12, Font = Enum.Font.GothamMedium, AutoButtonColor = false
        }
        , {
            Util.Create("UICorner", {
                CornerRadius = UDim.new(0, 8)
            }
            ), Util.Create("UIStroke", {
                Color = Theme.Border, Thickness = 1, Transparency = 0.5
            }
            )
        }
        ) gkBtn.MouseEnter:Connect(function()
            Util.Tween(gkBtn, Anim.Fast, {
                BackgroundColor3 = Theme.SurfaceHover
            }
            )
        end
        ) gkBtn.MouseLeave:Connect(function()
            Util.Tween(gkBtn, Anim.Fast, {
                BackgroundColor3 = Theme.SurfaceLight
            }
            )
        end
        ) gkBtn.MouseButton1Click:Connect(function()
            if setclipboard then
                setclipboard(getKeyUrl)
            end
            statusLabel.Text = "Key link copied to clipboard" statusLabel.TextColor3 = Theme.Success
        end
        )
        local dcBtn = Util.Create("TextButton", {
            Parent = panel, BackgroundColor3 = Color3.fromRGB(88, 101, 242), BackgroundTransparency = 0.15, Size = UDim2.new(0, btnW, 0, 32), Position = UDim2.new(0, 20 + btnW + btnGap, 0, bottomY), Text = "Discord", TextColor3 = Color3.fromRGB(220, 225, 255), TextSize = 12, Font = Enum.Font.GothamMedium, AutoButtonColor = false
        }
        , {
            Util.Create("UICorner", {
                CornerRadius = UDim.new(0, 8)
            }
            )
        }
        ) dcBtn.MouseEnter:Connect(function()
            Util.Tween(dcBtn, Anim.Fast, {
                BackgroundTransparency = 0
            }
            )
        end
        ) dcBtn.MouseLeave:Connect(function()
            Util.Tween(dcBtn, Anim.Fast, {
                BackgroundTransparency = 0.15
            }
            )
        end
        ) dcBtn.MouseButton1Click:Connect(function()
            if setclipboard then
                setclipboard(discordUrl)
            end
            statusLabel.Text = "Discord link copied" statusLabel.TextColor3 = Theme.Accent
        end
        )
    elseif hasLegacyGetKey then
        local gkBtn = Util.Create("TextButton", {
            Parent = panel, BackgroundColor3 = Theme.SurfaceLight, Size = UDim2.new(1, - 40, 0, 32), Position = UDim2.new(0, 20, 0, bottomY), Text = "Get a Key", TextColor3 = Theme.TextSub, TextSize = 12, Font = Enum.Font.GothamMedium, AutoButtonColor = false
        }
        , {
            Util.Create("UICorner", {
                CornerRadius = UDim.new(0, 8)
            }
            ), Util.Create("UIStroke", {
                Color = Theme.Border, Thickness = 1, Transparency = 0.5
            }
            )
        }
        ) gkBtn.MouseEnter:Connect(function()
            Util.Tween(gkBtn, Anim.Fast, {
                BackgroundColor3 = Theme.SurfaceHover
            }
            )
        end
        ) gkBtn.MouseLeave:Connect(function()
            Util.Tween(gkBtn, Anim.Fast, {
                BackgroundColor3 = Theme.SurfaceLight
            }
            )
        end
        ) gkBtn.MouseButton1Click:Connect(function()
            if setclipboard then
                setclipboard(getKeyUrl)
            end
            statusLabel.Text = "Key link copied to clipboard" statusLabel.TextColor3 = Theme.Success
        end
        )
    elseif hasDiscord then
        local dcBtn = Util.Create("TextButton", {
            Parent = panel, BackgroundColor3 = Color3.fromRGB(88, 101, 242), BackgroundTransparency = 0.15, Size = UDim2.new(1, - 40, 0, 32), Position = UDim2.new(0, 20, 0, bottomY), Text = "Discord", TextColor3 = Color3.fromRGB(220, 225, 255), TextSize = 12, Font = Enum.Font.GothamMedium, AutoButtonColor = false
        }
        , {
            Util.Create("UICorner", {
                CornerRadius = UDim.new(0, 8)
            }
            )
        }
        ) dcBtn.MouseEnter:Connect(function()
            Util.Tween(dcBtn, Anim.Fast, {
                BackgroundTransparency = 0
            }
            )
        end
        ) dcBtn.MouseLeave:Connect(function()
            Util.Tween(dcBtn, Anim.Fast, {
                BackgroundTransparency = 0.15
            }
            )
        end
        ) dcBtn.MouseButton1Click:Connect(function()
            if setclipboard then
                setclipboard(discordUrl)
            end
            statusLabel.Text = "Discord invite copied" statusLabel.TextColor3 = Theme.Accent
        end
        )
    end
    local footerText = hasDiscord and "Need help? Join the Discord" or "Contact support for assistance" Util.Create("TextLabel", {
        Parent = panel, BackgroundTransparency = 1, Text = footerText, TextColor3 = Theme.TextMuted, TextSize = 10, Font = Enum.Font.Gotham, Size = UDim2.new(1, - 40, 0, 14), Position = UDim2.new(0, 20, 1, - 22), TextXAlignment = Enum.TextXAlignment.Center
    }
    )
    local validating = false
    valBtn.MouseEnter:Connect(function()
        if not validating then
            Util.Tween(valBtn, Anim.Fast, {
                BackgroundColor3 = Theme.AccentLight
            }
            )
        end
    end
    ) valBtn.MouseLeave:Connect(function()
        if not validating then
            Util.Tween(valBtn, Anim.Fast, {
                BackgroundColor3 = Theme.Accent
            }
            )
        end
    end
    ) valBtn.MouseButton1Click:Connect(function()
        if validating then
            return
        end
        validating = true
        local key = keyInput.Text:gsub("%s+", "")
        if key == "" then
            statusLabel.Text = "Please enter a key" statusLabel.TextColor3 = Theme.Danger
            validating = false
            return
        end
        valBtn.Text = "Validating..." statusLabel.Text = "Checking key..." statusLabel.TextColor3 = Theme.TextDim
        Util.Tween(valBtn, Anim.Fast, {
            BackgroundColor3 = Theme.AccentDark
        }
        )
        local success, statusMsg = false, ""
        if scriptId ~= "" then
            local ok, api = pcall(function()
                return loadstring(game:HttpGet("https://sdkapi-public.luarmor.net/library.lua")) ()
            end
            )
            if ok and api then
                api.script_id = scriptId
                local ok2, st = pcall(function()
                    return api.check_key(key)
                end
                )
                if ok2 and st then
                    if st.code == "KEY_VALID" then
                        success = true
                        statusMsg = "Key validated!"
                    elseif st.code == "KEY_EXPIRED" then
                        statusMsg = "This key has expired."
                    elseif st.code == "KEY_HWID_LOCKED" then
                        statusMsg = "Key is linked to another device."
                    elseif st.code == "KEY_INCORRECT" then
                        statusMsg = "Invalid key."
                    else
                        statusMsg = st.message
                    end
                else
                    statusMsg = "Connection error"
                end
            else
                statusMsg = "Failed to load key lib"
            end
        else
            success = true
            statusMsg = "Loading..."
        end
        if success then
            statusLabel.Text = statusMsg
            statusLabel.TextColor3 = Theme.Success
            valBtn.Text = "Success" Util.Tween(valBtn, Anim.Fast, {
                BackgroundColor3 = Theme.Success
            }
            ) pcall(function()
                FS.writefile(savedPath, key)
            end
            ) task.wait(0.6) Util.Tween(panel, Anim.Smooth, {
                BackgroundTransparency = 1, Size = UDim2.new(0, pW * 0.92, 0, pH * 0.92)
            }
            ) Util.Tween(bg, Anim.Smooth, {
                BackgroundTransparency = 1
            }
            ) task.wait(0.35) sg:Destroy() self._keyGui = nil
            task.spawn(onSuccess, key)
        else
            statusLabel.Text = statusMsg
            statusLabel.TextColor3 = Theme.Danger
            valBtn.Text = "Validate" Util.Tween(valBtn, Anim.Fast, {
                BackgroundColor3 = Theme.Accent
            }
            )
            local orig = panel.Position
            for _ = 1, 3 do
                panel.Position = orig + UDim2.new(0, 5, 0, 0) task.wait(0.035) panel.Position = orig + UDim2.new(0, - 5, 0, 0) task.wait(0.035)
            end
            panel.Position = orig
            task.spawn(onFail, statusMsg) validating = false
        end
    end
    )
    return sg
end
return Library
]])()
local Completed = false

local function OnKeyValidated(key)
    getgenv().script_key = key
    Completed = true
end

QuailUI:CreateKeySystem({
    Title = "QUAIL UNIVERSAL",
    Subtitle = "Key System | 1 checkpoint, 24h key",
    ScriptId = "a29177a0adbed682fcef60d92cc0f805",
    LootlabsUrl = "https://ads.luarmor.net/get_key?for=Lootlabs-zcYHvGGGJNjj",
    LinkvertiseUrl = "https://ads.luarmor.net/get_key?for=Linkvertise-DWordSJVeXPA",
    WorkInkUrl = "https://ads.luarmor.net/get_key?for=WorkInk-DWfbAmbYEuas",
    DiscordUrl = "https://discord.gg/quail",
    LogoUrl = "https://raw.githubusercontent.com/QuailLover/libs/refs/heads/main/logo.png",
    OnSuccess = function(key)
        OnKeyValidated(key)
    end,
})

while not Completed do
    wait()
end
