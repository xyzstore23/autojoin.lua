local Players = game:GetService("Players")

local DISTANCIA = 40 -- plano B: só é usado se o aviso de "não pronto" não for encontrado

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- remove o botão de uma execução anterior
local antigo = playerGui:FindFirstChild("AutoJoin")
if antigo then antigo:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AutoJoin"
gui.ResetOnSpawn = false -- continua depois de morrer
gui.Parent = playerGui

local ativo = true -- já começa ligado

local botao = Instance.new("TextButton")
botao.Size = UDim2.fromOffset(150, 40)
botao.Position = UDim2.new(0, 10, 0.5, 0)
botao.BackgroundColor3 = Color3.fromRGB(220, 30, 30) -- vermelho
botao.TextColor3 = Color3.new(1, 1, 1)
botao.Text = "Auto Join: ON"
botao.Parent = gui

botao.Activated:Connect(function()
	ativo = not ativo
	botao.Text = ativo and "Auto Join: ON" or "Auto Join: OFF"
end)

-- "frente" = para onde a câmera olha na hora de executar
local olhar = workspace.CurrentCamera.CFrame.LookVector
local direcao = Vector3.new(olhar.X, 0, olhar.Z).Unit

local function visivel(obj)
	while obj and obj ~= playerGui do
		if obj:IsA("GuiObject") and not obj.Visible then return false end
		if obj:IsA("LayerCollector") and not obj.Enabled then return false end
		obj = obj.Parent
	end
	return true
end

-- procura na tela o aviso "não está pronto" / "not ready"
local function naoPronto()
	for _, obj in ipairs(playerGui:GetDescendants()) do
		if obj:IsA("TextLabel") or obj:IsA("TextButton") then
			local t = string.lower(obj.Text)
			local pronto = string.find(t, "ready") or string.find(t, "pronto")
			local nega = string.find(t, "not") or string.find(t, "nao") or string.find(t, "n\195[\131\163]o")
			if pronto and nega and obj.TextTransparency < 1 and visivel(obj) then
				return true
			end
		end
	end
	return false
end

task.spawn(function()
	local achouAviso = false
	local andando = false
	local inicio

	while gui.Parent do
		local char = player.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")

		if hum and root and hum.Health > 0 then
			inicio = inicio or root.Position
			local fora = naoPronto()
			achouAviso = achouAviso or fora

			local andar = false
			if ativo then
				if achouAviso then
					andar = fora -- anda enquanto não estiver pronto
				else
					andar = (root.Position - inicio).Magnitude < DISTANCIA
				end
			end

			if andar then
				hum:MoveTo(root.Position + direcao * 6)
			elseif andando then
				hum:MoveTo(root.Position) -- para na hora
			end
			andando = andar
		end
		task.wait(0.2)
	end
end)
