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

-- LINHA NO CHÃO: o boneco sempre volta para cima dela e anda reto
local HttpService = game:GetService("HttpService")
local ARQUIVO = "autojoin_linha.json" -- guarda a marcação para a próxima vez
local origem, direcao, linha

local function frenteDaCamera()
	local olhar = workspace.CurrentCamera.CFrame.LookVector
	return Vector3.new(olhar.X, 0, olhar.Z).Unit
end

local function desenharLinha()
	if linha then linha:Destroy() end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { player.Character }
	local chao = workspace:Raycast(origem, Vector3.new(0, -20, 0), params)
	local y = chao and chao.Position.Y or (origem.Y - 3)

	linha = Instance.new("Part") -- só você enxerga
	linha.Name = "LinhaAutoJoin"
	linha.Anchored = true
	linha.CanCollide = false
	linha.CanTouch = false
	linha.CanQuery = false
	linha.Material = Enum.Material.Neon
	linha.Color = Color3.fromRGB(220, 30, 30)
	linha.Size = Vector3.new(0.6, 0.1, 60)
	local comeco = Vector3.new(origem.X, y + 0.1, origem.Z)
	linha.CFrame = CFrame.lookAt(comeco + direcao * 25, comeco + direcao * 60)
	linha.Parent = workspace
end

local function marcar(salvar)
	local char = player.Character or player.CharacterAdded:Wait()
	local root = char:WaitForChild("HumanoidRootPart")
	origem = root.Position
	direcao = frenteDaCamera()
	desenharLinha()
	if salvar and writefile then
		pcall(writefile, ARQUIVO, HttpService:JSONEncode({ origem.X, origem.Y, origem.Z, direcao.X, direcao.Z }))
	end
end

local function carregar()
	if not (readfile and isfile) then return false end
	local ok, d = pcall(function()
		return isfile(ARQUIVO) and HttpService:JSONDecode(readfile(ARQUIVO))
	end)
	if not ok or not d then return false end
	origem = Vector3.new(d[1], d[2], d[3])
	direcao = Vector3.new(d[4], 0, d[5]).Unit
	desenharLinha()
	return true
end

if not carregar() then marcar(false) end

local botaoLinha = botao:Clone()
botaoLinha.Text = "Marcar linha"
botaoLinha.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
botaoLinha.Position = UDim2.new(0, 10, 0.5, 45)
botaoLinha.Parent = gui
botaoLinha.Activated:Connect(function()
	marcar(true)
end)

gui.Destroying:Connect(function()
	if linha then linha:Destroy() end
end)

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
	local ultima -- posição na última checagem de travamento
	local tempo = 0
	local recuar = 0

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
				-- quanto já andou ao longo da linha
				local avanco = (root.Position - origem):Dot(direcao)

				-- se ficou quase parado por 1s, dá um passo para trás na linha
				tempo = tempo + 0.1
				if tempo >= 1 then
					if ultima and (root.Position - ultima).Magnitude < 1 then
						recuar = 5
					end
					ultima = root.Position
					tempo = 0
				end

				local passo = 4 -- menor = volta mais rápido para a linha
				if recuar > 0 then
					passo = -5
					recuar = recuar - 1
				end

				local alvo = origem + direcao * (avanco + passo)
				hum:MoveTo(Vector3.new(alvo.X, root.Position.Y, alvo.Z))
			elseif andando then
				hum:MoveTo(root.Position) -- para na hora
			end
			andando = andar
			if not andar then
				ultima, tempo, recuar = nil, 0, 0
			end
		end
		task.wait(0.1)
	end
end)
