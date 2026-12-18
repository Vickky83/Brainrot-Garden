# Prompt Brouillon Rejeté 02 — Surcharge VFX & Illisible Mobile `800×360`

- **Statut :** ❌ **REJETÉ (Veto Charte Juice Niveau 4 & Mobile `800×360`)**
- **Cible initiale :** `SB_10_BossStomp_CoupDeJus_Orbes` / `SB_09_Labo_Greffe_Hybride`

## Prompt brouillon rejeté

```text
Ultra dramatic 12-panel tiny storyboard full of huge dense gray smoke clouds, blinding pure white impact flashes, massive neon shockwave domes covering the entire lane on every single shot, tiny 6pt text annotations, 2D smoke ParticleEmitters inside ViewportFrame, HUD badges scaling to 150%.
```

## Raisons exactes du rejet

1. **Illisible à `800×360` (Mobile) :** `12` micro-panneaux et du texte `6pt` deviennent une bouillie illisible sur un écran `800×360`.
2. **Interdits absolus de la Charte Niveau 4 (`CHARTE §5`) :**
   - Fumée opaque grise cachant les zombies et le terrain.
   - `ShockRing` spammé sur les tirs normaux (`allowGroundRingNormalShot = false` obligatoire).
   - Flash blanc pur `(1,1,1)` fatigant.
   - `ParticleEmitter` dans `ViewportFrame` (non rendu par Roblox !).
   - Pulse HUD à `150 %` (`> 1.26×` interdit, déborde sur mobile).
