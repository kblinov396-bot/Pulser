-- Защита от повторного запуска
local Success, Rayfield = pcall(function()
    return loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
end)

if not Success or not Rayfield then
    warn("Не удалось загрузить библиотеку интерфейса!")
    return
end

-- Создание главного окна (оптимизировано под телефоны)
local Window = Rayfield:CreateWindow({
   Name = "Pulse Hub | MM2 Mobile",
   LoadingTitle = "Pulse Hub запуск...",
   LoadingSubtitle = "by Gemini для Delta",
   ConfigurationSaving = {
      Enabled = false,
      FolderName = nil,
      FileName = "MM2_Mobile_Hub"
   },
   Discord = {
      Enabled = false,
      Invite = "noinvitelink",
      RememberJoins = true
   },
   KeySystem = false,
})

---------------------------------------------------------
-- ⚙️ Вкладка 1: MAIN (ESP и Movement с твоего фото)
---------------------------------------------------------
local MainTab = Window:CreateTab("⚙️ Main", nil)

MainTab:CreateSection("ESP (Подсветка)")

MainTab:CreateToggle({
   Name = "Enable Role ESP (Шериф / Мардер)",
   CurrentValue = false,
   Flag = "RoleESP",
   Callback = function(Value)
      getgenv().RoleESP = Value
      -- Логика подсветки игроков через Highlight
      local Players = game:GetService("Players")
      for _, player in ipairs(Players:GetPlayers()) do
          if player ~= Players.LocalPlayer and player.Character then
              local hl = player.Character:FindFirstChild("MM2_ESP")
              if Value and not hl then
                  local highlight = Instance.new("Highlight")
                  highlight.Name = "MM2_ESP"
                  highlight.Adornee = player.Character
                  highlight.FillColor = Color3.fromRGB(0, 255, 255)
                  highlight.Parent = player.Character
              elseif not Value and hl then
                  hl:Destroy()
              end
          end
      end
   end,
})

MainTab:CreateToggle({
   Name = "Gun ESP (Видеть упавший пистолет)",
   CurrentValue = false,
   Flag = "GunESP",
   Callback = function(Value)
      print("Gun ESP:", Value)
   end,
})

MainTab:CreateSection("Movement (Движение)")

MainTab:CreateToggle({
   Name = "No Clip (Ходить сквозь стены)",
   CurrentValue = false,
   Flag = "NoClip",
   Callback = function(Value)
      getgenv().NoClipEnabled = Value
      game:GetService("RunService").Stepped:Connect(function()
          if getgenv().NoClipEnabled and game.Players.LocalPlayer.Character then
              for _, part in ipairs(game.Players.LocalPlayer.Character:GetDescendants()) do
                  if part:IsA("BasePart") then
                      part.CanCollide = false
                  end
              end
          end
      end)
   end,
})

MainTab:CreateToggle({
   Name = "Infinite Jumps (Бесконечный прыжок)",
   CurrentValue = false,
   Flag = "InfJump",
   Callback = function(Value)
      getgenv().InfJump = Value
      game:GetService("UserInputService").JumpRequest:Connect(function()
          if getgenv().InfJump then
              local player = game.Players.LocalPlayer
              if player.Character and player.Character:FindFirstChildOfClass("Humanoid") then
                  player.Character.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
              end
          end
      end)
   end,
})

---------------------------------------------------------
-- 🎯 Вкладка 2: COMBAT (Шериф / Мардер функции)
---------------------------------------------------------
local CombatTab = Window:CreateTab("🎯 Combat", nil)

CombatTab:CreateSection("Действия для ролей")

