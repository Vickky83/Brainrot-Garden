--!strict
--[[
	================================================================================
	LeaderboardService.luau — Classements Serveur, Amis & Global (Étape 20)
	================================================================================
	NOTE : Ce nouveau fichier inclut des commentaires explicatifs en français
	pour décrire son rôle et son architecture.

	Rôle du module :
	  - Gérer deux `OrderedDataStore` Roblox (`BrainrotGarden_BestWave_V1` et
	    `BrainrotGarden_Richest_V1`) avec protection stricte contre les quotas et
	    repli propre si l'accès API Studio est désactivé (`apiAvailable = false`).
	  - Construire le classement en direct du serveur (incluant le marqueur `Amis`
	    via `player:IsFriendsWith(userId)`) et fusionner les Top 10 globaux.
	  - Mettre à jour automatiquement le monument physique `HubLeaderboard` dans le Hub
	    (`WaveList` + `CashList` sur `SurfaceGui`).
	================================================================================
]]

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

export type LeaderboardEntry = {
	rank: number,
	userId: number,
	name: string,
	bestWave: number,
	cash: number,
	isFriend: boolean,
}

export type LeaderboardRemotes = {
	LeaderboardUpdate: RemoteEvent?,
}

local LeaderboardService = {}

local WAVE_STORE_NAME = "BrainrotGarden_BestWave_V1"
local CASH_STORE_NAME = "BrainrotGarden_Richest_V1"

local SCORE_WRITE_MIN_INTERVAL = 30
local GLOBAL_REFRESH_INTERVAL = 90
local BOARD_REFRESH_INTERVAL = 15
local FRIEND_CACHE_TTL = 300
local TRANSIENT_BACKOFF_SECONDS = 60

local RunService = game:GetService("RunService")

local hubBoardModel: Model? = nil
local profileStoreRef: any = nil

local waveStore: OrderedDataStore? = nil
local cashStore: OrderedDataStore? = nil
local apiAvailable = true
local apiBackoffUntil = 0

local cachedGlobalWave: { LeaderboardEntry } = {}
local cachedGlobalCash: { LeaderboardEntry } = {}
local nameCache: { [number]: string } = {}
local lastScoreWriteByUser: { [number]: number } = {}
local lastWrittenScoresByUser: { [number]: { wave: number, cash: number } } = {}
local friendCache: { [number]: { [number]: { isFriend: boolean, expiresAt: number } } } = {}
local inFlightRequests: { [Player]: boolean } = {}
local loopsStarted = false

local function formatCashShort(amount: number): string
	local n = math.max(0, math.floor(amount))
	if n >= 1000000 then
		return string.format("%.1fM $", n / 1000000)
	elseif n >= 1000 then
		return string.format("%.1fk $", n / 1000)
	end
	return tostring(n) .. " $"
end

-- Résout un UserId en nom de joueur avec cache en mémoire
local function resolveUserName(userId: number): string
	if nameCache[userId] then
		return nameCache[userId]
	end
	local connected = Players:GetPlayerByUserId(userId)
	if connected then
		nameCache[userId] = connected.DisplayName ~= "" and connected.DisplayName or connected.Name
		return nameCache[userId]
	end
	local ok, result = pcall(function()
		return Players:GetNameFromUserIdAsync(userId)
	end)
	if ok and type(result) == "string" and result ~= "" then
		nameCache[userId] = result
		return result
	end
	return "Jardinier #" .. tostring(userId)
end

-- Vérifie si l'erreur vient d'un blocage API Studio définitif ou d'un 502 transitoire (backoff 60 s)
local function checkApiBlocked(errMsg: any)
	local s = string.lower(tostring(errMsg or ""))
	if
		string.find(s, "studioaccesstoapisnotallowed", 1, true)
		or string.find(s, "studio access to apis", 1, true)
		or (RunService:IsStudio() and string.find(s, "api services rejected", 1, true))
	then
		apiAvailable = false
	elseif string.find(s, "502", 1, true) or string.find(s, "throttle", 1, true) then
		apiBackoffUntil = os.clock() + TRANSIENT_BACKOFF_SECONDS
	end
end

