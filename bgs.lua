local success, Rayfield = pcall(function()
    return loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
end)

if not success or not Rayfield then
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Krizhi Hub Error",
        Text = "Rayfield UI failed to load. Check your executor's httpget support.",
        Duration = 5
    })
    return
end

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local Window = Rayfield:CreateWindow({
    Name = "Krizhi Hub V1.2",
    LoadingTitle = "Krizhi Hub Loading...",
    LoadingSubtitle = "Bubble Gum Simulator | By Krizhi",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "KrizhiHub",
        FileName = "KrizhiHub_Config_V2"
    },
    Discord = {
        Enabled = false,
        Invite = "noinvite",
        RememberJoins = true
    },
    KeySystem = false,
})

-- TAB 1: MAIN
local TabMain = Window:CreateTab("Main", "home")

TabMain:CreateToggle({
    Name = "Auto Bubbles",
    CurrentValue = false,
    Flag = "AutoBubbles",
    Callback = function(bool)
        getgenv().autobubbles = bool 
        task.spawn(function()
            while getgenv().autobubbles do
                pcall(function()
                    game:GetService("ReplicatedStorage").NetworkRemoteEvent:FireServer("BlowBubble")
                end)
                task.wait()
            end
        end)
    end,
})

TabMain:CreateToggle({
    Name = "Auto Sell",
    CurrentValue = false,
    Flag = "AutoSell",
    Callback = function(bool)
        if bool then
            Rayfield:Notify({
                Title = "Krizhi Hub",
                Content = "You must be near the sell area!",
                Duration = 3,
                Image = 4483362458,
            })
        end
        getgenv().autosell = bool 
        task.spawn(function()
            while getgenv().autosell do
                pcall(function()
                    game:GetService("ReplicatedStorage").NetworkRemoteEvent:FireServer("SellBubble", "Sell")
                end)
                task.wait()
            end
        end)
    end,
})

TabMain:CreateButton({
    Name = "Stats Counter",
    Callback = function()
        pcall(function()
            local mobileStats = LocalPlayer.PlayerGui:WaitForChild("ScreenGui"):WaitForChild("MobileStats")
            mobileStats.Visible = true
            Rayfield:Notify({ Title = "Krizhi Hub", Content = "Stats Counter enabled!", Duration = 3 })
        end)
    end,
})

-- TAB 2: EVENTS
local TabEvents = Window:CreateTab("Events", "zap")

TabEvents:CreateToggle({
    Name = "Toggle Events (Speed & Luck)",
    CurrentValue = false,
    Flag = "ToggleEvents",
    Callback = function(bool)
        getgenv().eventscool = bool 
        task.spawn(function()
            while getgenv().eventscool do
                pcall(function()
                    local modules = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
                    if modules then modules = modules:FindFirstChild("Modules") end
                    if modules then
                        local speedMod = modules:FindFirstChild("Is2xSpeedEnabled")
                        if speedMod and speedMod:FindFirstChild("Enabled") then
                            speedMod.Enabled.Value = true
                        end
                        local luckMod = modules:FindFirstChild("Is2xLuckEnabled")
                        if luckMod then
                            luckMod.Value = true
                        end
                    end
                end)
                task.wait(1)
            end
        end)
    end,
})

-- TAB 3: EGGS
local TabEggs = Window:CreateTab("Eggs", "box")

TabEggs:CreateInput({
    Name = "Egg Name",
    PlaceholderText = "e.g. Wispful Egg",
    RemoveTextAfterFocusLost = false,
    Flag = "SelectedEggInputFlag",
    Callback = function(Text)
        getgenv().SelectedEggInput = Text
    end,
})

