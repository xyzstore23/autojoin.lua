local Players = game:GetService("Players")

local RAIO = 100 -- só anda se estiver até essa distância do ponto salvo

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local ativo = false
local alvo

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
botao.Text = "Auto Join: OFF"
botao.Parent = gui

local function pegarPersonagem()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	return hum, root
end

botao.Activated:Connect(function()
	local hum, root = pegarPersonagem()
	if not ativo then
		if not root then return end
		alvo = root.Position -- salva o ponto da área de entrada
		ativo = true
	else
		ativo = false
		if hum and root then hum:MoveTo(root.Position) end
	end
	botao.Text = ativo and "Auto Join: ON" or "Auto Join: OFF"
end)

task.spawn(function()
	while gui.Parent do
		local hum, root = pegarPersonagem()
		if ativo and hum and root and hum.Health > 0 then
			local distancia = (alvo - root.Position).Magnitude
			if distancia > 3 and distancia < RAIO then
				hum:MoveTo(alvo)
			end
		end
		task.wait(0.2)
	end
end)
