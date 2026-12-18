# Prompt Brouillon Rejeté 03 — Poses Statiques (« Statue ») & Rig Cassé

- **Statut :** ❌ **REJETÉ (Veto Juge Beauté/Personnalité & Agent Technique)**
- **Cible initiale :** `SB_05_MaisPopcorn` / `SB_07_ZombieBasique`

## Prompt brouillon rejeté

```text
6-panel storyboard showing stiff vertical T-pose characters standing straight at 0 degrees with symmetrical arms and straight knees, instant snap attack with 0s anticipation, floating 3D glasses detached from the corn head, zombie breaking into detached mannequin cubes on death and vanishing immediately.
```

## Raisons exactes du rejet

1. **Veto Juge Beauté/Personnalité (« Statue mécanique ») :** aucune ligne d'action, zéro asymétrie sur le zombie (`gw1-10`/`gw1-11` violés), aucune anticipation (`0.055 s`), aucune vibration de vie en Idle.
2. **Veto Technique `LOCKED_HEAD_SPECIES` :** détacher les lunettes 3D du `Core` de `MaisPopcorn` provoque un glissement visuel inacceptable (`Head` doit rester verrouillé enfant de `Core`).
3. **Veto Technique `17` os continu & `ZDeath` :** un zombie découpé en cubes mannequin ou qui disparaît sèchement sans `ZDeath` + shrink-pop `0.18 s` viole le contrat `ZombieBasique_final.blend` et la Charte §2.4.