-- Initialise les références OrderedDataStore si disponibles
local function ensureOrderedStores(): boolean
	if not apiAvailable or os.clock() < apiBackoffUntil then
		return false
	end
	if waveStore and cashStore then
		return true
	end
	local okWave, resWave = pcall(function()
		return DataStoreService:GetOrderedDataStore(WAVE_STORE_NAME)
	end)
	local okCash, resCash = pcall(function()
		return DataStoreService:GetOrderedDataStore(CASH_STORE_NAME)
	end)
	if okWave and okCash and resWave and resCash then
		waveStore = resWave
		cashStore = resCash
		return true
	end
	checkApiBlocked(resWave or resCash)
	return false
end

-- Vérifie le lien d'amitié avec cache TTL 5 min pour éviter l'amplification IsFriendsWith
local function checkIsFriendCached(viewerPlayer: Player?, targetUserId: number): boolean
	if
		not viewerPlayer
		or not viewerPlayer.Parent
		or viewerPlayer.UserId <= 0
		or targetUserId <= 0
		or viewerPlayer.UserId == targetUserId
	then
		return false
	end
	local now = os.clock()
	local perViewer = friendCache[viewerPlayer.UserId]
	if not perViewer then
		perViewer = {}
		friendCache[viewerPlayer.UserId] = perViewer
	end
	local cached = perViewer[targetUserId]
	if cached and now < cached.expiresAt then
		return cached.isFriend
	end
	local isFriend = false
	local okF, resF = pcall(function()
		return viewerPlayer:IsFriendsWith(targetUserId)
	end)
	if okF and resF == true then
		isFriend = true
	end
	perViewer[targetUserId] = {
		isFriend = isFriend,
		expiresAt = now + FRIEND_CACHE_TTL,
	}
	return isFriend
end

-- Construit la liste des joueurs connectés triée selon le critère demandé
local function buildServerEntries(viewerPlayer: Player?, sortBy: "wave" | "cash"): { LeaderboardEntry }
	local list: { LeaderboardEntry } = {}
	for _, p in ipairs(Players:GetPlayers()) do
		local prof = if profileStoreRef then profileStoreRef.GetProfile(p) else nil
		local ls = p:FindFirstChild("leaderstats")
		local lsWave = if ls and ls:FindFirstChild("Vague") then (ls.Vague :: IntValue).Value else 0
		local lsCash = if ls and ls:FindFirstChild("BrainCash") then (ls.BrainCash :: IntValue).Value else 0

		local bestWave = if prof then math.max(tonumber(prof.bestWave) or 0, lsWave) else lsWave
		local cash = if prof then math.max(0, tonumber(prof.cash) or 0) else lsCash
		local isFriend = checkIsFriendCached(viewerPlayer, p.UserId)

		nameCache[p.UserId] = if p.DisplayName ~= "" then p.DisplayName else p.Name
		table.insert(list, {
			rank = 0,
			userId = p.UserId,
			name = nameCache[p.UserId],
			bestWave = math.floor(bestWave),
			cash = math.floor(cash),
			isFriend = isFriend,
		})
	end

	table.sort(list, function(a, b)
		if sortBy == "cash" then
			if a.cash ~= b.cash then
				return a.cash > b.cash
			end
			return a.bestWave > b.bestWave
		else
			if a.bestWave ~= b.bestWave then
				return a.bestWave > b.bestWave
			end
			return a.cash > b.cash
		end
	end)

	for idx, entry in ipairs(list) do
		entry.rank = idx
	end
	return list
end

-- Ajoute le marqueur `isFriend` pour le joueur qui consulte le classement
local function tagFriendEntries(entries: { LeaderboardEntry }, viewerPlayer: Player?): { LeaderboardEntry }
	local out: { LeaderboardEntry } = {}
	for _, entry in ipairs(entries) do
		local isFriend = false
		if
			viewerPlayer
			and viewerPlayer.Parent
			and entry.userId ~= viewerPlayer.UserId
			and entry.userId > 0
			and viewerPlayer.UserId > 0
		then
			local connected = Players:GetPlayerByUserId(entry.userId)
			if connected then
				isFriend = checkIsFriendCached(viewerPlayer, entry.userId)
			end
		end
		table.insert(out, {
			rank = entry.rank,
			userId = entry.userId,
			name = entry.name,
			bestWave = entry.bestWave,
			cash = entry.cash,
			isFriend = isFriend,
		})
	end
	return out
end

