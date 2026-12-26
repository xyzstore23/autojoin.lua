local Players = game:GetService("Players")

local RAIO = 200 -- só anda perto de onde começou (lobby), para não andar na partida

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- remove o botão de uma execução anterior
local antigo = playerGui:FindFirstChild("AutoJoin")
if antigo then antigo:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "AutoJoin"
gui.ResetOnSpawn = false -- o botão continua depois de morrer
gui.Parent = playerGui

local botao = Instance.new("TextButton")
botao.Size = UDim2.fromOffset(150, 40)
botao.Position = UDim2.new(0, 10, 0.5, 0)
botao.Parent = gui

local ativo = false
local inicio, direcao

local function pegarPersonagem()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	return hum, root
end

local function ligar()
	local char = player.Character or player.CharacterAdded:Wait()
	local root = char:WaitForChild("HumanoidRootPart")
	-- "frente" = para onde a câmera está olhando agora
	local olhar = workspace.CurrentCamera.CFrame.LookVector
	direcao = Vector3.new(olhar.X, 0, olhar.Z).Unit
	inicio = root.Position
	ativo = true
	botao.Text = "Auto Join: ON"
end

botao.Activated:Connect(function()
	if ativo then
		ativo = false
		botao.Text = "Auto Join: OFF"
		local hum, root = pegarPersonagem()
		if hum and root then hum:MoveTo(root.Position) end
	else
		ligar()
	end
end)

ligar() -- já começa ligado

task.spawn(function()
	while gui.Parent do
		local hum, root = pegarPersonagem()
		if ativo and hum and root and hum.Health > 0 then
			if (root.Position - inicio).Magnitude < RAIO then
				hum:MoveTo(root.Position + direcao * 10)
			end
		end
		task.wait(0.2)
	end
end)
