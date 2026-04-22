local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "올킬 핵",
    LoadingTitle = "시스템 가동 중...",
    LoadingSubtitle = "카늅 제작",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false
})

local Tab = Window:CreateTab("주요 기능")
local Section = Tab:CreateSection("강력한 도구")

-- 서비스 및 플레이어 정의
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

----------------------------------------------------------------
-- [기능 1] 탐색기 전체 아이템 강제 획득 (Deep Search)
----------------------------------------------------------------
local function GetAllItemsInGame()
    local backpack = LocalPlayer:WaitForChild("Backpack")
    local count = 0
    
    -- 탐색기 내의 모든 객체를 샅샅이 탐색 (pcall로 오류 방지)
    local allObjects = game:GetDescendants()
    
    for _, item in pairs(allObjects) do
        pcall(function()
            -- 객체가 도구(Tool)이고 현재 내가 소유하지 않은 경우만 가져옴
            if item:IsA("Tool") and not item:IsDescendantOf(LocalPlayer.Character) and not item:IsDescendantOf(backpack) then
                item.Parent = backpack
                count = count + 1
            end
        end)
    end

    Rayfield:Notify({
        Title = "아이템 획득",
        Content = count .. "개의 아이템을 성공적으로 수집했습니다!",
        Duration = 3,
        Image = 4483362458,
    })
end

----------------------------------------------------------------
-- [기능 2] 범용 올킬 (히트박스 확장 및 리모트 스팸)
----------------------------------------------------------------
local function UniversalKill()
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local head = player.Character:FindFirstChild("Head")
            local hum = player.Character:FindFirstChildOfClass("Humanoid")

            if head and hum and hum.Health > 0 then
                -- 1. 히트박스 확장 및 터치 판정 (도구 장착 시 효과 극대화)
                local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                if tool and tool:FindFirstChild("Handle") then
                    tool.Handle.Size = Vector3.new(60, 60, 60)
                    tool.Handle.CanCollide = false
                    
                    -- 도구가 상대방 머리에 닿은 것으로 강제 신호 보냄
                    firetouchinterest(head, tool.Handle, 0)
                    firetouchinterest(head, tool.Handle, 1)
                end
                
                -- 2. 게임 내 살상 관련 리모트 이벤트 자동 탐색 및 실행
                for _, remote in pairs(game:GetDescendants()) do
                    if remote:IsA("RemoteEvent") and (remote.Name:lower():find("damage") or remote.Name:lower():find("hit")) then
                        remote:FireServer(hum, 100)
                    end
                end
            end
        end
    end
end

----------------------------------------------------------------
-- [UI 구성 - 한국어 최적화]
----------------------------------------------------------------

-- 모든 아이템 얻기 버튼
Tab:CreateButton({
    Name = "모든 아이템 얻기 (전체 탐색기 탐색)",
    Callback = function()
        GetAllItemsInGame()
    end,
})

-- 즉시 처치 버튼
Tab:CreateButton({
    Name = "모든 플레이어 즉시 처치 (올킬)",
    Callback = function()
        UniversalKill()
        Rayfield:Notify({
            Title = "처치 완료",
            Content = "현재 서버 내 모든 대상을 공격했습니다.",
            Duration = 2
        })
    end,
})

-- 무한 처치 토글
local LoopActive = false
Tab:CreateToggle({
    Name = "자동 처치 무한 반복",
    CurrentValue = false,
    Flag = "LoopKill",
    Callback = function(Value)
        LoopActive = Value
        task.spawn(function()
            while LoopActive do
                UniversalKill()
                task.wait(0.5) -- 서버 안정성을 위한 딜레이
            end
        end)
    end,
})

Rayfield:LoadConfiguration()