--[[
	Lit le Top 10 Global depuis les `OrderedDataStore` sans jamais bloquer si
	l'accès API Studio est coupé.
]]
function LeaderboardService.RefreshGlobalTop10()
	if not ensureOrderedStores() then
		return
	end

	local function fetchTop(store: OrderedDataStore, isWave: boolean): { LeaderboardEntry }?
		local okPages, pages = pcall(function()
			return store:GetSortedAsync(false, 10)
		end)
		if not okPages or not pages then
			checkApiBlocked(pages)
			return nil
		end
		local items = pages:GetCurrentPage()
		local parsed: { LeaderboardEntry } = {}
		for idx, item in ipairs(items) do
			local uidNum = tonumber(string.match(tostring(item.key), "%d+")) or 0
			local val = math.max(0, math.floor(tonumber(item.value) or 0))
			table.insert(parsed, {
				rank = idx,
				userId = uidNum,
				name = resolveUserName(uidNum),
				bestWave = if isWave then val else 0,
				cash = if not isWave then val else 0,
				isFriend = false,
			})
		end
		return parsed
	end

	if waveStore then
		local topW = fetchTop(waveStore, true)
		if topW then
			cachedGlobalWave = topW
		end
	end
	if cashStore and apiAvailable then
		local topC = fetchTop(cashStore, false)
		if topC then
			cachedGlobalCash = topC
		end
	end
end

