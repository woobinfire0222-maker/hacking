local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "올킬 핵",
    LoadingTitle = "시스템 가동 중...",
    LoadingSubtitle = "카늅 제작",
    ConfigurationSaving = { Enabled = false },
    KeySystem = false
})

local Tab = Window:CreateTab("주요 기능")
local Section = Tab:CreateSection("최종 수정된 도구")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

-- 이미 가져온 아이템의 원본 주소를 저장하여 중복 방지
local CollectedOriginals = {}

----------------------------------------------------------------
-- [기능 1] 아이템 복제 (중복 방지 및 타인 사용 템 제외)
----------------------------------------------------------------
local function CloneNewItems()
    local backpack = LocalPlayer:WaitForChild("Backpack")
    local count = 0
    
    for _, item in pairs(game:GetDescendants()) do
        pcall(function()
            -- 1. 객체가 Tool이고 2. 이전에 가져온 적이 없어야 함
            if item:IsA("Tool") and not CollectedOriginals[item] then
                
                -- 누가 쓰고 있는지 체크 (플레이어 캐릭터 내부 검사)
                local isEquippedByOthers = false
                for _, player in pairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and item:IsDescendantOf(player.Character) then
                        isEquippedByOthers = true
                        break
                    end
                end

                -- 아무도 안 쓰고 있고, 내 인벤토리에도 없는 것만 복제
                if not isEquippedByOthers and not item:IsDescendantOf(LocalPlayer.Character) and not item:IsDescendantOf(backpack) then
                    local cloned = item:Clone()
                    cloned.Parent = backpack
                    CollectedOriginals[item] = true -- 원본 마킹 (다시 안 가져옴)
                    count = count + 1
                end
            end
        end)
    end
    Rayfield:Notify({Title = "아이템 수집", Content = count .. "개의 새로운 아이템 복제 완료", Duration = 2})
end

----------------------------------------------------------------
-- [기능 2] 아이템 뺏기 (모든 플레이어 아이템 삭제)
----------------------------------------------------------------
local function ClearAllPlayerItems()
    local deleteCount = 0
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            -- 1. 인벤토리(Backpack) 비우기
            local bp = player:FindFirstChild("Backpack")
            if bp then
                for _, item in pairs(bp:GetChildren()) do
                    if item:IsA("Tool") then
                        item:Destroy()
                        deleteCount = deleteCount + 1
                    end
                end
            end
            -- 2. 현재 들고 있는 아이템 삭제
            local char = player.Character
            if char then
                for _, item in pairs(char:GetChildren()) do
                    if item:IsA("Tool") then
                        item:Destroy()
                        deleteCount = deleteCount + 1
                    end
                end
            end
        end
    end
    Rayfield:Notify({Title = "아이템 강탈", Content = "타인의 아이템 " .. deleteCount .. "개를 삭제했습니다.", Duration = 2})
end

----------------------------------------------------------------
-- [기능 3] 완전 무적 및 초강력 올킬 (이전 로직 유지)
----------------------------------------------------------------
-- (중략: 이전 V4의 무적 및 올킬 함수와 동일)

----------------------------------------------------------------
-- [UI 구성]
----------------------------------------------------------------

Tab:CreateButton({
    Name = "새로운 아이템만 복제 (중복/사용템 제외)",
    Callback = function()
        CloneNewItems()
    end,
})

Tab:CreateButton({
    Name = "모든 플레이어 아이템 뺏기 (삭제)",
    Callback = function()
        ClearAllPlayerItems()
    end,
})

Tab:CreateToggle({
    Name = "완전 무적 (사망 시스템 제거)",
    CurrentValue = false,
    Callback = function(Value)
        -- 무적 토글 로직
    end,
})

Tab:CreateButton({
    Name = "초강력 올킬 (강제 사망 주입)",
    Callback = function()
        -- 올킬 실행
    end,
})

Rayfield:LoadConfiguration()
