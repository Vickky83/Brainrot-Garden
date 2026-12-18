---
name: roblox-luau
description: Modern Luau 2026 coding standards (--!strict, Luau type solver, game:GetService, task.*, early returns, Trove lifecycle cleanup, modular architecture without Knit) for Roblox Studio and Rojo/Selene/StyLua projects.
---

# Roblox Luau — Standards 2026 (`--!strict`)

## 1. Typage strict & syntaxe moderne
- Toujours placer `--!strict` en ligne 1 de chaque nouveau fichier `.luau`.
- Définir des `export type` explicites pour les contrats entre modules (`Context`, `SeedSpec`, `FireProfile`, `RigHandle`).
- Éviter `any` sauf à la frontière de `require` dynamiques ou de données sérialisées DataStore.
- Utiliser les expressions conditionnelles (`if cond then a else b`), l'interpolation de chaînes (`` `texte {var}` ``) et les **early returns** pour garder un niveau d'imbrication faible.

## 2. APIs moteur & conventions obligatoires
- Toujours récupérer les services avec `game:GetService("NomService")` en haut du fichier (`Players`, `ReplicatedStorage`, `RunService`, `TweenService`, `Workspace`, `CollectionService`). Ne jamais utiliser `game.Workspace` ou `wait()`.
- Utiliser la bibliothèque `task` (`task.spawn`, `task.defer`, `task.delay`, `task.wait`) plutôt que `spawn`, `delay`, `wait`.
- Pour les boucles par frame côté client : privilégier `RunService.RenderStepped` (caméra/visuels/Motor6D) ou `RunService.Heartbeat` (logique/physique) avec garde de distance (`Distance Culling`).
- Ne jamais modifier `Motor6D.Transform` sur un modèle dont le `Root` est `Anchored = true` et répliqué par le serveur sans désancrer les organes enfants (`Anchored = false`, `Massless = true`) et piloter `Motor6D.C0 = baseC0 * deltaCF`.

## 3. Gestion mémoire & cycle de vie (`Trove`)
- Chaque classe, panneau UI ou contrôleur VFX crée un `Trove.new()` (`ReplicatedStorage.Shared.Trove`) pour y attacher :
  - ses `RBXScriptConnection` (`trove:Connect(...)`),
  - ses instances temporaires / effets (`trove:Add(part)`),
  - ses `Tween` ou `task.spawn` annulables.
- Appeler `trove:Clean()` ou `trove:Destroy()` lors de la destruction du modèle ou fermeture définitive du composant → **zéro fuite mémoire**.

## 4. Architecture modulaire (Sans Knit)
- Pas de framework Knit (déprécié) : utiliser des `ModuleScript` Luau directs avec un léger orchestrateur (`GardenClient.luau` / `GardenServer.luau`) qui injecte les dépendances via une table `ctx` dans `.Init(ctx)`.
- Toujours valider le code avec `selene src/` et formater les nouveaux modules avec `stylua`.
