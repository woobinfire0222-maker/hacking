local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "올킬 핵",
    LoadingTitle = "강력한 시스템 가동 중...",
    LoadingSubtitle = "카늅 제작",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false
})

local Tab = Window:CreateTab("주요 기능")
local Section = Tab:CreateSection("강력한 도구 (최종)")

-- 서비스 및 플레이어 정의
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

----------------------------------------------------------------
-- [기능 1] 모든 아이템 복제 획득 (복사 방식)
----------------------------------------------------------------
local function CloneAllItems()
    local backpack = LocalPlayer:WaitForChild("Backpack")
    local count = 0
    
    local allObjects = game:GetDescendants()
    
    for _, item in pairs(allObjects) do
        pcall(function()
            if item:IsA("Tool") and not item:IsDescendantOf(LocalPlayer.Character) and not item:IsDescendantOf(backpack) then
                local clonedItem = item:Clone()
                clonedItem.Parent = backpack
                count = count + 1
            end
        end)
    end

    Rayfield:Notify({
        Title = "아이템 복제 완료",
        Content = count .. "개의 아이템을 복사했습니다!",
        Duration = 3
    })
end

----------------------------------------------------------------
-- [기능 2] 무적 모드 (God Mode)
----------------------------------------------------------------
local GodModeEnabled = false
local GodModeConnection

local function ToggleGodMode(Value)
    GodModeEnabled = Value
    
    if GodModeEnabled then
        -- 무적 로직 시작 (매 프레임마다 체크)
        GodModeConnection = RunService.Heartbeat:Connect(function()
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            
            if hum then
                -- 1. 체력을 최대치로 고정
                hum.Health = hum.MaxHealth
                -- 2. 사망 상태 전이 방지
                hum:SetStateEnabled(Enum.HumanoidStateType.Dead, false)
                -- 3. 특정 게임용 낙사/데미지 상태 무효화
                if hum.Health < hum.MaxHealth then
                    hum.Health = hum.MaxHealth
                end
            end
        end)
        Rayfield:Notify({Title = "무적 활성화", Content = "이제 데미지를 입지 않습니다.", Duration = 2})
    else
        -- 무적 로직 해제
        if GodModeConnection then
            GodModeConnection:Disconnect()
        end
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:SetStateEnabled(Enum.HumanoidStateType.Dead, true)
        end
        Rayfield:Notify({Title = "무적 비활성화", Content = "무적 모드가 꺼졌습니다.", Duration = 2})
    end
end

----------------------------------------------------------------
-- [기능 3] 초강력 올킬 (체력 강제 0 시도)
----------------------------------------------------------------
local function UltimateKill()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            local root = player.Character:FindFirstChild("HumanoidRootPart")

            if hum and hum.Health > 0 then
                pcall(function()
                    hum.Health = 0
                    hum:TakeDamage(math.huge) 
                end)

                local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                if tool and tool:FindFirstChild("Handle") then
                    tool.Handle.Size = Vector3.new(100, 100, 100)
                    for _, part in pairs(player.Character:GetChildren()) do
                        if part:IsA("BasePart") then
                            firetouchinterest(part, tool.Handle, 0)
                            firetouchinterest(part, tool.Handle, 1)
                        end
                    end
                end
                
                for _, remote in pairs(game:GetDescendants()) do
                    if remote:IsA("RemoteEvent") and (
                        remote.Name:lower():find("damage") or 
                        remote.Name:lower():find("hit") or 
                        remote.Name:lower():find("kill")
                    ) then
                        remote:FireServer(hum, math.huge, root)
                    end
                end
            end
        end
    end
end

----------------------------------------------------------------
-- [UI 구성]
----------------------------------------------------------------

Tab:CreateToggle({
    Name = "무적 모드 (God Mode)",
    CurrentValue = false,
    Flag = "GodMode",
    Callback = function(Value)
        ToggleGodMode(Value)
    end,
})

Tab:CreateButton({
    Name = "모든 아이템 복사 (사라짐 방지)",
    Callback = function()
        CloneAllItems()
    end,
})

Tab:CreateButton({
    Name = "모든 플레이어 즉시 처치",
    Callback = function()
        UltimateKill()
    end,
})

local LoopActive = false
Tab:CreateToggle({
    Name = "자동 처치 루프",
    CurrentValue = false,
    Flag = "LoopKill",
    Callback = function(Value)
        LoopActive = Value
        task.spawn(function()
            while LoopActive do
                UltimateKill()
                task.wait(0.2)
            end
        end)
    end,
})

Rayfield:LoadConfiguration()
