--!strict
--[[
	================================================================================
	WeatherEventService.luau — Double Météo (Parcelle + Globale) (Étape 19)
	================================================================================
	NOTE : Ce nouveau fichier inclut des commentaires explicatifs en français
	pour décrire clairement son fonctionnement.

	Rôle du module :
	  1. **Météo Locale de Parcelle** : chaque parcelle active peut recevoir une
	     météo de vague dédiée (`PluieFrutigerAero`, `PluieOrbes`, `BrouillardViolet`,
	     `SprintZombie`, `BoostSolaire`, `BrainrotOverdrive`). L'état est écrit en
	     attributs sur le modèle `Plot_X` pour que tout joueur visitant cette
	     parcelle voie sa météo et retrouve la sienne en sortant.
	     - Inclut la synergie outil : *Pluie Frutiger Aero* arrose gratuitement toutes
	       les plantes de la parcelle pendant 60 s.
	  2. **Météo Globale Serveur** *(façon Grow a Garden)* : événement périodique
	     sur l'ensemble du serveur (`OrageCyberpunk`, `EclipseBrainrot`,
	     `PluieCristal`, `SoleilFrutiger`) synchronisé sur `Workspace`, orientant
	     les catégories rares trouvables en Boutique et dans les Capsules.
	================================================================================
]]

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

export type WeatherModifiers = {
	orbMultiplier: number,
	ambientOrbMult: number,
	zombieSpeedMult: number,
	zombieRewardMult: number,
	harvestSpeedMult: number,
	fireRateMult: number,
	brainrotCritBonus: number,
	capsuleBonus: number,
	boostCategory: string?,
	freeWatering: boolean,
	localWeatherId: string?,
	globalWeatherId: string?,
}

export type WeatherServiceDeps = {
	GameConfig: any,
	VisualFXRemote: RemoteEvent?,
	OnGlobalWeatherChanged: ((boostCategory: string?) -> ())?,
	ApplyWateringToPlot: ((state: any, duration: number) -> number)?,
}

local WeatherEventService = {}

local deps: WeatherServiceDeps = (nil :: any) :: WeatherServiceDeps
local plotWeathers: { [number]: string } = {}
local globalWeatherId: string? = nil
local globalEndsAt = 0
local nextGlobalTriggerAt = 0
local globalLoopStarted = false

local LOCAL_WEATHER_IDS: { string } = {
	"PluieFrutigerAero",
	"PluieOrbes",
	"BrouillardViolet",
	"SprintZombie",
	"BoostSolaire",
	"BrainrotOverdrive",
}

local GLOBAL_WEATHER_IDS: { string } = {
	"OrageCyberpunk",
	"EclipseBrainrot",
	"PluieCristal",
	"SoleilFrutiger",
}

-- Écrit les attributs de météo globale sur Workspace pour réplication immédiate aux 20 clients
local function syncGlobalWorkspaceAttributes(cfg: { [string]: any }?)
	if cfg and globalWeatherId then
		Workspace:SetAttribute("GlobalWeatherId", globalWeatherId)
		Workspace:SetAttribute("GlobalWeatherName", tostring(cfg.name or globalWeatherId))
		Workspace:SetAttribute("GlobalWeatherIcon", tostring(cfg.icon or "🌍"))
		Workspace:SetAttribute("GlobalWeatherCategory", tostring(cfg.boostCategory or ""))
		Workspace:SetAttribute("GlobalWeatherEndsAt", globalEndsAt)
	else
		Workspace:SetAttribute("GlobalWeatherId", "")
		Workspace:SetAttribute("GlobalWeatherName", "")
		Workspace:SetAttribute("GlobalWeatherIcon", "")
		Workspace:SetAttribute("GlobalWeatherCategory", "")
		Workspace:SetAttribute("GlobalWeatherEndsAt", 0)
	end
end

