---
name: roblox-brainrot-garden
description: Project-specific engineering playbook for Brainrot Garden (Jardin1212): workspace layout, 6-organ PlantAssembler v4 & Motor6D.C0 Slerp animations, MCP Studio verification, and French documentation rules.
---

# Brainrot Garden (`Jardin1212`) — Guide Technique Projet

## 1. Identifiants & Arborescence
- **Place Roblox :** `Jardin1212` (`placeId: 134785016459221`, `universeId: 10786076731`, `creatorUserId: 1707725392`).
- **Disque ↔ Studio (`default.project.json`) :**
  - `src/shared/` → `ReplicatedStorage.Shared` (`GameConfig`, `GeneticsSystem`, `AssetRegistry`, `PlantAssembler`, `PlantAnimationClips`, `Trove`, futur `UIThemeAssets`).
  - `src/server/` → `ServerScriptService` (`GardenServer.luau`) + `Modules` (`CombatEngine`, `PlotManager`, `ProfileStore`, `GeneticsService`, `QuestService`, `BossService`, `LeaderboardService`, `StealSeedService`, `WeatherEventService`, `WeedFarmService`, `WorldBuilder`).
  - `src/client/` → `StarterPlayer.StarterPlayerScripts` (`GardenClient.luau`) + `Modules` (`PlantAnimationController`, `MachineUI`, `OrganViewportPreview`, `RetentionUI`, `ShopUI`, `CodexUI`, `QuestsUI`, `PlotInteraction`, `VisualFXController`, etc.).
- **Commentaires :** ajouter systématiquement des commentaires explicatifs en français dans chaque nouveau module créé.

## 2. Règles 3D & Animations v4 (Critique)
- Correspondance `1 Gène = 1 Organe` : `Base` (Rendement), `Stem` (Vitalité), `Core` (Dégâts), `Limbs` (Cadence), `Head` (Élément), `Hat` (TraitSpécial).
- Hiérarchie `Motor6D` canonique : `Root → Base → Stem → Limbs / Core → Head → Hat` (`Head` enfant de `Core` pour garder les lunettes MLG verrouillées).
- **Règle d'or `Motor6D` sur modèles serveur :** `AssetRegistry.NormalizeModel` doit laisser `Organ_*` **désancrés** (`Anchored = false, Massless = true`) et ne garder `Anchored = true` que sur `Root` quand `IsMotor6DRigged == true` ; côté client `PlantAnimationController` attend `GrowDone == true` et anime `j.C0 = baseC0[slot] * finalCF` à 60 FPS.
- Priorité hybride de tir : `Limbs` armés (`CactusTungTung`, `ChampiAcide`, `BombaBrainrot`) > `Core`.

## 3. Outils & Checklist QA
- Avant toute modification API Roblox avancée, appeler `list_roblox_skills` + `get_best_practices` sur le MCP `Roblox_Studio`.
- Linter localement avec `selene src/`, formater les nouveaux scripts avec `stylua`.
- Vérifier toute modification dans Studio par Playtest (`0` erreur Lua de gameplay dans `get_console_output`), capture `screen_capture` inspectée visuellement et `save_place`.
- À la fin d'une étape validée : mettre à jour le sous-plan actif (`docs/plans/`), `PLAN_50_ETAPES_BRAINROT_GARDEN.md`, `SESSION_HANDOFF.md` et synchroniser sur Google Drive (`gdrive mutate update`).
