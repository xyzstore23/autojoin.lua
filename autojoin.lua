local Players = game:GetService("Players")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local ativo = false
local sessao = 0
local botao

-- remove o botão de uma execução anterior
local antigo = playerGui:FindFirstChild("AutoJoin")
if antigo then antigo:Destroy() end

local function parar()
	ativo = false
	sessao = sessao + 1
	botao.Text = "Auto Join: OFF"
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if hum and root then
		hum:MoveTo(root.Position)
	end
end

local function iniciar()
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not (hum and root) then return end

	ativo = true
	sessao = sessao + 1
	local minhaSessao = sessao
	botao.Text = "Auto Join: ON"

	-- anda na direção em que o personagem está virado
	local olhar = root.CFrame.LookVector
	local direcao = Vector3.new(olhar.X, 0, olhar.Z).Unit
	local ultimaPos = root.Position

	task.spawn(function()
		while sessao == minhaSessao and player.Character == char and hum.Health > 0 do
			-- salto grande de posição = teleportou para a partida
			if (root.Position - ultimaPos).Magnitude > 30 then break end
			ultimaPos = root.Position
			hum:MoveTo(root.Position + direcao * 10)
			task.wait(0.2)
		end
		if sessao == minhaSessao then parar() end
	end)
end

local gui = Instance.new("ScreenGui")
gui.Name = "AutoJoin"
gui.ResetOnSpawn = false
gui.Parent = playerGui

botao = Instance.new("TextButton")
botao.Size = UDim2.fromOffset(150, 40)
botao.Position = UDim2.new(0, 10, 0.5, 0)
botao.Text = "Auto Join: OFF"
botao.Parent = gui

botao.Activated:Connect(function()
	if ativo then parar() else iniciar() end
end)
