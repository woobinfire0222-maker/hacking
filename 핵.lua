local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "IWV Hub - Universal All Kill",
    LoadingTitle = "Initializing Systems...",
    LoadingSubtitle = "by songminseo123",
    ConfigurationSaving = {
        Enabled = false,
        FolderName = "IWV_Hub"
    },
    KeySystem = false
})

local Tab = Window:CreateTab("Main Exploits")
local Section = Tab:CreateSection("Universal Offensive Tools")

-- 전역 변수 및 서비스
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

----------------------------------------------------------------
-- [핵심 로직] 엔진별 공격 함수 통합
----------------------------------------------------------------

local function ExecuteAllKill()
    -- 1. ACS Engine 체크 (대부분의 부대 게임)
    local acsEvent = ReplicatedStorage:FindFirstChild("ACS_Engine") and ReplicatedStorage.ACS_Engine:FindFirstChild("Events") and ReplicatedStorage.ACS_Engine.Events:FindFirstChild("AcessId")
    if acsEvent then
        local key = acsEvent:InvokeServer(LocalPlayer.UserId) .. "-" .. tostring(LocalPlayer.UserId)
        local gun = game:FindFirstChild("ACS_Settings", true)
        if gun and gun.Parent then
            local module = require(gun.Parent:FindFirstChild("ACS_Settings"))
            for _, plr in pairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") then
                    acsEvent:InvokeServer(gun.Parent, plr.Character.Humanoid, 100, 1, module, { minDamageMod=500, DamageMod=500 }, nil, nil, key)
                end
            end
        end
    end

    -- 2. Carbon Engine (CE) 체크
    local ceEvent = ReplicatedStorage:FindFirstChild("CarbonResource") and ReplicatedStorage.CarbonResource:FindFirstChild("Events") and ReplicatedStorage.CarbonResource.Events:FindFirstChild("DamageEvent")
    if ceEvent then
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") then
                ceEvent:FireServer(plr.Character.Humanoid, 999999, "Torso", {'nil','Auth','nil','nil'})
            end
        end
    end

    -- 3. Prison Life 및 일반 근접 공격 체크
    local meleeEvent = ReplicatedStorage:FindFirstChild("meleeEvent")
    if meleeEvent then
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("Humanoid") then
                meleeEvent:FireServer(plr)
            end
        end
    end

    -- 4. 일반 도구(Sword) 히트박스 확장 (범용)
    local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
    if tool and tool:FindFirstChild("Handle") then
        tool.Handle.Size = Vector3.new(60, 60, 60)
        tool.Handle.CanCollide = false
    end
end

----------------------------------------------------------------
-- [UI 구성]
----------------------------------------------------------------

Tab:CreateButton({
    Name = "Instant All Kill (Auto-Detect Engine)",
    Callback = function()
        ExecuteAllKill()
        Rayfield:Notify({
            Title = "Execution Complete",
            Content = "All detected kill methods have been fired.",
            Duration = 3,
            Image = 4483362458,
        })
    end,
})

local LoopKill = false
Tab:CreateToggle({
    Name = "Loop All Kill",
    CurrentValue = false,
    Flag = "LoopKill",
    Callback = function(Value)
        LoopKill = Value
        task.spawn(function()
            while LoopKill do
                ExecuteAllKill()
                task.wait(0.5) -- 서버 부하 및 킥 방지를 위한 딜레이
            end
        end)
    end,
})

Tab:CreateSection("Support Functions")

Tab:CreateButton({
    Name = "Bring All Tools (Specific Games)",
    Callback = function()
        for _, v in pairs(game:GetDescendants()) do
            if v:IsA("Tool") and v.Parent:IsA("Workspace") then
                v.Handle.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame
            end
        end
    end,
})

Rayfield:LoadConfiguration()