local function getResolvedEggName()
    local userInput = tostring(getgenv().SelectedEggInput or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if userInput == "" then return "" end
    
    local eggsFolder = game:GetService("Workspace"):FindFirstChild("Eggs")
    if eggsFolder then
        for _, egg in ipairs(eggsFolder:GetChildren()) do
            if egg.Name:lower() == userInput:lower() then return egg.Name end
        end
        for _, egg in ipairs(eggsFolder:GetChildren()) do
            if egg.Name:lower():find(userInput:lower(), 1, true) then return egg.Name end
        end
    end
    return userInput
end

TabEggs:CreateToggle({
    Name = "Open Selected Egg (Fast)",
    CurrentValue = false,
    Flag = "SingleEgg",
    Callback = function(bool)
        getgenv().singleegg = bool 
        task.spawn(function()
            while getgenv().singleegg do
                pcall(function()
                    local exactName = getResolvedEggName()
                    if exactName ~= "" then
                        local args = {
                            [1] = "PurchaseEgg",
                            [2] = exactName,
                        }
                        game:GetService("ReplicatedStorage").NetworkRemoteEvent:FireServer(unpack(args))
                    end
                end)
                task.wait()
            end
        end)
    end,
})

TabEggs:CreateToggle({
    Name = "Triple Open Selected Egg (Fast)",
    CurrentValue = false,
    Flag = "TripleEgg",
    Callback = function(bool)
        getgenv().tripleeggs = bool 
        task.spawn(function()
            while getgenv().tripleeggs do
                pcall(function()
                    local exactName = getResolvedEggName()
                    if exactName ~= "" then
                        local args = {
                            [1] = "PurchaseEgg",
                            [2] = exactName,
                            [3] = true
                        }
                        game:GetService("ReplicatedStorage").NetworkRemoteEvent:FireServer(unpack(args))
                    end
                end)
                task.wait()
            end
        end)
    end,
})

TabEggs:CreateSection("Auto-Delete Settings")

TabEggs:CreateInput({
    Name = "Pet Name for Auto-Delete",
    PlaceholderText = "e.g. Dominus Formidulosus",
    RemoveTextAfterFocusLost = false,
    Flag = "AutoDeletePetInputFlag",
    Callback = function(Text)
        getgenv().AutoDeletePetInput = Text
    end,
})

TabEggs:CreateToggle({
    Name = "Enable Auto-Delete for Target Pet",
    CurrentValue = false,
    Flag = "AutoDeleteToggle",
    Callback = function(bool)
        getgenv().autodeleteactive = bool
        task.spawn(function()
            while getgenv().autodeleteactive do
                pcall(function()
                    local petTarget = tostring(getgenv().AutoDeletePetInput or ""):gsub("^%s+", ""):gsub("%s+$", "")
                    if petTarget ~= "" then
                        game:GetService("ReplicatedStorage").NetworkRemoteEvent:FireServer("AutoDelete", petTarget, true)
                    end
                end)
                task.wait(1)
            end
        end)
    end,
})

TabEggs:CreateButton({
    Name = "Remove Egg Animation",
    Callback = function()
        pcall(function()
            local assetsFolder = game:GetService("ReplicatedStorage"):FindFirstChild("Assets")
            if assetsFolder then
                local eggsFolder = assetsFolder:FindFirstChild("Eggs")
                if eggsFolder then eggsFolder:Destroy() end
            end
            Rayfield:Notify({ Title = "Krizhi Hub", Content = "Egg animations removed!", Duration = 3 })
        end)
    end,
})

-- TAB 4: CRATES
local TabCrates = Window:CreateTab("Crates", "archive")

TabCrates:CreateInput({
    Name = "Crate Name",
    PlaceholderText = "e.g. Demon Crate",
    RemoveTextAfterFocusLost = false,
    Flag = "SelectedCrateInputFlag",
    Callback = function(Text)
        getgenv().SelectedCrateInput = Text
    end,
})

local function getResolvedCrateName()
    local userInput = tostring(getgenv().SelectedCrateInput or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if userInput == "" then return "" end
    
    local cratesFolder = game:GetService("Workspace"):FindFirstChild("Crates") or game:GetService("Workspace"):FindFirstChild("Eggs")
    if cratesFolder then
        for _, crate in ipairs(cratesFolder:GetChildren()) do
            if crate.Name:lower() == userInput:lower() then return crate.Name end
        end
        for _, crate in ipairs(cratesFolder:GetChildren()) do
            if crate.Name:lower():find(userInput:lower(), 1, true) then return crate.Name end
        end
    end
    return userInput
end

TabCrates:CreateToggle({
    Name = "Open Selected Crate (Fast)",
    CurrentValue = false,
    Flag = "SingleCrate",
    Callback = function(bool)
        getgenv().singlecrate = bool 
        task.spawn(function()
            while getgenv().singlecrate do
                pcall(function()
                    local exactName = getResolvedCrateName()
                    if exactName ~= "" then
                        local args = {
                            [1] = "PurchaseEgg",
                            [2] = exactName,
                        }
                        game:GetService("ReplicatedStorage").NetworkRemoteEvent:FireServer(unpack(args))
                    end
                end)
                task.wait()
            end
        end)
    end,
})

TabCrates:CreateToggle({
    Name = "Triple Open Selected Crate (Fast)",
    CurrentValue = false,
    Flag = "TripleCrate",
    Callback = function(bool)
        getgenv().triplecrates = bool 
        task.spawn(function()
            while getgenv().triplecrates do
                pcall(function()
                    local exactName = getResolvedCrateName()
                    if exactName ~= "" then
                        local args = {
                            [1] = "PurchaseEgg",
                            [2] = exactName,
                            [3] = true
                        }
                        game:GetService("ReplicatedStorage").NetworkRemoteEvent:FireServer(unpack(args))
                    end
                end)
                task.wait()
            end
        end)
    end,
})

TabCrates:CreateSection("Auto-Delete Settings")

TabCrates:CreateInput({
    Name = "Item Name for Auto-Delete",
    PlaceholderText = "e.g. Crate Pet Name",
    RemoveTextAfterFocusLost = false,
    Flag = "AutoDeleteCrateInputFlag",
    Callback = function(Text)
        getgenv().AutoDeleteCrateInput = Text
    end,
})

TabCrates:CreateToggle({
    Name = "Enable Auto-Delete for Target Crate Item",
    CurrentValue = false,
    Flag = "AutoDeleteCrateToggle",
    Callback = function(bool)
        getgenv().autodeletecrateactive = bool
        task.spawn(function()
            while getgenv().autodeletecrateactive do
                pcall(function()
                    local itemTarget = tostring(getgenv().AutoDeleteCrateInput or ""):gsub("^%s+", ""):gsub("%s+$", "")
                    if itemTarget ~= "" then
                        game:GetService("ReplicatedStorage").NetworkRemoteEvent:FireServer("AutoDelete", itemTarget, true)
                    end
                end)
                task.wait(1)
            end
        end)
    end,
})

-- TAB 5: EXTRAS!
local TabExtras = Window:CreateTab("Extras!", "star")

TabExtras:CreateButton({
    Name = "Open Stats",
    Callback = function()
        pcall(function()
            local leaderstats = LocalPlayer:FindFirstChild("leaderstats")
            local bubblingStat = leaderstats and (leaderstats:FindFirstChild("Bubbles") or leaderstats:FindFirstChild("Bubbling"))
            local eggsStat = leaderstats and (leaderstats:FindFirstChild("Eggs") or leaderstats:FindFirstChild("EggsOpened"))
            
            local textContent = "Session Stats:\n"
            if bubblingStat then
                textContent = textContent .. "Bubbles: " .. tostring(bubblingStat.Value) .. "\n"
            else
                textContent = textContent .. "Bubbles: Stat not found\n"
            end
            
            if eggsStat then
                textContent = textContent .. "Eggs Opened: " .. tostring(eggsStat.Value)
            else
                textContent = textContent .. "Eggs Opened: Stat not found"
            end
            
            Rayfield:Notify({
                Title = "Player Stats",
                Content = textContent,
                Duration = 6,
                Image = 4483362458,
            })
        end)
    end,
})

Rayfield:LoadConfiguration()