--[[
	Met à jour le texte du panneau physique `HubLeaderboard` dans le Hub.
]]
function LeaderboardService.UpdateHubBoard()
	if not hubBoardModel or not hubBoardModel.Parent then
		return
	end
	local boardPart = hubBoardModel:FindFirstChild("BoardPart")
	local gui = if boardPart then boardPart:FindFirstChild("SurfaceGui") else nil
	if not gui then
		return
	end

	local waveEntries = if #cachedGlobalWave > 0 then cachedGlobalWave else buildServerEntries(nil, "wave")
	local cashEntries = if #cachedGlobalCash > 0 then cachedGlobalCash else buildServerEntries(nil, "cash")

	local waveLines: { string } = { "🏆 TOP MEILLEURE VAGUE" }
	for i = 1, math.min(10, #waveEntries) do
		local e = waveEntries[i]
		table.insert(waveLines, string.format("#%d %s — V.%d", i, e.name, e.bestWave))
	end
	if #waveEntries == 0 then
		table.insert(waveLines, "En attente de joueurs...")
	end

	local cashLines: { string } = { "💰 TOP PLUS RICHE JARDINIER" }
	for i = 1, math.min(10, #cashEntries) do
		local e = cashEntries[i]
		table.insert(cashLines, string.format("#%d %s — %s", i, e.name, formatCashShort(e.cash)))
	end
	if #cashEntries == 0 then
		table.insert(cashLines, "En attente de joueurs...")
	end

	local waveLbl = gui:FindFirstChild("WaveList", true)
	if waveLbl and waveLbl:IsA("TextLabel") then
		waveLbl.Text = table.concat(waveLines, "\n")
	end
	local cashLbl = gui:FindFirstChild("CashList", true)
	if cashLbl and cashLbl:IsA("TextLabel") then
		cashLbl.Text = table.concat(cashLines, "\n")
	end
end

--[[
	Construit le paquet complet de classements envoyé à un joueur pour `LeaderboardUI`.
]]
function LeaderboardService.BuildPayloadForPlayer(viewerPlayer: Player): { [string]: any }
	if inFlightRequests[viewerPlayer] then
		return {
			server = {},
			globalWave = cachedGlobalWave,
			globalCash = cachedGlobalCash,
			studioFallback = not apiAvailable,
			updatedAt = os.time(),
		}
	end
	inFlightRequests[viewerPlayer] = true
	-- Un seul appel buildServerEntries (réutilisé et retrié par cash sans rappeler IsFriendsWith)
	local serverEntries = buildServerEntries(viewerPlayer, "wave")
	local globalWave = if #cachedGlobalWave > 0 then tagFriendEntries(cachedGlobalWave, viewerPlayer) else serverEntries
	local globalCash: { LeaderboardEntry }
	if #cachedGlobalCash > 0 then
		globalCash = tagFriendEntries(cachedGlobalCash, viewerPlayer)
	else
		local byCash: { LeaderboardEntry } = {}
		for _, e in ipairs(serverEntries) do
			table.insert(byCash, table.clone(e))
		end
		table.sort(byCash, function(a, b)
			if a.cash ~= b.cash then
				return a.cash > b.cash
			end
			return a.bestWave > b.bestWave
		end)
		for idx, e in ipairs(byCash) do
			e.rank = idx
		end
		globalCash = byCash
	end
	inFlightRequests[viewerPlayer] = nil

	return {
		server = serverEntries,
		globalWave = globalWave,
		globalCash = globalCash,
		studioFallback = not apiAvailable,
		updatedAt = os.time(),
	}
end

--[[
	Enregistre le score du joueur (avec throttling >= 30 s et dirty-check hors forceSync) et
	rafraîchit immédiatement le panneau physique du Hub.
]]
function LeaderboardService.OnPlayerScoreChanged(player: Player, bestWave: number, cash: number, forceSync: boolean?)
	LeaderboardService.UpdateHubBoard()

	if not player or player.UserId <= 0 or not ensureOrderedStores() then
		return
	end
	if type(bestWave) ~= "number" or bestWave ~= bestWave or math.abs(bestWave) == math.huge then
		return
	end
	if type(cash) ~= "number" or cash ~= cash or math.abs(cash) == math.huge then
		return
	end

	local waveScore = math.max(0, math.floor(bestWave))
	local cashScore = math.max(0, math.floor(cash))
	local prev = lastWrittenScoresByUser[player.UserId]
	if prev and prev.wave == waveScore and prev.cash == cashScore then
		return
	end

	local now = os.clock()
	local lastWrite = lastScoreWriteByUser[player.UserId] or 0
	if forceSync ~= true and (now - lastWrite) < SCORE_WRITE_MIN_INTERVAL then
		return
	end
	lastScoreWriteByUser[player.UserId] = now
	lastWrittenScoresByUser[player.UserId] = { wave = waveScore, cash = cashScore }

	local key = "User_" .. tostring(player.UserId)

	task.spawn(function()
		if waveStore and ensureOrderedStores() then
			local okW, errW = pcall(function()
				waveStore:UpdateAsync(key, function(old)
					return math.max(tonumber(old) or 0, waveScore)
				end)
			end)
			if not okW then
				checkApiBlocked(errW)
			end
		end
		if cashStore and ensureOrderedStores() then
			local okC, errC = pcall(function()
				cashStore:UpdateAsync(key, function()
					return cashScore
				end)
			end)
			if not okC then
				checkApiBlocked(errC)
			end
		end
	end)
end

-- Nettoie les caches en mémoire lors du départ d'un joueur (anti-fuite RAM)
function LeaderboardService.OnPlayerRemoving(player: Player)
	if not player then
		return
	end
	local uid = player.UserId
	inFlightRequests[player] = nil
	friendCache[uid] = nil
	lastScoreWriteByUser[uid] = nil
	lastWrittenScoresByUser[uid] = nil
	-- Conserve nameCache uniquement si le joueur figure dans le Top 10 Global en cache
	local inGlobalTop = false
	for _, e in ipairs(cachedGlobalWave) do
		if e.userId == uid then
			inGlobalTop = true
			break
		end
	end
	if not inGlobalTop then
		for _, e in ipairs(cachedGlobalCash) do
			if e.userId == uid then
				inGlobalTop = true
				break
			end
		end
	end
	if not inGlobalTop then
		nameCache[uid] = nil
	end
end

--[[
	Initialise le service avec le monument du Hub et `ProfileStore`.
]]
function LeaderboardService.Init(boardModel: Model?, profileStore: any, _remotes: LeaderboardRemotes?)
	hubBoardModel = boardModel
	profileStoreRef = profileStore

	LeaderboardService.UpdateHubBoard()

	if loopsStarted then
		return
	end
	loopsStarted = true

	-- Boucle légère de rafraîchissement global toutes les 90 s
	task.spawn(function()
		task.wait(2.5)
		LeaderboardService.RefreshGlobalTop10()
		LeaderboardService.UpdateHubBoard()
		while true do
			task.wait(GLOBAL_REFRESH_INTERVAL)
			LeaderboardService.RefreshGlobalTop10()
			LeaderboardService.UpdateHubBoard()
		end
	end)

	-- Rafraîchissement périodique du panneau du Hub toutes les 15 s
	task.spawn(function()
		while true do
			task.wait(BOARD_REFRESH_INTERVAL)
			LeaderboardService.UpdateHubBoard()
		end
	end)
end

return LeaderboardService
