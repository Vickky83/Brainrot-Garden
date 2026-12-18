---
name: roblox-networking-security
description: Roblox client-server security, anti-exploit validation, per-player rate limiting, DataStore safety, and 20-player visual network budgeting (UnreliableRemoteEvent, proximity filtering <=95 studs, micro-batching).
---

# Roblox Networking & Anti-Exploit (20 Joueurs)

## 1. Zéro confiance envers le client
- Le client n'envoie **jamais** de montants, dégâts, raretés ou stats — uniquement des identifiants d'intention (`plotId`, `row`, `col`, `seedKey`, `actionKind`).
- Le serveur vérifie systématiquement :
  1. Type strict de chaque argument (`type(x) == "string"`, `math.floor` / `x == x` pour rejeter `NaN` et `inf`).
  2. Propriété effective (`plot.owner == player`, `state.gameOver == false`).
  3. Cooldown / **Rate-Limit par joueur et par Remote** (`actionTimestamps[player][remoteName]`).
  4. Solde suffisant et invariants métier avant toute déduction (`cash`, `organParts`, `maxCustomSeeds`).

## 2. Budget Réseau 20 Joueurs (`< 2 Ko/s` / joueur pour le visuel)
Pour toute réplication purement visuelle (animations de tir/morsure, VFX, orbes) :
1. Toujours passer par un **`UnreliableRemoteEvent`** (jamais un `RemoteEvent` fiable qui bloquerait achats ou vagues en cas de perte de paquets).
2. **Filtrage de proximité serveur (`<= 95` studs)** autour de la parcelle source : ne jamais appeler `FireAllClients()` pour un effet local à une parcelle.
3. **Micro-batching (`~0.06 s`) :** regrouper plusieurs tirs d'une même salve ou frame dans une petite table d'événements compacts (`{ m = model, a = "Shoot", c = burstCount }`).

## 3. DataStore & Sauvegardes RTBF
- Conserver `schemaVersion` explicite et migrations additives non destructives.
- Ne jamais écraser un profil en cas d'échec de chargement (`save protection active` lorsque `StudioAccessToApisNotAllowed` ou erreur 502).
- Nettoyer toutes les références joueur dans `Players.PlayerRemoving` (`ProfileStore`, tâches, files réseau).
