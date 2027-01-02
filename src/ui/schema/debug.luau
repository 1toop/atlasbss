return function(context)
	do
		local debug_ = context.controls.debug
		local Debug = debug_.AddFolder("Debug")
		local antiLagFolder = debug_.AddFolder("Anti Lag", true)

		Debug.AddSwitch("Anonymous Mode", function(enabled)
			if not context.state().hive then
				return
			end
			local text = context.state().hive.Display.Gui.Frame.OwnerName.Text

			if not enabled or text == "Ratlas" then
				if not enabled and text == "Ratlas" then
					for _, child in ipairs(workspace.Honeycombs:GetChildren()) do
						local value = child.Owner.Value
						child.Display.Gui.Frame.OwnerName.Text = value and value.Name or ""
					end

					for _, child in ipairs(workspace.HivePlatforms:GetChildren()) do
						local Circle = child:FindFirstChild("Circle")
						local value = child.PlayerRef.Value

						if Circle then
							Circle.SurfaceGui.TextLabel.Text = value and value.Name or ""
						end
					end
				end
			else
				for _, child in ipairs(workspace.Honeycombs:GetChildren()) do
					child.Display.Gui.Frame.OwnerName.Text = "Ratlas"
				end

				for _, child in ipairs(workspace.HivePlatforms:GetChildren()) do
					local Circle = child:FindFirstChild("Circle")

					if Circle then
						Circle.SurfaceGui.TextLabel.Text = "Ratlas"
					end
				end
			end
		end, "misc", "anonymous", { Tooltip = "This hides names at hives (client side)" })

		Debug.AddSwitch("Farm Multiple Fields", function(enabled)
			if not enabled or context.controls["Field 2"].IsVisible() then
				if not enabled and context.controls["Field 2"].IsVisible() then
					context.controls.Field.SetTitle("Field")
					context.controls.Field.SetValue(context.cfg().autofarm.field1)
					context.controls["Field 2"].SetVisible(false)
					context.controls["Field 3"].SetVisible(false)
					context.controls["Field Interval"].SetVisible(false)
					context.controls.Farming.Refresh()
				end
			else
				context.controls.Field.SetTitle("Field 1")
				context.controls.Field.SetValue(context.cfg().autofarm.field1)
				context.controls["Field 2"].SetVisible(true)
				context.controls["Field 3"].SetVisible(true)
				context.controls["Field Interval"].SetVisible(true)
				context.controls.Farming.Refresh()
			end
		end, "misc", "farmmultiplefields")

		Debug.AddSwitch("Mobile Toggle Button", function(n)
			context.ScreenGui.Button.Visible = n
		end, "misc", "mobiletoggle")

		Debug.AddSwitch("Show Ratlas Console", function(n)
			context.logger().toggle(n)
		end, "misc", "console")

		local now = nil
		local rejoinSwitch = nil

		rejoinSwitch = Debug.AddSwitch("Auto Rejoin", function(enabled)
			if not (not enabled or not rejoinSwitch or not (not now or not not (os.clock() - now > 5))) then
				now = os.clock()
				rejoinSwitch.Set(false)

				context.ui().Notify(
					"Auto Rejoin",
					[[If you join a vip from a link you will rejoin a
	public server.
	Are you sure you want to enable it?]]
				)
			end
		end, "misc", "autorejoin2", { Tooltip = "You need to have Ratlas in your\nautoexec folder" })

		Debug.Toggle(true)

		antiLagFolder.AddSwitch("Hide Tokens", function(n)
			if n then
				local n, p = pcall(function()
					local u = require(context.ReplicatedStorage.CollectiblesAnimator)

					if not isfunctionhooked(u.Spawn) then
						local P

						P = hookfunction(u.Spawn, function(...)
							if not ... or not context.tracked() then
								return P(...)
							else
								context.tokenFilter.TokenSpawn(...)
							end
						end)

						hookfunction(u.AnimateCollect, function() end)

						hookfunction(u.Destroy, function() end)

						hookfunction(u.Update, function() end)

						context.tokenFilter.list[u.AnimateCollect] = true
						context.tokenFilter.list[u.Destroy] = true
						context.tokenFilter.list[u.Update] = true
						context.tokenFilter.list[u.Spawn] = true
						local P = workspace:FindFirstChild("Collectibles")

						if P then
							P:Destroy()
							context.tracked().tokenlink = {}
							context.tracked().tokens = {}
						end
					end
				end)

				if not n then
					context.ui().Notify("Hide Tokens", "Failed to hook function:\n" .. tostring(p))
				end
			end
		end, "antilag", "tokens", { Hook = true })

		antiLagFolder.AddSwitch("Hide Particles", function(n)
			if n then
				local n, p = pcall(function()
					local o = require(context.ReplicatedStorage.LocalAmulets).CreatePlayerAmulets

					if not isfunctionhooked(o) then
						hookfunction(o, function() end)

						context.tokenFilter.list[o] = true
					end

					context.watchLocalFX()
				end)

				if not n then
					context.ui().Notify("Hide Particles", "Failed to hook function:\n" .. tostring(p))
				end
			end
		end, "antilag", "particles", { Hook = true })

		antiLagFolder.AddSwitch("Hide Precise Targets", function(n)
			if n then
				local n, p = pcall(context.watchLocalFX)

				if not n then
					context.ui().Notify("Hide Precise Targets", "Failed to hook function:\n" .. tostring(p))
				end
			end
		end, "antilag", "precise", { Hook = true })

		antiLagFolder.AddSwitch("Hide Duped Tokens", function(n)
			if n then
				local n, p = pcall(function()
					local y = require(context.ReplicatedStorage.DupedTokensAnimator)

					if not isfunctionhooked(y.Spawn) then
						local P

						P = hookfunction(y.Spawn, function(H)
							if not H or not context.tracked() then
								return P(H)
							else
								context.tokenFilter:DupedTokenSpawn(H)
							end
						end)

						context.tokenFilter.list[y.Spawn] = true
						local P

						P = hookfunction(y.Destroy, function(H, Z)
							if not H or not context.tracked() then
								return P(H, Z)
							else
								context.tokenFilter.DupedTokenDestroy(H)
							end
						end)

						context.tokenFilter.list[y.Destroy] = true
						local P

						P = hookfunction(y.Charge, function(H)
							if not H or not context.tracked() then
								return P(H)
							else
								context.tokenFilter.DupedTokenCharge(H)
							end
						end)

						context.tokenFilter.list[y.Charge] = true
						local P

						P = hookfunction(y.Uncharge, function(O)
							if not O or not context.tracked() then
								return P(O)
							else
								context.tokenFilter.DupedTokenUncharge(O)
							end
						end)

						context.tokenFilter.list[y.Uncharge] = true
						local P = workspace.Camera:FindFirstChild("DupedTokens")

						if P then
							P:Destroy()
							context.tracked().dupedbear = {}
							context.tracked().dupedsmiley = {}
							context.tracked().dupedtokens = {}
						end
					end
				end)

				if not n then
					context.ui().Notify("Hide Duped Tokens", "Failed to hook function:\n" .. tostring(p))
				end
			end
		end, "antilag", "dupedtokens", { Hook = true })

		antiLagFolder.AddSwitch("Hide Marks", function(n)
			if n then
				local n, p = pcall(function()
					local L = require(context.ReplicatedStorage.ClientScripts.Listeners.StationsListener).Actions

					if not isfunctionhooked(L.Spawn) then
						local l

						l = hookfunction(L.Spawn, function(u)
							if context.tracked() then
								context.tokenFilter.StationSpawn(u)
							else
								return l(l)
							end
						end)

						local l

						l = hookfunction(L.AnimDestroy, function(u)
							if context.tracked() then
								context.tracked().precisemark[u.Id] = nil
								context.tracked().marks[u.Id] = nil
							else
								return l(l)
							end
						end)

						context.tokenFilter.list[L.AnimDestroy] = true
						context.tokenFilter.list[L.Spawn] = true
						local l = workspace:FindFirstChild("Stations")

						if l then
							l:Destroy()
							context.tracked().precisemark = {}
							context.tracked().marks = {}
						end
					end
				end)

				if not n then
					context.ui().Notify("Hide Marks", "Failed to hook function:\n" .. tostring(p))
				end
			end
		end, "antilag", "stations", { Hook = true })

		antiLagFolder.AddSwitch("Hide Bees", function(n)
			if n and not context.connections:Get("bees") then
				for n, n in ipairs(workspace.Bees:GetChildren()) do
					n:Destroy()
				end

				context.connections:Add(
					"bees",
					workspace.Bees.ChildAdded:Connect(function(n)
						context.RunService.Heartbeat:Wait()
						n:Destroy()
					end)
				)
			end
		end, "antilag", "bees")

		antiLagFolder.AddSwitch("Hide Flowers", function(n)
			if n then
				local n = workspace:FindFirstChild("Flowers")

				if n then
					n:Destroy()
				end
			end
		end, "antilag", "flowers")

		antiLagFolder.AddSwitch("Destroy Balloons", function(n)
			if n then
				local n = workspace.Balloons:FindFirstChild("FieldBalloons")

				if n then
					n:Destroy()
				end

				context.tracked().balloons = {}
			end
		end, "antilag", "balloons")

		local destroyTexturesSwitch = antiLagFolder.AddSwitch("Destroy Textures", function(n)
			if not n then
				context.cfg().antilag.textures = n
				context.saveConfig()
			else
				local L = workspace.Toys["Sticker Printer"].StickerPrinterModel
				local y = workspace.Toys["Sticker Stack"].StackModel
				local o = workspace:FindFirstChild("Collectibles")
				local Z = workspace.Particles

				for p, p in ipairs(workspace:GetDescendants()) do
					local P = p.ClassName

					if
						P == "BasePart"
						or P == "Part"
						or P == "WedgePart"
						or P == "TrussPart"
						or P == "UnionOperation"
						or P == "SpawnLocation"
					then
						if p.CollisionGroup == "BoostBallBarrier" then
							p:Destroy()
						else
							p.Material = Enum.Material.Plastic
							p.Reflectance = 0
						end
					elseif
						(P == "Decal" or P == "Texture")
						and p.Texture ~= "rbxassetid://3581259086"
						and not p:IsDescendantOf(L)
						and not p:IsDescendantOf(y)
						and (not context.state().hive or not p:IsDescendantOf(context.state().hive))
						and (not o or not p:IsDescendantOf(o))
						and not p:IsDescendantOf(Z)
					then
						p:Destroy()
					elseif P == "ParticleEmitter" and p.Name ~= "PuffshroomSpores" and not p:IsDescendantOf(Z) then
						p:Destroy()
					end
				end

				context.cfg().antilag.textures = n
				context.saveConfig()
			end
		end)

		antiLagFolder.AddSwitch("Destroy Decorations", function(n)
			if n then
				local n = workspace:FindFirstChild("Amulets")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Shell Amulets")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Stickbug Amulets")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("BallArrowFolder")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("BoostBalls")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Campsite")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("ClassicMinigame")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Cubs")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Faces")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("FieldDecos")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Frame")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Frogs")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Goo")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Paths")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Invisible Walls")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Leaderboards")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Territories")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("TheGamesEvent")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("TheGames_WideBanners")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Bee Bear Hive")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Noob Bear")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("OnettNPC")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Pro Bear")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Top Bear")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("BuckoAtHQ")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("RileyAtHQ")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Honey")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Lion")

				if n then
					n:Destroy()
				end

				local n = workspace:FindFirstChild("Map")

				if n then
					local L = n:FindFirstChild("Fences")

					if L then
						n.Fences:Destroy()
					end
				end

				local n = workspace:FindFirstChild("HiveDeco")

				if n then
					local L = n:FindFirstChild("HiveModels")

					if L then
						L:Destroy()
					end

					local L = n:FindFirstChild("StickerCanvases")

					if L then
						L:Destroy()
					end
				end

				local n = workspace:FindFirstChild("HivePlatforms")

				if n then
					for L, L in ipairs(n:GetChildren()) do
						for n, n in ipairs(L:GetChildren()) do
							if n.Name == "Platform" then
								n.CanCollide = false
							elseif n.Name ~= "Hive" and n.Name ~= "PlayerRef" then
								n:Destroy()
							end
						end
					end
				end

				local n = workspace:FindFirstChild("Decorations")

				if n then
					local L = n:FindFirstChild("Misc")

					if L then
						for y, y in ipairs(L:GetChildren()) do
							if
								string.find(y.Name, "Blue Flower")
								or y.Name == "Bamboo"
								or y.Name == "Bush"
								or y.Name == "Mushroom"
							then
								y:Destroy()
							end
						end
					end

					local L = n:FindFirstChild("35ZoneCave")

					if L then
						L:Destroy()
					end

					local L = n:FindFirstChild("BubbleWandChimney")

					if L then
						L:Destroy()
					end

					local L = n:FindFirstChild("TreatBooth")

					if L then
						L:Destroy()
					end

					local L = n:FindFirstChild("Coconut Field")

					if L then
						L:Destroy()
					end

					local L = n:FindFirstChild("Pepper Patch")

					if L then
						L:Destroy()
					end

					local L = n:FindFirstChild("Pine Tree")

					if L then
						L:Destroy()
					end

					local L = n:FindFirstChild("SpiderCave")

					if L then
						L:Destroy()
					end

					local L = n:FindFirstChild("Petal Shop")

					if L then
						L:Destroy()
					end

					local L = n:FindFirstChild("JumpGames")

					if L then
						L:Destroy()
					end

					local L = n:FindFirstChild("PEggMaze")

					if L then
						L:Destroy()
					end

					for L, L in ipairs(n:GetChildren()) do
						if
							string.find(L.Name, "Dandelion")
							or string.find(L.Name, "Clover")
							or string.find(L.Name, "Rose")
							or string.find(L.Name, "Sign")
							or string.find(L.Name, "Glider")
							or L.Name == "ShopWord"
						then
							L:Destroy()
						end
					end
				end

				for n, n in ipairs(workspace:GetChildren()) do
					if n.ClassName == "Part" and n.CollisionGroup == "BoostBallBarrier" then
						n:Destroy()
					end
				end

				for n, n in ipairs(removelinks) do
					context.pathNodes()[n] = nil
					context.pathLinks()[n] = nil

					for O, O in pairs(context.pathLinks()) do
						O[n] = nil
					end
				end
			end
		end, "antilag", "decorations")

		destroyTexturesSwitch.Set(context.cfg().antilag.textures)

		antiLagFolder.AddSwitch("Disable 3D Rendering", function(n)
			context.RunService:Set3dRenderingEnabled(not n)

			if n then
				local n = Instance.new("Frame")
				n.Size = UDim2.new(1, 0, 1, 0)
				n.BackgroundColor3 = Color3.new(0, 0, 0)
				n.BorderSizePixel = 0
				n.ZIndex = 0
				n.Parent = context.ScreenGui
			else
				local n = context.ScreenGui:FindFirstChild("Frame")

				if n then
					n:Destroy()
				end
			end
		end, "antilag", "norender")

		local playerConnections = {}

		antiLagFolder.AddSwitch("Hide Other Players", function(enabled)
			if enabled then
				if context.connections:Get("antilagplayers") then
					return
				end

				local function hidePlayer(player)
					if player == context.localPlayer or playerConnections[player] then
						return
					end

					local connectionId = context.nextThreadId()
					playerConnections[player] = connectionId
					context.connections:Add(
						connectionId,
						player.CharacterAdded:Connect(function(character)
							character:Destroy()
						end)
					)

					local character = player.Character
					if character then
						character:Destroy()
					end
				end

				context.connections:Add("antilagplayers", game.Players.PlayerAdded:Connect(hidePlayer))
				context.connections:Add(
					"antilagplayersremove",
					game.Players.PlayerRemoving:Connect(function(player)
						local connectionId = playerConnections[player]

						if connectionId then
							context.connections:Cancel(connectionId)
							playerConnections[player] = nil
						end
					end)
				)

				for _, player in game.Players:GetPlayers() do
					hidePlayer(player)
				end
			else
				context.connections:Cancel("antilagplayers")
				context.connections:Cancel("antilagplayersremove")

				for player, connectionId in pairs(playerConnections) do
					context.connections:Cancel(connectionId)
					playerConnections[player] = nil
				end
			end
		end, "antilag", "players")

		antiLagFolder.AddSwitch("Hide BSS UI", function(n)
			context.localPlayer.PlayerGui.ScreenGui.Enabled = not n
		end, "antilag", "bssui")

		antiLagFolder.AddSwitch("Anti Lag", function(enabled)
			if not (not enabled or context.connections:Get("antilag")) then
				settings().Rendering.QualityLevel = "Level01"
				workspace.Terrain.WaterWaveSize = 0
				workspace.Terrain.WaterWaveSpeed = 0
				workspace.Terrain.WaterReflectance = 0
				workspace.Terrain.WaterTransparency = 0
				context.Lighting.GlobalShadows = false
				context.Lighting.FogEnd = math.huge
				context.Lighting.FogStart = math.huge
				context.Lighting.Brightness = 0

				context.connections:Add(
					"antilag",
					context.Lighting.Changed:Connect(function()
						context.Lighting.GlobalShadows = false
						context.Lighting.FogEnd = math.huge
						context.Lighting.FogStart = math.huge
						context.Lighting.Brightness = 0
					end)
				)

				context.gameApi():Event("PlayerSettingsEvent", "PollenPopUps", false)
			end
		end, "antilag", "main")

		antiLagFolder.Toggle(true, true)
	end
end