-- Écrit les attributs de météo locale sur le modèle physique `Plot_X`
local function applyPlotModelAttributes(plotModel: Instance?, cfg: { [string]: any }?)
	if not plotModel then
		return
	end
	if cfg then
		plotModel:SetAttribute("LocalWeatherId", tostring(cfg.id))
		plotModel:SetAttribute("LocalWeatherName", tostring(cfg.name or cfg.id))
		plotModel:SetAttribute("LocalWeatherIcon", tostring(cfg.icon or "🌤️"))
		plotModel:SetAttribute("LocalWeatherDesc", tostring(cfg.description or ""))
	else
		plotModel:SetAttribute("LocalWeatherId", "")
		plotModel:SetAttribute("LocalWeatherName", "")
		plotModel:SetAttribute("LocalWeatherIcon", "")
		plotModel:SetAttribute("LocalWeatherDesc", "")
	end
end

--[[
	Initialise le service avec la configuration et les callbacks d'interaction.
]]
function WeatherEventService.Init(context: WeatherServiceDeps)
	deps = context
	syncGlobalWorkspaceAttributes(nil)
end

--[[
	Tire aléatoirement une météo locale à partir de la Vague 2 (45 % de chance,
	ou 100 % si `forcedId` est fourni). Retourne `nil` si la vague reste dégagée.
]]
function WeatherEventService.RollPlotWeatherForWave(waveNumber: number, forcedId: string?): string?
	local weathers = deps.GameConfig and deps.GameConfig.LOCAL_WEATHERS
	if type(weathers) ~= "table" then
		return nil
	end
	if type(forcedId) == "string" and weathers[forcedId] ~= nil then
		return forcedId
	end
	if waveNumber < 2 then
		return nil
	end
	if math.random() <= 0.45 then
		return LOCAL_WEATHER_IDS[math.random(1, #LOCAL_WEATHER_IDS)]
	end
	return nil
end

--[[
	Active une météo locale sur une parcelle, écrit les attributs sur `Plot_X`,
	envoie l'annonce 5 s au propriétaire et déclenche la synergie d'arrosage si
	*Pluie Frutiger Aero* est sélectionnée.
]]
function WeatherEventService.ActivatePlotWeather(
	state: { [string]: any }?,
	weatherId: string?,
	plotModelOverride: Instance?
)
	local weathers = deps.GameConfig and deps.GameConfig.LOCAL_WEATHERS
	local cfg = if type(weathers) == "table" and type(weatherId) == "string" then weathers[weatherId] else nil
	if not cfg then
		return
	end

	local targetModel = plotModelOverride or (if state and state.plot then state.plot.model else nil)
	if state and type(state.plotId) == "number" then
		plotWeathers[state.plotId] = cfg.id
		state.activeWeatherId = cfg.id
	end
	applyPlotModelAttributes(targetModel, cfg)

	if state and cfg.freeWatering == true and deps.ApplyWateringToPlot then
		deps.ApplyWateringToPlot(state, 60)
	end

	if state and state.owner and state.owner.Parent and deps.VisualFXRemote then
		deps.VisualFXRemote:FireClient(state.owner, "WeatherAnnouncement", {
			weatherId = cfg.id,
			name = cfg.name,
			icon = cfg.icon,
			description = cfg.description,
			color = cfg.color,
		})
	end
end

--[[
	Nettoie la météo locale en fin de vague, Game Over ou redémarrage de parcelle.
]]
function WeatherEventService.ClearPlotWeather(state: { [string]: any }?, plotModelOverride: Instance?)
	if state and type(state.plotId) == "number" then
		plotWeathers[state.plotId] = nil
		state.activeWeatherId = nil
	end
	local targetModel = plotModelOverride or (if state and state.plot then state.plot.model else nil)
	applyPlotModelAttributes(targetModel, nil)
end

--[[
	Retourne l'ensemble des modificateurs de gameplay cumulés (Parcelle + Globale)
	pour les plantes, zombies, orbes et capsules d'une parcelle.
]]
function WeatherEventService.GetEffectiveModifiers(state: { [string]: any }?): WeatherModifiers
	local mods: WeatherModifiers = {
		orbMultiplier = 1.0,
		ambientOrbMult = 1.0,
		zombieSpeedMult = 1.0,
		zombieRewardMult = 1.0,
		harvestSpeedMult = 1.0,
		fireRateMult = 1.0,
		brainrotCritBonus = 0.0,
		capsuleBonus = 0.0,
		boostCategory = nil,
		freeWatering = false,
		localWeatherId = nil,
		globalWeatherId = globalWeatherId,
	}

	local localWeathers = deps.GameConfig and deps.GameConfig.LOCAL_WEATHERS
	local localId = if state and state.activeWeatherId
		then state.activeWeatherId
		elseif state and type(state.plotId) == "number" then plotWeathers[state.plotId]
		else nil
	local localCfg = if type(localWeathers) == "table" and type(localId) == "string"
		then localWeathers[localId]
		else nil

	if localCfg then
		mods.localWeatherId = localCfg.id
		if tonumber(localCfg.orbMultiplier) then
			mods.orbMultiplier *= tonumber(localCfg.orbMultiplier) :: number
		end
		if tonumber(localCfg.ambientOrbMult) then
			mods.ambientOrbMult *= tonumber(localCfg.ambientOrbMult) :: number
		end
		if tonumber(localCfg.zombieSpeedMult) then
			mods.zombieSpeedMult *= tonumber(localCfg.zombieSpeedMult) :: number
		end
		if tonumber(localCfg.zombieRewardMult) then
			mods.zombieRewardMult *= tonumber(localCfg.zombieRewardMult) :: number
		end
		if tonumber(localCfg.harvestSpeedMult) then
			mods.harvestSpeedMult *= tonumber(localCfg.harvestSpeedMult) :: number
		end
		if tonumber(localCfg.fireRateMult) then
			mods.fireRateMult *= tonumber(localCfg.fireRateMult) :: number
		end
		if tonumber(localCfg.brainrotCritBonus) then
			mods.brainrotCritBonus += tonumber(localCfg.brainrotCritBonus) :: number
		end
		if tonumber(localCfg.capsuleBonus) then
			mods.capsuleBonus += tonumber(localCfg.capsuleBonus) :: number
		end
		if localCfg.freeWatering == true then
			mods.freeWatering = true
		end
		if type(localCfg.boostCategory) == "string" then
			mods.boostCategory = localCfg.boostCategory
		end
	end

	local globalWeathers = deps.GameConfig and deps.GameConfig.GLOBAL_WEATHERS
	local gCfg = if type(globalWeathers) == "table" and type(globalWeatherId) == "string"
		then globalWeathers[globalWeatherId]
		else nil
	if gCfg then
		if tonumber(gCfg.capsuleBonus) then
			mods.capsuleBonus += tonumber(gCfg.capsuleBonus) :: number
		end
		-- La catégorie globale sert de référence prioritaire pour orienter le loot serveur
		if type(gCfg.boostCategory) == "string" then
			mods.boostCategory = gCfg.boostCategory
		end
	end

	return mods
end

--[[
	Active ou arrête la météo globale serveur (façon Grow a Garden) pour les 20 joueurs.
]]
function WeatherEventService.SetGlobalWeather(weatherId: string?, durationSeconds: number?)
	local globalWeathers = deps.GameConfig and deps.GameConfig.GLOBAL_WEATHERS
	local cfg = if type(globalWeathers) == "table"
			and type(weatherId) == "string"
			and weatherId ~= ""
		then globalWeathers[weatherId]
		else nil

	if cfg then
		local dur = math.max(
			10,
			math.floor(tonumber(durationSeconds) or tonumber(deps.GameConfig.GLOBAL_WEATHER_DURATION) or 120)
		)
		globalWeatherId = cfg.id
		-- Horloge serveur synchronisée (évite tout décalage horloge locale côté client)
		globalEndsAt = math.floor(Workspace:GetServerTimeNow()) + dur
		syncGlobalWorkspaceAttributes(cfg)

		if deps.OnGlobalWeatherChanged then
			deps.OnGlobalWeatherChanged(cfg.boostCategory)
		end

		if deps.VisualFXRemote then
			for _, p in ipairs(Players:GetPlayers()) do
				deps.VisualFXRemote:FireClient(p, "GlobalWeatherStart", {
					weatherId = cfg.id,
					name = cfg.name,
					icon = cfg.icon,
					description = cfg.description,
					color = cfg.color,
					boostCategory = cfg.boostCategory,
					duration = dur,
				})
			end
		end
	else
		local wasActive = globalWeatherId ~= nil
		globalWeatherId = nil
		globalEndsAt = 0
		-- Repousse le prochain déclenchement automatique pour ne pas relancer dans les 2 s après un clear manuel
		nextGlobalTriggerAt = math.floor(Workspace:GetServerTimeNow())
			+ (tonumber(deps.GameConfig.GLOBAL_WEATHER_INTERVAL) or 240)
		syncGlobalWorkspaceAttributes(nil)

		if wasActive then
			if deps.OnGlobalWeatherChanged then
				deps.OnGlobalWeatherChanged(nil)
			end
			if deps.VisualFXRemote then
				for _, p in ipairs(Players:GetPlayers()) do
					deps.VisualFXRemote:FireClient(p, "GlobalWeatherEnd", {})
				end
			end
		end
	end
end

function WeatherEventService.GetActiveGlobalCategory(): string?
	local globalWeathers = deps.GameConfig and deps.GameConfig.GLOBAL_WEATHERS
	local cfg = if type(globalWeathers) == "table" and type(globalWeatherId) == "string"
		then globalWeathers[globalWeatherId]
		else nil
	return if cfg and type(cfg.boostCategory) == "string" then cfg.boostCategory else nil
end

function WeatherEventService.GetGlobalWeatherPayload(): { [string]: any }?
	local globalWeathers = deps.GameConfig and deps.GameConfig.GLOBAL_WEATHERS
	local cfg = if type(globalWeathers) == "table" and type(globalWeatherId) == "string"
		then globalWeathers[globalWeatherId]
		else nil
	if not cfg then
		return nil
	end
	return {
		id = cfg.id,
		name = cfg.name,
		icon = cfg.icon,
		boostCategory = cfg.boostCategory,
		endsAt = globalEndsAt,
	}
end

function WeatherEventService.GetPlotWeatherPayload(state: { [string]: any }?): { [string]: any }?
	if not state or not state.activeWeatherId then
		return nil
	end
	local localWeathers = deps.GameConfig and deps.GameConfig.LOCAL_WEATHERS
	local cfg = if type(localWeathers) == "table" then localWeathers[state.activeWeatherId] else nil
	if not cfg then
		return nil
	end
	return {
		id = cfg.id,
		name = cfg.name,
		icon = cfg.icon,
		freeWatering = cfg.freeWatering == true,
	}
end

--[[
	Lance la boucle périodique de météo globale serveur sans bloquer le serveur.
]]
function WeatherEventService.StartGlobalLoop()
	if globalLoopStarted then
		return
	end
	globalLoopStarted = true

	task.spawn(function()
		nextGlobalTriggerAt = math.floor(Workspace:GetServerTimeNow())
			+ (tonumber(deps.GameConfig.GLOBAL_WEATHER_INTERVAL) or 240)
		while true do
			task.wait(2)
			local now = math.floor(Workspace:GetServerTimeNow())
			if globalWeatherId ~= nil and globalEndsAt > 0 and now >= globalEndsAt then
				WeatherEventService.SetGlobalWeather(nil)
			elseif globalWeatherId == nil and now >= nextGlobalTriggerAt then
				local chosen = GLOBAL_WEATHER_IDS[math.random(1, #GLOBAL_WEATHER_IDS)]
				WeatherEventService.SetGlobalWeather(chosen, tonumber(deps.GameConfig.GLOBAL_WEATHER_DURATION) or 120)
			end
		end
	end)
end

return WeatherEventService