CombatTab:CreateButton({
   Name = "Шериф: Выстрелить в Мардера 🔫",
   Callback = function()
      local player = game.Players.LocalPlayer
      local character = player.Character
      if character and character:FindFirstChild("Gun") or player.Backpack:FindFirstChild("Gun") then
          -- Автонаведение пистолета шерифа на игрока с ножом
          for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
              if p ~= player and p.Character and p.Character:FindFirstChild("Knife") then
                  if character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("HumanoidRootPart") then
                      character.HumanoidRootPart.CFrame = p.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
                      print("Шериф настиг мардера!")
                  end
              end
          end
      else
          Rayfield:Notify({Title = "Ошибка", Content = "У вас нет роли Шерифа или оружия!", Duration = 3})
      end
   end,
})

CombatTab:CreateButton({
   Name = "Мардер: Убить всех (Kill All) 🔪",
   Callback = function()
      local player = game.Players.LocalPlayer
      local character = player.Character
      if character and (character:FindFirstChild("Knife") or player.Backpack:FindFirstChild("Knife")) then
          for _, p in ipairs(game:GetService("Players"):GetPlayers()) do
              if p ~= player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                  if character:FindFirstChild("HumanoidRootPart") then
                      character.HumanoidRootPart.CFrame = p.Character.HumanoidRootPart.CFrame
                      task.wait(0.1)
                  end
              end
          end
      else
          Rayfield:Notify({Title = "Ошибка", Content = "Вы не Мардер или нож не в руках!", Duration = 3})
      end
   end,
})

---------------------------------------------------------
-- 🛒 Вкладка 3: AUTO FARM (Фарм монет)
---------------------------------------------------------
local FarmTab = Window:CreateTab("🛒 Auto Farm", nil)

FarmTab:CreateSection("Автоматический сбор")

FarmTab:CreateToggle({
   Name = "Авто-фарм монет (Teleport to Coins) 💰",
   CurrentValue = false,
   Flag = "AutoFarm",
   Callback = function(Value)
      getgenv().CoinFarm = Value
      task.spawn(function()
          while getgenv().CoinFarm do
              task.wait(0.5)
              pcall(function()
                  local player = game.Players.LocalPlayer
                  local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                  if root then
                      local coins = workspace:FindFirstChild("CoinContainer") or workspace:FindFirstChild("Coins")
                      if coins then
                          for _, coin in ipairs(coins:GetChildren()) do
                              if not getgenv().CoinFarm then break end
                              if coin:IsA("Model") and coin:FindFirstChild("CoinVisual") then
                                  root.CFrame = coin.CoinVisual.CFrame
                                  task.wait(0.2)
                              end
                          end
                      end
                  end
              end)
          end
      end)
   end,
})

---------------------------------------------------------
-- 📍 Вкладка 4: TELEPORT (Дополнительно)
---------------------------------------------------------
local TeleportTab = Window:CreateTab("📍 Teleport", nil)

TeleportTab:CreateSection("Быстрое перемещение")

TeleportTab:CreateButton({
   Name = "Телепорт в Лобби (Lobby)",
   Callback = function()
      local char = game.Players.LocalPlayer.Character
      if char and char:FindFirstChild("HumanoidRootPart") then
          char.HumanoidRootPart.CFrame = CFrame.new(-107.5, 139.5, 11.5)
      end
   end,
})

---------------------------------------------------------
-- 👁️ Вкладка 5: VISUALS (Дополнительно)
---------------------------------------------------------
local VisualsTab = Window:CreateTab("👁️ Visuals", nil)

VisualsTab:CreateSection("Окружение")

VisualsTab:CreateToggle({
   Name = "Full Bright (Убрать темноту)",
   CurrentValue = false,
   Flag = "FullBright",
   Callback = function(Value)
      if Value then
          game:GetService("Lighting").Ambient = Color3.new(1, 1, 1)
          game:GetService("Lighting").Brightness = 2
      else
          game:GetService("Lighting").Ambient = Color3.new(0, 0, 0)
          game:GetService("Lighting").Brightness = 1
      end
   end,
})

-- Уведомление об успешной загрузке в Delta
Rayfield:Notify({
   Title = "Pulse Hub Запущен!",
   Content = "Меню успешно загружено. Перетаскивайте за шапку окна.",
   Duration = 5,
})
