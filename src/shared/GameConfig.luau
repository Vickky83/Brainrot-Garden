--!strict
--[[
	================================================================================
	GameConfig.luau — Façade Configuration Centrale (6 Catalogues Modulaires)
	================================================================================
	Rôle dans Brainrot Garden :
	  - Préserve 100 % de l'API historique et des types exportés de `GameConfig`
	    en ré-exportant de façon transparente les 6 catalogues thématiques :
	      1. `ConfigPlants`              : 21 plantes, synergies & Coup de Jus.
	      2. `ConfigZombiesAndWaves`     : 25 zombies, mutations, vagues & contres.
	      3. `ConfigWeeds`               : 10 Herbes Criardes, alias & combo.
	      4. `ConfigShopAndWeather`      : boutique, outils, météos & cosmétiques.
	      5. `ConfigQuestsAndArena`      : quêtes UTC, succès & Arène.
	      6. `ConfigEconomyAndRetention` : grille, économie, Rebirth, hors-ligne, 7j.
	================================================================================
]]

local ConfigPlants = require(script.Parent:WaitForChild("ConfigPlants"))
local ConfigEconomyAndRetention = require(script.Parent:WaitForChild("ConfigEconomyAndRetention"))
local ConfigZombiesAndWaves = require(script.Parent:WaitForChild("ConfigZombiesAndWaves"))
local ConfigWeeds = require(script.Parent:WaitForChild("ConfigWeeds"))
local ConfigShopAndWeather = require(script.Parent:WaitForChild("ConfigShopAndWeather"))
local ConfigQuestsAndArena = require(script.Parent:WaitForChild("ConfigQuestsAndArena"))

export type ZoneTierInfo = ConfigEconomyAndRetention.ZoneTierInfo
export type PlantRole = ConfigPlants.PlantRole
export type PlantConfig = ConfigPlants.PlantConfig
export type ZombieConfig = ConfigZombiesAndWaves.ZombieConfig
export type ZombieMutationConfig = ConfigZombiesAndWaves.ZombieMutationConfig
export type WeedConfig = ConfigWeeds.WeedConfig
export type WaveDefinition = ConfigZombiesAndWaves.WaveDefinition
export type OfflineArmySummary = ConfigEconomyAndRetention.OfflineArmySummary
export type ZombieCounterAdvice = ConfigZombiesAndWaves.ZombieCounterAdvice

local GameConfig: { [string]: any } = {}

local function mergeCatalog(catalog: { [string]: any })
	for k, v in pairs(catalog) do
		GameConfig[k] = v
	end
end

mergeCatalog(ConfigEconomyAndRetention)
mergeCatalog(ConfigPlants)
mergeCatalog(ConfigZombiesAndWaves)
mergeCatalog(ConfigWeeds)
mergeCatalog(ConfigShopAndWeather)
mergeCatalog(ConfigQuestsAndArena)

return GameConfig
