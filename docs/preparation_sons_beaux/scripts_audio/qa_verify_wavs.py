#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
================================================================================
qa_verify_wavs.py — Audit QA Automatisé & Preuve d'Intégrité SHA-256 (Gate 1)
================================================================================
Rôle dans la refonte sonore isolée (Brainrot Garden) :
  - Vérifie l'intégrité stricte du dépôt principal via `baseline_sha256.json`
    (5 763 fichiers inchangés octet pour octet, zéro nouveau fichier dans les
    dossiers protégés, zéro modification post-baseline dans les dossiers de
    préparation préexistants).
  - Audite tous les prototypes `.wav` générés dans `prototypes_audio/` :
      * Volume minimal : >= 48 fichiers (>= 26 en F01..F05, >= 22 en F06..F10)
      * Format RIFF/PCM : 44 100 Hz, 16-bit signé, Mono obligatoire sur F01..F05 & F07
      * Dynamique : crête dans [-3.05, -0.95] dBFS, 0 échantillon écrêté, |DC| < 0.002
      * Lisibilité mobile : ratio d'énergie dans la bande 300 Hz–4 000 Hz (FFT)
      * Unicité : 100 % de hachages SHA-256 fichier & PCM distincts
      * Continuité des boucles (`*Loop*.wav`) : discontinuité < 0.01 et durée
        exacte 4.000 s ± 0.005 s sur la boucle retenue `F07_*Loop4s*.wav`
  - Vérifie (en mode complet par défaut) la complétude documentaire, les copies
    de référence, les bannières `-- NON APPLIQUÉ`, la parité 100 % des clés
    sonores et des `.wav`, les 13 champs de fiches, les citations Garden Warfare
    (`SOURCES.md` #1..#44), la mention `N/A` Nano Banana 3 et l'inventaire en
    4 parties de la section 10.
  - Exporte les métriques détaillées dans `prototypes_audio/qa_report.json`.

Utilisation (Python de Blender 5.3) :
  - Vague 1 (audio + baseline uniquement) :
      python.exe qa_verify_wavs.py --stage wavs-only
  - Gate 1 complet (défaut) :
      python.exe qa_verify_wavs.py
================================================================================
"""

from __future__ import annotations

import argparse
import datetime
import hashlib
import json
import math
import os
import pathlib
import re
import sys
import unicodedata
import wave
from typing import Any

import numpy as np


# Chemin par défaut du manifeste SHA-256 généré avant toute action (5 763 fichiers)
DEFAULT_BASELINE_PATH = pathlib.Path(
    r"C:\Users\steve\.gemini\antigravity\scratch\teamwork"
    r"\cfae51e1-6d9d-4a3d-b7c2-d4ff0e43de7e\.agents\teamwork"
    r"\messages\1d4df456-0ab5-4eaa-8510-0f11b0572118\baseline_sha256.json"
)

# Horodatage de référence du manifeste (2026-12-18T00:32:55Z)
BASELINE_FALLBACK_UTC_TS = 1797553975.516466

# Portées protégées devant rester strictement exemptes de tout fichier imprévu
PROTECTED_DIRS = [
    "src",
    "assets",
    "blender",
    "docs/plans",
    "PvZ-Garden-Warfare-references-sons-Brainrot-Garden",
]

# Fichier dotfile préexistant ignoré par le scanner PowerShell initial (créé le 15/12/2026)
KNOWN_PREEXISTING_ROOT_DOTFILES = {".styluaignore"}

# Dossiers de préparation préexistants hors baseline : aucune modification post-baseline tolérée
PREEXISTING_PREP_DIRS = [
    "docs/preparation_10_herbes_criardes",
    "docs/preparation_15_plantes",
    "docs/preparation_15_zombies",
]

# Correspondance exacte des 7 copies de référence obligatoires
REFERENCE_COPIES_MAP = {
    "copies_reference/src_shared_AudioConfig.luau": "src/shared/AudioConfig.luau",
    "copies_reference/src_client_AudioManager.luau": "src/client/modules/AudioManager.luau",
    "copies_reference/src_client_SettingsUI.luau": "src/client/modules/SettingsUI.luau",
    "copies_reference/src_shared_JuiceConfig.luau": "src/shared/JuiceConfig.luau",
    "copies_reference/src_client_VFXManager.luau": "src/client/modules/VFXManager.luau",
    "copies_reference/docs_CATALOGUE_SONS_FUTURS_BRAINROT_GARDEN.md": "docs/CATALOGUE_SONS_FUTURS_BRAINROT_GARDEN.md",
    "copies_reference/docs_CHARTE_JUICE_VFX_ANIMATIONS.md": "docs/CHARTE_JUICE_VFX_ANIMATIONS.md",
}

# Propositions Luau isolées (ne doivent jamais être appliquées au jeu)
NON_APPLIED_DRAFTS = [
    "propositions_code_non_appliquees/AudioConfig_PropositionRefonte.luau",
    "propositions_code_non_appliquees/AudioManager_PropositionHooks.luau",
    "propositions_code_non_appliquees/VFXManager_PropositionJuiceAudio.luau",
]

# Livrables Markdown requis dans `docs/preparation_sons_beaux/`
REQUIRED_TOP_DOCS = [
    "README_MORNING_REVIEW.md",
    "00_INDEX_DOSSIER_ET_PROCEDURE_SUPPRESSION.md",
    "01_RESUME_EXECUTIF.md",
    "02_CANDIDATES_PAR_FAMILLE_SYNTHESE.md",
    "03_PROTOTYPES_AUDIO_ET_QA.md",
    "04_RAPPORTS_CRITIQUE_JUGE_TECHNIQUE.md",
    "05_CANDIDATES_RETENUES.md",
    "06_CANDIDATES_REJETEES_ARCHIVES.md",
    "07_TABLE_VOLUMES_PRIORITES_VOIX.md",
    "08_PLAN_INTEGRATION_ETAPE_PAR_ETAPE.md",
    "09_RISQUES_ET_POINTS_VICTORIA.md",
    "10_CONFIRMATION_AUCUNE_MODIFICATION_JEU.md",
]

REQUIRED_FAMILY_DOCS = [
    "familles/F01_Plantes.md",
    "familles/F02_Pilotes_7.md",
    "familles/F03_Zombies.md",
    "familles/F04_Herbes_Criardes.md",
    "familles/F05_Recompenses.md",
    "familles/F06_Labo.md",
    "familles/F07_Coup_De_Jus_4s.md",
    "familles/F08_UI.md",
    "familles/F09_Ambiance_Musique.md",
    "familles/F10_Frutiger_Aero.md",
]

# Couvertures métier obligatoires (SPEC.md §2.1)
REQUIRED_PILOTS_F02 = [
    "RafflesiaToxique",
    "PimentTurbo",
    "BambouSniper",
    "DioneeCroqueuse",
    "MaisPopcorn",
    "LotusCristal",
    "ZombieBasique",
]

REQUIRED_WEEDS_F04 = [
    "Paniquille",
    "PitiePousse",
    "RonflHerbe",
    "RougiPousse",
    "RigolHerbe",
    "RonceRage",
    "CramponPousse",
    "ChocRacine",
    "DivaFleur",
    "TruffeRoi",
]

REQUIRED_WEED_ALIASES_F04 = [
    "HerbeHurlante",
    "RonceBrainrot",
    "MandragoreDoree",
    "TruffeSkibidi",
]

REQUIRED_JUICE_KEYS_F07 = [
    "Juice_GaugeFull",
    "Juice_Activate",
    "Juice_Loop4s",
    "Juice_End",
]

# Rôles de la concurrence multi-agents (SPEC.md §2.2)
REQUIRED_COMPETITION_ROLES = [
    ("Agent A", r"\bagent\s*a\b"),
    ("Agent B", r"\bagent\s*b\b"),
    ("Agent Critique", r"\bcritique\b"),
    ("Agent Juge", r"\bjuge\b"),
    ("Agent Technique", r"\btechnique\b"),
    ("Coordinateur", r"\bcoordinateur\b"),
]

# 13 champs obligatoires par fiche candidate (SPEC.md §2.3)
REQUIRED_13_FIELDS = [
    ("1. Intention et personnalité", r"intention\s+et\s+personnalit"),
    ("2. Description précise du son", r"description\s+pr[eé]cise"),
    ("3. Durée, attaque, decay, pitch, variation", r"dur[eé]e.*attaque.*decay|attaque.*decay.*pitch"),
    ("4. Couches sonores", r"couches?\s+sonores?"),
    ("5. Volume relatif et priorité", r"volume\s+relatif.*priorit"),
    ("6. Distance 3D, rolloff, max voix", r"distance\s*3d.*rolloff|rolloff.*voix"),
    ("7. Synchronisation recommandée anim/VFX", r"synchronisation\s+recommand[eé]e"),
    ("8. Prototype audio .wav isolé", r"prototype\s+audio"),
    ("9. Verdict critique zone par zone", r"verdict\s+critique"),
    ("10. Verdict juge beauté/fun", r"verdict\s+juge"),
    ("11. Verdict technique", r"verdict\s+technique"),
    ("12. Candidate retenue & justification", r"candidate\s+retenue"),
    ("13. Plan d'intégration futur fichier par fichier", r"plan\s+d['’]int[eé]gration"),
]


def normalize_text_for_match(text: str) -> str:
    """Normalise les accents et espaces pour des recherches documentaires fiables."""
    decomposed = unicodedata.normalize("NFKD", text)
    ascii_ish = "".join(ch for ch in decomposed if not unicodedata.combining(ch))
    return ascii_ish.lower()


def sha256_file(path: pathlib.Path) -> str:
    """Calcule le SHA-256 hexadécimal d'un fichier par blocs de 1 Mio."""
    h = hashlib.sha256()
    with path.open("rb") as f:
        while True:
            chunk = f.read(1048576)
            if not chunk:
                break
            h.update(chunk)
    return h.hexdigest()


# ==============================================================================
# 1. Preuve d'intégrité SHA-256 Zéro-Mutation
# ==============================================================================
def verify_baseline_integrity(
    repo_root: pathlib.Path, baseline_path: pathlib.Path
) -> dict[str, Any]:
    """Vérifie les 5 763 fichiers de la baseline, les portées protégées et les prépas."""
    result: dict[str, Any] = {
        "pass": False,
        "baseline_manifest": str(baseline_path),
        "expected_file_count": 0,
        "verified_unchanged": 0,
        "modified_files": [],
        "missing_files": [],
        "unexpected_new_files_in_protected_scopes": [],
        "post_baseline_changes_in_preexisting_prep_dirs": [],
        "errors": [],
    }

    if not baseline_path.is_file():
        result["errors"].append(f"Manifeste baseline introuvable : {baseline_path}")
        return result

    try:
        manifest = json.loads(baseline_path.read_text(encoding="utf-8"))
    except Exception as exc:
        result["errors"].append(f"Impossible de lire baseline_sha256.json : {exc}")
        return result

    baseline_files: dict[str, str] = manifest.get("files", {})
    expected_count = int(manifest.get("file_count", len(baseline_files)))
    result["expected_file_count"] = expected_count

    if len(baseline_files) != expected_count:
        result["errors"].append(
            f"Incohérence file_count ({expected_count}) vs len(files) ({len(baseline_files)})"
        )

    baseline_ts = max(baseline_path.stat().st_mtime, BASELINE_FALLBACK_UTC_TS)

    # 1a. Vérification octet par octet des 5 763 fichiers attendus
    modified: list[str] = []
    missing: list[str] = []
    verified = 0
    for rel_key, expected_hash in baseline_files.items():
        rel_path = pathlib.Path(*rel_key.replace("\\", "/").split("/"))
        target = repo_root / rel_path
        if not target.is_file():
            missing.append(rel_key)
            continue
        actual_hash = sha256_file(target)
        if actual_hash.lower() != expected_hash.lower():
            modified.append(rel_key)
        else:
            verified += 1

    result["verified_unchanged"] = verified
    result["modified_files"] = modified
    result["missing_files"] = missing

    # 1b. Scan des portées protégées contre tout fichier ajouté hors baseline
    baseline_keys_norm = {k.replace("\\", "/").lower() for k in baseline_files.keys()}
    unexpected: list[str] = []

    for scope in PROTECTED_DIRS:
        scope_dir = repo_root / scope
        if not scope_dir.exists():
            result["errors"].append(f"Dossier protégé manquant : {scope}")
            continue
        for fpath in scope_dir.rglob("*"):
            if fpath.is_file():
                rel_unix = fpath.relative_to(repo_root).as_posix()
                if rel_unix.lower() not in baseline_keys_norm:
                    unexpected.append(rel_unix)

    # Fichiers à la racine du dépôt (non-dossiers)
    for item in repo_root.iterdir():
        if item.is_file():
            rel_unix = item.name
            if rel_unix.lower() not in baseline_keys_norm:
                if rel_unix in KNOWN_PREEXISTING_ROOT_DOTFILES:
                    st = item.stat()
                    if st.st_mtime > baseline_ts + 1.0:
                        unexpected.append(f"{rel_unix} (modifié après baseline)")
                else:
                    unexpected.append(rel_unix)

    result["unexpected_new_files_in_protected_scopes"] = sorted(unexpected)

    # 1c. Vérification horodatage des dossiers de préparation préexistants
    prep_violations: list[str] = []
    for prep_rel in PREEXISTING_PREP_DIRS:
        prep_dir = repo_root / prep_rel
        if not prep_dir.exists():
            continue
        for fpath in prep_dir.rglob("*"):
            if fpath.is_file():
                st = fpath.stat()
                if st.st_mtime > baseline_ts + 1.0 or st.st_ctime > baseline_ts + 1.0:
                    prep_violations.append(
                        f"{fpath.relative_to(repo_root).as_posix()} "
                        f"(mtime={datetime.datetime.fromtimestamp(st.st_mtime, tz=datetime.timezone.utc).isoformat()})"
                    )

    result["post_baseline_changes_in_preexisting_prep_dirs"] = sorted(prep_violations)

    if modified:
        result["errors"].append(f"{len(modified)} fichier(s) baseline modifié(s)")
    if missing:
        result["errors"].append(f"{len(missing)} fichier(s) baseline manquant(s)")
    if unexpected:
        result["errors"].append(
            f"{len(unexpected)} nouveau(x) fichier(s) imprévu(s) dans les portées protégées"
        )
    if prep_violations:
        result["errors"].append(
            f"{len(prep_violations)} fichier(s) modifié(s)/créé(s) post-baseline dans preparation_*"
        )

    result["pass"] = len(result["errors"]) == 0
    return result


# ==============================================================================
# 2. Audit Audio `.wav` (prototypes_audio/*.wav)
# ==============================================================================
def extract_family_tag(filename: str) -> str:
    """Extrait le code famille `F01`..`F10` depuis le nom du fichier `.wav`."""
    m = re.match(r"^(F(?:0[1-9]|10))_", filename)
    return m.group(1) if m else "UNKNOWN"


def is_subbass_exempt(filename: str) -> bool:
    """Détermine si un fichier est explicitement un effet sub-basse (exemption <15% mid)."""
    lower = filename.lower()
    return any(tok in lower for tok in ("sub", "stomp", "rumble", "bass", "thud"))


def is_rejected_prototype(
    filename: str, retained_wavs_from_docs: set[str] | None = None
) -> bool:
    """Détermine si un `.wav` est un prototype explicitement rejeté / veto R1."""
    lower = pathlib.Path(filename).stem.lower()
    if any(tok in lower for tok in ("rejete", "rejected", "veto")):
        return True
    if retained_wavs_from_docs is not None and filename not in retained_wavs_from_docs:
        return True
    return False


def audit_single_wav(
    wav_path: pathlib.Path, retained_wavs_from_docs: set[str] | None = None
) -> dict[str, Any]:
    """Audite un fichier `.wav` (en-tête RIFF/PCM, dynamique, spectre, boucle)."""
    fname = wav_path.name
    family = extract_family_tag(fname)
    entry: dict[str, Any] = {
        "filename": fname,
        "family": family,
        "size_bytes": wav_path.stat().st_size,
        "sha256": sha256_file(wav_path),
        "pcm_sha256": None,
        "channels": None,
        "sample_rate": None,
        "sampwidth_bytes": None,
        "nframes": None,
        "duration_sec": None,
        "peak_norm": None,
        "peak_dbfs": None,
        "clipped_samples": None,
        "dc_offset": None,
        "midband_300_4000_ratio": None,
        "sub_lt100_ratio": None,
        "harsh_2500_5000_ratio": None,
        "spectral_centroid_hz": None,
        "is_loop": "loop" in wav_path.stem.lower(),
        "loop_discontinuity": None,
        "loop_window_diff": None,
        "mobile_midband_flagged": False,
        "pass": False,
        "errors": [],
        "warnings": [],
    }

    # Vérification stricte de l'en-tête RIFF/WAVE
    try:
        with wav_path.open("rb") as raw_f:
            header = raw_f.read(12)
        if len(header) < 12 or header[0:4] != b"RIFF" or header[8:12] != b"WAVE":
            entry["errors"].append("En-tête RIFF/WAVE invalide")
            return entry

        with wave.open(str(wav_path), "rb") as wf:
            nchannels = wf.getnchannels()
            sampwidth = wf.getsampwidth()
            framerate = wf.getframerate()
            nframes = wf.getnframes()
            comptype = wf.getcomptype()
            raw_frames = wf.readframes(nframes)
    except Exception as exc:
        entry["errors"].append(f"Erreur lecture WAV : {exc}")
        return entry

    entry["channels"] = nchannels
    entry["sample_rate"] = framerate
    entry["sampwidth_bytes"] = sampwidth
    entry["nframes"] = nframes
    duration = nframes / float(framerate) if framerate > 0 else 0.0
    entry["duration_sec"] = round(duration, 6)

    if comptype != "NONE":
        entry["errors"].append(f"Compression non-PCM interdite : {comptype}")
    if framerate != 44100:
        entry["errors"].append(f"Fréquence invalide : {framerate} Hz (attendu 44100 Hz)")
    if sampwidth != 2:
        entry["errors"].append(f"Profondeur invalide : {sampwidth * 8}-bit (attendu 16-bit)")
    if nframes <= 0 or len(raw_frames) < nframes * nchannels * 2:
        entry["errors"].append("Aucun échantillon PCM valide")
        return entry

    if family in {"F01", "F02", "F03", "F04", "F05", "F07"} and nchannels != 1:
        entry["errors"].append(f"Mono obligatoire sur {family} (trouvé {nchannels} ch)")
    elif nchannels not in (1, 2):
        entry["errors"].append(f"Nombre de canaux invalide : {nchannels}")

    if family == "UNKNOWN":
        entry["errors"].append("Préfixe famille manquant (attendu F01_..F10_)")

    # Décodage int16 little-endian
    samples_1d = np.frombuffer(raw_frames[: nframes * nchannels * 2], dtype="<i2")
    entry["pcm_sha256"] = hashlib.sha256(samples_1d.tobytes()).hexdigest()
    samples = samples_1d.reshape(-1, nchannels)

    samples_i32 = samples.astype(np.int32)
    abs_i32 = np.abs(samples_i32)
    max_abs = int(np.max(abs_i32))
    clipped = int(np.sum(abs_i32 >= 32767))
    peak_norm = max_abs / 32767.0
    peak_dbfs = 20.0 * math.log10(peak_norm) if peak_norm > 0 else -120.0

    # Normalisation float [-1.0, 1.0]
    x = samples.astype(np.float64) / 32767.0
    dc_per_ch = np.abs(np.mean(x, axis=0))
    dc_max = float(np.max(dc_per_ch))

    entry["peak_norm"] = round(peak_norm, 6)
    entry["peak_dbfs"] = round(peak_dbfs, 4)
    entry["clipped_samples"] = clipped
    entry["dc_offset"] = round(dc_max, 6)

    if clipped > 0:
        entry["errors"].append(f"Écrêtage détecté : {clipped} échantillon(s) >= 32767")
    if not (-3.05 <= peak_dbfs <= -0.95):
        entry["errors"].append(
            f"Crête hors plage [-3.05, -0.95] dBFS : {peak_dbfs:.2f} dBFS"
        )
    if dc_max >= 0.002:
        entry["errors"].append(f"Offset DC trop élevé : {dc_max:.6f} (seuil < 0.002)")

    # Analyse spectrale sur signal mono (moyenne des canaux si stéréo)
    x_mono = np.mean(x, axis=1)
    spec = np.fft.rfft(x_mono)
    freqs = np.fft.rfftfreq(len(x_mono), d=1.0 / float(framerate))
    power = np.abs(spec) ** 2
    total_power = float(np.sum(power[freqs > 0])) if np.any(freqs > 0) else 0.0

    if total_power <= 1e-12:
        entry["errors"].append("Signal silencieux (énergie AC nulle)")
    else:
        mid_mask = (freqs >= 300.0) & (freqs <= 4000.0)
        sub_mask = (freqs > 0.0) & (freqs < 100.0)
        harsh_mask = (freqs >= 2500.0) & (freqs <= 5000.0)

        mid_ratio = float(np.sum(power[mid_mask]) / total_power)
        sub_ratio = float(np.sum(power[sub_mask]) / total_power)
        harsh_ratio = float(np.sum(power[harsh_mask]) / total_power)
        centroid = float(np.sum(freqs * power) / np.sum(power))

        entry["midband_300_4000_ratio"] = round(mid_ratio, 4)
        entry["sub_lt100_ratio"] = round(sub_ratio, 4)
        entry["harsh_2500_5000_ratio"] = round(harsh_ratio, 4)
        entry["spectral_centroid_hz"] = round(centroid, 2)

        if mid_ratio < 0.15:
            entry["mobile_midband_flagged"] = True
            msg = (
                f"Présence médium mobile (300-4000 Hz) faible : "
                f"{mid_ratio * 100:.1f}% (< 15%)"
            )
            if is_subbass_exempt(fname):
                entry["warnings"].append(f"{msg} [exemption sub-basse]")
            elif is_rejected_prototype(fname, retained_wavs_from_docs):
                entry["warnings"].append(
                    f"{msg} [prototype rejeté/veto R1 — signalé en QA sans bloquer]"
                )
            else:
                entry["errors"].append(msg)

    # Continuité des boucles
    if entry["is_loop"]:
        boundary_diff = float(np.max(np.abs(x[-1] - x[0])))
        win = min(8, len(x) // 4)
        window_diff = (
            float(np.max(np.abs(np.mean(x[-win:], axis=0) - np.mean(x[:win], axis=0))))
            if win > 0
            else boundary_diff
        )
        entry["loop_discontinuity"] = round(boundary_diff, 6)
        entry["loop_window_diff"] = round(window_diff, 6)

        if boundary_diff >= 0.01:
            entry["errors"].append(
                f"Discontinuité de boucle >= 0.01 : |end - start| = {boundary_diff:.5f}"
            )

    entry["pass"] = len(entry["errors"]) == 0
    return entry


def audit_wav_corpus(
    prep_dir: pathlib.Path, retained_wavs_from_docs: set[str] | None = None
) -> dict[str, Any]:
    """Audite l'ensemble du dossier `prototypes_audio/`."""
    proto_dir = prep_dir / "prototypes_audio"
    result: dict[str, Any] = {
        "pass": False,
        "prototypes_dir": str(proto_dir),
        "total_wav_count": 0,
        "batch_f01_f05_count": 0,
        "batch_f06_f10_count": 0,
        "duplicate_file_sha256": [],
        "duplicate_pcm_sha256": [],
        "f07_loop4s_checked": [],
        "mobile_midband_flagged_files": [],
        "errors": [],
        "warnings": [],
        "files": [],
    }

    if not proto_dir.is_dir():
        result["errors"].append(f"Dossier prototypes_audio introuvable : {proto_dir}")
        return result

    wav_paths = sorted(proto_dir.glob("*.wav"))
    result["total_wav_count"] = len(wav_paths)

    file_hashes: dict[str, list[str]] = {}
    pcm_hashes: dict[str, list[str]] = {}
    f01_05 = 0
    f06_10 = 0
    f07_loop4s_entries: list[dict[str, Any]] = []

    for wp in wav_paths:
        info = audit_single_wav(wp, retained_wavs_from_docs=retained_wavs_from_docs)
        result["files"].append(info)

        fam = info["family"]
        if fam in {"F01", "F02", "F03", "F04", "F05"}:
            f01_05 += 1
        elif fam in {"F06", "F07", "F08", "F09", "F10"}:
            f06_10 += 1

        if info["sha256"]:
            file_hashes.setdefault(info["sha256"], []).append(info["filename"])
        if info["pcm_sha256"]:
            pcm_hashes.setdefault(info["pcm_sha256"], []).append(info["filename"])
        if info["mobile_midband_flagged"]:
            result["mobile_midband_flagged_files"].append(info["filename"])
        for w in info["warnings"]:
            result["warnings"].append(f"{info['filename']}: {w}")
        for e in info["errors"]:
            result["errors"].append(f"{info['filename']}: {e}")

        if re.match(r"^F07_.*Loop4s.*\.wav$", info["filename"], re.IGNORECASE):
            f07_loop4s_entries.append(info)

    result["batch_f01_f05_count"] = f01_05
    result["batch_f06_f10_count"] = f06_10

    if len(wav_paths) < 48:
        result["errors"].append(
            f"Nombre total de .wav insuffisant : {len(wav_paths)} (minimum 48)"
        )
    if f01_05 < 26:
        result["errors"].append(
            f"Nombre de .wav F01..F05 insuffisant : {f01_05} (minimum 26)"
        )
    if f06_10 < 22:
        result["errors"].append(
            f"Nombre de .wav F06..F10 insuffisant : {f06_10} (minimum 22)"
        )

    # Unicité stricte des empreintes fichier et PCM
    dup_file = [names for names in file_hashes.values() if len(names) > 1]
    dup_pcm = [names for names in pcm_hashes.values() if len(names) > 1]
    result["duplicate_file_sha256"] = dup_file
    result["duplicate_pcm_sha256"] = dup_pcm

    if dup_file:
        result["errors"].append(f"Doublons SHA-256 fichier détectés : {dup_file}")
    if dup_pcm:
        result["errors"].append(f"Doublons forme d'onde PCM détectés : {dup_pcm}")

    # Vérification durée exacte 4.000 s ± 0.005 s sur F07_*Loop4s*.wav retenu
    if not f07_loop4s_entries:
        result["errors"].append("Aucun fichier F07_*Loop4s*.wav trouvé pour la boucle 4 s")
    else:
        valid_retained_4s = 0
        for item in f07_loop4s_entries:
            dur = item["duration_sec"]
            is_4s_ok = dur is not None and abs(dur - 4.0) <= 0.005
            is_retained = (
                retained_wavs_from_docs is None
                or item["filename"] in retained_wavs_from_docs
            )
            result["f07_loop4s_checked"].append(
                {
                    "filename": item["filename"],
                    "duration_sec": dur,
                    "within_4s_tolerance": is_4s_ok,
                    "considered_retained": is_retained,
                }
            )
            if is_retained:
                if not is_4s_ok:
                    result["errors"].append(
                        f"{item['filename']}: durée boucle 4 s hors tolérance "
                        f"4.000 ± 0.005 s (mesurée : {dur} s)"
                    )
                else:
                    valid_retained_4s += 1
        if valid_retained_4s == 0:
            result["errors"].append(
                "Aucune boucle retenue F07_*Loop4s*.wav valide à 4.000 ± 0.005 s"
            )

    result["pass"] = len(result["errors"]) == 0
    return result


# ==============================================================================
# 3. Audit Documentation, Parité Clés & Complétude (Mode Gate 1 Complet)
# ==============================================================================
def strip_md_cell(cell: str) -> str:
    """Nettoie les marqueurs Markdown (`**`, `` ` ``, liens) d'une cellule de tableau."""
    s = cell.strip()
    s = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", s)
    s = s.replace("`", "").replace("**", "").replace("*", "")
    return s.strip()


def parse_markdown_tables(text: str) -> list[tuple[list[str], list[list[str]]]]:
    """Extrait tous les tableaux Markdown `(headers, rows)` d'un document."""
    lines = text.splitlines()
    tables: list[tuple[list[str], list[list[str]]]] = []
    i = 0
    while i < len(lines) - 1:
        line = lines[i].strip()
        next_line = lines[i + 1].strip()
        if "|" in line and re.match(r"^\|?[\s:\-|]+\|[\s:\-|]*$", next_line):
            headers = [strip_md_cell(c) for c in line.strip("|").split("|")]
            i += 2
            rows: list[list[str]] = []
            while i < len(lines):
                row_line = lines[i].strip()
                if "|" not in row_line or not row_line:
                    break
                cells = [strip_md_cell(c) for c in row_line.strip("|").split("|")]
                rows.append(cells)
                i += 1
            tables.append((headers, rows))
        else:
            i += 1
    return tables


def find_col_idx(headers: list[str], patterns: list[str]) -> int | None:
    """Trouve l'indice de colonne correspondant à l'un des motifs normalisés."""
    norm_headers = [normalize_text_for_match(h) for h in headers]
    for pat in patterns:
        for idx, h in enumerate(norm_headers):
            if re.search(pat, h):
                return idx
    return None


def extract_retained_keys_and_wavs_from_family(
    md_text: str,
) -> tuple[set[str], set[str], set[str]]:
    """
    Extrait d'un fichier `familles/F*.md` :
      - toutes les clés retenues (`Statut` = Retenu)
      - tous les `.wav` référencés dans le document
      - les `.wav` retenus (si présents dans les lignes Retenu)
    """
    all_wavs = set(re.findall(r"(F(?:0[1-9]|10)_[A-Za-z0-9_.-]+\.wav)", md_text))
    retained_keys: set[str] = set()
    retained_wavs: set[str] = set()

    for headers, rows in parse_markdown_tables(md_text):
        status_idx = find_col_idx(headers, [r"\bstatut\b", r"\bstatus\b", r"\bdecision\b"])
        key_idx = find_col_idx(
            headers,
            [
                r"\bcl[eé]\b",
                r"\bkey\b",
                r"sound\s*key",
                r"cl[eé]\s*son",
                r"identifiant",
            ],
        )
        wav_idx = find_col_idx(headers, [r"\bwav\b", r"prototype", r"fichier"])

        if status_idx is None or key_idx is None:
            continue

        for row in rows:
            if max(status_idx, key_idx) >= len(row):
                continue
            status_norm = normalize_text_for_match(row[status_idx])
            is_retained = (
                "retenu" in status_norm
                and "non retenu" not in status_norm
                and "rejet" not in status_norm
            )
            if not is_retained:
                continue

            key_cell = row[key_idx]
            for token in re.findall(r"\b([A-Za-z][A-Za-z0-9_]{2,})\b", key_cell):
                if "_" in token or token in REQUIRED_JUICE_KEYS_F07:
                    retained_keys.add(token)

            if wav_idx is not None and wav_idx < len(row):
                for w in re.findall(
                    r"(F(?:0[1-9]|10)_[A-Za-z0-9_.-]+\.wav)", row[wav_idx]
                ):
                    retained_wavs.add(w)
            else:
                # Chercher un `.wav` dans n'importe quelle cellule de la ligne retenue
                row_joined = " ".join(row)
                for w in re.findall(
                    r"(F(?:0[1-9]|10)_[A-Za-z0-9_.-]+\.wav)", row_joined
                ):
                    retained_wavs.add(w)

    return retained_keys, all_wavs, retained_wavs


def extract_keys_from_table_07(md_text: str) -> set[str]:
    """Extrait toutes les clés sonores de `07_TABLE_VOLUMES_PRIORITES_VOIX.md`."""
    keys: set[str] = set()
    for headers, rows in parse_markdown_tables(md_text):
        key_idx = find_col_idx(
            headers,
            [r"\bcl[eé]\b", r"\bkey\b", r"sound\s*key", r"identifiant"],
        )
        if key_idx is None:
            continue
        for row in rows:
            if key_idx >= len(row):
                continue
            for token in re.findall(r"\b([A-Za-z][A-Za-z0-9_]{2,})\b", row[key_idx]):
                if "_" in token:
                    keys.add(token)
    return keys


def extract_keys_from_audioconfig_draft(luau_text: str) -> set[str]:
    """Extrait les clés `SoundSpec` définies dans `AudioConfig_PropositionRefonte.luau`."""
    # Capture `key = "Nom_Cle"` (ignore `fallbackKey = "..."` grâce au lookbehind `\b`)
    keys = set(re.findall(r'\bkey\s*=\s*["\']([A-Za-z][A-Za-z0-9_]+)["\']', luau_text))
    if not keys:
        # Repli si les entrées utilisent `[ "Nom_Cle" ] = { ... }` ou `Nom_Cle = { ... }`
        keys = set(
            re.findall(
                r'^\s*([A-Z][A-Za-z0-9]+_[A-Za-z0-9_]+)\s*=\s*\{',
                luau_text,
                flags=re.MULTILINE,
            )
        )
    return keys


def check_13_fields_in_family_doc(rel_path: str, md_text: str) -> list[str]:
    """
    Vérifie la présence des 13 champs obligatoires dans chaque fiche candidate,
    ainsi qu'au niveau global du fichier de famille.
    """
    errors: list[str] = []
    norm_full = normalize_text_for_match(md_text)

    for label, pat in REQUIRED_13_FIELDS:
        if not re.search(pat, norm_full):
            errors.append(f"{rel_path}: champ obligatoire manquant ({label})")

    # Découpage par blocs de fiches si plusieurs sous-sections numérotées existent
    sections = re.split(r"(?m)^#{2,3}\s+", md_text)
    fiche_blocks = [
        sec
        for sec in sections
        if re.search(r"intention\s+et\s+personnalit", normalize_text_for_match(sec))
    ]
    for idx, block in enumerate(fiche_blocks, start=1):
        norm_block = normalize_text_for_match(block)
        title_line = block.splitlines()[0].strip() if block.splitlines() else f"Fiche {idx}"
        missing_in_block = [
            label for label, pat in REQUIRED_13_FIELDS if not re.search(pat, norm_block)
        ]
        if missing_in_block:
            errors.append(
                f"{rel_path} [{title_line}]: champs manquants dans la fiche : "
                + ", ".join(missing_in_block)
            )

    return errors


def audit_docs_and_key_parity(
    repo_root: pathlib.Path, prep_dir: pathlib.Path
) -> tuple[dict[str, Any], set[str] | None]:
    """Exécute toutes les vérifications documentaires et de parité de Gate 1."""
    result: dict[str, Any] = {
        "pass": False,
        "reference_copies_checked": 0,
        "non_applied_drafts_checked": 0,
        "top_docs_checked": 0,
        "family_docs_checked": 0,
        "wav_crossref": {
            "referenced_in_familles": 0,
            "actual_on_disk": 0,
            "missing_on_disk": [],
            "orphan_on_disk": [],
        },
        "sound_key_parity": {
            "familles_retained_count": 0,
            "table_07_count": 0,
            "audioconfig_draft_count": 0,
            "missing_in_07": [],
            "extra_in_07": [],
            "missing_in_audioconfig": [],
            "extra_in_audioconfig": [],
        },
        "errors": [],
    }

    # 3a. Vérification octet pour octet des 7 copies de référence
    copies_ok = 0
    for copy_rel, src_rel in REFERENCE_COPIES_MAP.items():
        copy_path = prep_dir / copy_rel
        src_path = repo_root / src_rel
        if not copy_path.is_file():
            result["errors"].append(f"Copie de référence manquante : {copy_rel}")
        elif not src_path.is_file():
            result["errors"].append(f"Fichier source manquant : {src_rel}")
        elif sha256_file(copy_path) != sha256_file(src_path):
            result["errors"].append(
                f"Copie non identique octet pour octet : {copy_rel} != {src_rel}"
            )
        else:
            copies_ok += 1
    result["reference_copies_checked"] = copies_ok

    # 3b. Vérification des 3 propositions Luau non appliquées
    drafts_ok = 0
    audioconfig_draft_text = ""
    for draft_rel in NON_APPLIED_DRAFTS:
        draft_path = prep_dir / draft_rel
        if not draft_path.is_file() or draft_path.stat().st_size == 0:
            result["errors"].append(f"Proposition Luau manquante ou vide : {draft_rel}")
            continue
        txt = draft_path.read_text(encoding="utf-8-sig")
        first_non_empty = next(
            (ln.strip() for ln in txt.splitlines() if ln.strip()), ""
        )
        if not first_non_empty.startswith("-- NON APPLIQUÉ"):
            result["errors"].append(
                f"Bannière `-- NON APPLIQUÉ` absente en tête de {draft_rel}"
            )
        else:
            drafts_ok += 1
        if draft_rel.endswith("AudioConfig_PropositionRefonte.luau"):
            audioconfig_draft_text = txt
    result["non_applied_drafts_checked"] = drafts_ok

    # 3c. Vérification des 12 documents Markdown principaux
    top_ok = 0
    top_texts: dict[str, str] = {}
    for doc_rel in REQUIRED_TOP_DOCS:
        doc_path = prep_dir / doc_rel
        if not doc_path.is_file() or doc_path.stat().st_size == 0:
            result["errors"].append(f"Livrable Markdown manquant ou vide : {doc_rel}")
        else:
            top_texts[doc_rel] = doc_path.read_text(encoding="utf-8-sig")
            top_ok += 1
    result["top_docs_checked"] = top_ok

    # 3d. Vérification des 10 fiches familles + parité `.wav` + clés retenues + GW + 13 champs
    fam_ok = 0
    all_referenced_wavs: set[str] = set()
    all_retained_wavs: set[str] = set()
    all_retained_keys: set[str] = set()
    veto_r2_found = False

    for fam_rel in REQUIRED_FAMILY_DOCS:
        fam_path = prep_dir / fam_rel
        if not fam_path.is_file() or fam_path.stat().st_size == 0:
            result["errors"].append(f"Fiche famille manquante ou vide : {fam_rel}")
            continue
        fam_ok += 1
        txt = fam_path.read_text(encoding="utf-8-sig")
        norm_txt = normalize_text_for_match(txt)

        # Clés retenues & `.wav`
        r_keys, ref_wavs, ret_wavs = extract_retained_keys_and_wavs_from_family(txt)
        if not r_keys:
            result["errors"].append(
                f"{fam_rel}: aucune clé retenue détectée (table avec colonnes Clé + Statut=Retenu requise)"
            )
        all_retained_keys.update(r_keys)
        all_referenced_wavs.update(ref_wavs)
        all_retained_wavs.update(ret_wavs)

        # Citations Garden Warfare SOURCES.md / #1..#44
        gw_nums = [int(n) for n in re.findall(r"#(\d{1,2})\b", txt)]
        valid_gw = [n for n in gw_nums if 1 <= n <= 44]
        if not valid_gw and "sources.md" not in norm_txt:
            result["errors"].append(
                f"{fam_rel}: aucune citation Garden Warfare (`SOURCES.md` / #1..#44)"
            )

        # Rôles concurrence multi-agents
        for role_name, role_pat in REQUIRED_COMPETITION_ROLES:
            if not re.search(role_pat, norm_txt):
                result["errors"].append(
                    f"{fam_rel}: rôle de concurrence manquant ({role_name})"
                )

        if re.search(r"\bveto\b", norm_txt) and re.search(
            r"\b(round\s*2|r2)\b", norm_txt
        ):
            veto_r2_found = True

        # 13 champs obligatoires
        result["errors"].extend(check_13_fields_in_family_doc(fam_rel, txt))

        # Couvertures spécifiques par famille
        if fam_rel.endswith("F02_Pilotes_7.md"):
            for pilot in REQUIRED_PILOTS_F02:
                if pilot.lower() not in txt.lower():
                    result["errors"].append(
                        f"F02_Pilotes_7.md: pilote obligatoire manquant ({pilot})"
                    )
        elif fam_rel.endswith("F04_Herbes_Criardes.md"):
            for weed in REQUIRED_WEEDS_F04:
                if weed.lower() not in txt.lower():
                    result["errors"].append(
                        f"F04_Herbes_Criardes.md: design validé manquant ({weed})"
                    )
            for alias in REQUIRED_WEED_ALIASES_F04:
                if alias.lower() not in txt.lower():
                    result["errors"].append(
                        f"F04_Herbes_Criardes.md: alias legacy manquant ({alias})"
                    )
        elif fam_rel.endswith("F07_Coup_De_Jus_4s.md"):
            for jkey in REQUIRED_JUICE_KEYS_F07:
                if jkey not in txt:
                    result["errors"].append(
                        f"F07_Coup_De_Jus_4s.md: clé Coup de Jus manquante ({jkey})"
                    )

    result["family_docs_checked"] = fam_ok

    if not veto_r2_found:
        doc04 = normalize_text_for_match(
            top_texts.get("04_RAPPORTS_CRITIQUE_JUGE_TECHNIQUE.md", "")
        )
        if not (re.search(r"\bveto\b", doc04) and re.search(r"\b(round\s*2|r2)\b", doc04)):
            result["errors"].append(
                "Aucun cycle VETO -> Round 2 (R2) documenté par l'Agent Juge"
            )

    # 3e. Parité `.wav` disques <-> `familles/F01..F10.md`
    proto_dir = prep_dir / "prototypes_audio"
    actual_wavs = (
        {p.name for p in proto_dir.glob("*.wav")} if proto_dir.is_dir() else set()
    )
    missing_wavs = sorted(all_referenced_wavs - actual_wavs)
    orphan_wavs = sorted(actual_wavs - all_referenced_wavs)
    result["wav_crossref"] = {
        "referenced_in_familles": len(all_referenced_wavs),
        "actual_on_disk": len(actual_wavs),
        "missing_on_disk": missing_wavs,
        "orphan_on_disk": orphan_wavs,
    }
    if missing_wavs:
        result["errors"].append(
            f"{len(missing_wavs)} .wav référencé(s) dans familles/ introuvable(s) : {missing_wavs[:10]}"
        )
    if orphan_wavs:
        result["errors"].append(
            f"{len(orphan_wavs)} .wav orphelin(s) non référencé(s) dans familles/ : {orphan_wavs[:10]}"
        )

    # 3f. Parité 100 % des clés sonores entre F01..F10, Section 07 et AudioConfig_PropositionRefonte
    keys_07 = extract_keys_from_table_07(
        top_texts.get("07_TABLE_VOLUMES_PRIORITES_VOIX.md", "")
    )
    keys_draft = extract_keys_from_audioconfig_draft(audioconfig_draft_text)

    missing_in_07 = sorted(all_retained_keys - keys_07)
    extra_in_07 = sorted(keys_07 - all_retained_keys)
    missing_in_ac = sorted(all_retained_keys - keys_draft)
    extra_in_ac = sorted(keys_draft - all_retained_keys)

    result["sound_key_parity"] = {
        "familles_retained_count": len(all_retained_keys),
        "table_07_count": len(keys_07),
        "audioconfig_draft_count": len(keys_draft),
        "missing_in_07": missing_in_07,
        "extra_in_07": extra_in_07,
        "missing_in_audioconfig": missing_in_ac,
        "extra_in_audioconfig": extra_in_ac,
    }

    if len(all_retained_keys) < 20:
        result["errors"].append(
            f"Trop peu de clés retenues extraites ({len(all_retained_keys)} < 20)"
        )
    if missing_in_07 or extra_in_07:
        result["errors"].append(
            f"Écart clés F01..F10 <-> Section 07 : manquantes={missing_in_07}, en_trop={extra_in_07}"
        )
    if missing_in_ac or extra_in_ac:
        result["errors"].append(
            f"Écart clés F01..F10 <-> AudioConfig_PropositionRefonte : manquantes={missing_in_ac}, en_trop={extra_in_ac}"
        )

    # 3g. Divulgation honnête Nano Banana 3 (R5) dans Section 03
    doc03_norm = normalize_text_for_match(
        top_texts.get("03_PROTOTYPES_AUDIO_ET_QA.md", "")
    )
    if "nano banana" not in doc03_norm or not re.search(r"\bn/a\b", doc03_norm):
        result["errors"].append(
            "03_PROTOTYPES_AUDIO_ET_QA.md doit indiquer explicitement Nano Banana 3 = N/A"
        )

    # 3h. Inventaire obligatoire en 4 parties dans Section 10
    doc10 = top_texts.get("10_CONFIRMATION_AUCUNE_MODIFICATION_JEU.md", "")
    doc10_norm = normalize_text_for_match(doc10)
    part_checks = [
        ("Partie 1 (fichiers principaux lus)", r"lus"),
        ("Partie 2 (copies de référence créées)", r"copies_reference|copies\s+de\s+r[eé]f[eé]rence"),
        ("Partie 3 (inventaire complet fichiers isolés)", r"inventaire|fichiers\s+isol[eé]s"),
        (
            "Partie 4 (procédure de suppression en 1 commande)",
            r"remove-item|rmdir|del\s|suppression",
        ),
    ]
    for part_name, pat in part_checks:
        if not re.search(pat, doc10_norm):
            result["errors"].append(
                f"10_CONFIRMATION_AUCUNE_MODIFICATION_JEU.md: {part_name} manquante"
            )

    result["pass"] = len(result["errors"]) == 0
    return result, (all_retained_wavs if all_retained_wavs else None)


# ==============================================================================
# Point d'entrée CLI
# ==============================================================================
def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description="Audit QA audio & intégrité SHA-256 pour Brainrot Garden (Gate 1)."
    )
    parser.add_argument(
        "--stage",
        choices=("full", "wavs-only"),
        default="full",
        help="Mode d'exécution : 'wavs-only' (Vague 1) ou 'full' (Gate 1 complet, défaut).",
    )
    parser.add_argument(
        "--baseline",
        type=pathlib.Path,
        default=DEFAULT_BASELINE_PATH,
        help="Chemin vers baseline_sha256.json.",
    )
    parser.add_argument(
        "--root",
        type=pathlib.Path,
        default=pathlib.Path(__file__).resolve().parents[3],
        help="Racine du dépôt Roblox.",
    )
    parser.add_argument(
        "--report",
        type=pathlib.Path,
        default=None,
        help="Chemin de sortie pour qa_report.json (défaut : prototypes_audio/qa_report.json).",
    )
    args = parser.parse_args(argv)

    repo_root = args.root.resolve()
    prep_dir = repo_root / "docs" / "preparation_sons_beaux"
    report_path = (
        args.report.resolve()
        if args.report is not None
        else (prep_dir / "prototypes_audio" / "qa_report.json")
    )

    print(f"=== QA Brainrot Garden Audio Isolation (stage={args.stage}) ===")
    print(f"Dépôt racine : {repo_root}")
    print(f"Dossier isolé : {prep_dir}")

    # 1. Intégrité Baseline SHA-256 (toujours exécutée)
    baseline_res = verify_baseline_integrity(repo_root, args.baseline)
    print(
        f"[1/3] Baseline SHA-256 : "
        f"{'PASS' if baseline_res['pass'] else 'FAIL'} "
        f"({baseline_res['verified_unchanged']}/{baseline_res['expected_file_count']} intacts)"
    )

    # 3 (pré-calculé en mode full pour identifier les .wav retenus F07_*Loop4s*)
    docs_res: dict[str, Any] | None = None
    retained_wavs: set[str] | None = None
    if args.stage == "full":
        docs_res, retained_wavs = audit_docs_and_key_parity(repo_root, prep_dir)

    # 2. Audit des `.wav`
    wav_res = audit_wav_corpus(prep_dir, retained_wavs_from_docs=retained_wavs)
    print(
        f"[2/3] Audio .wav QA    : "
        f"{'PASS' if wav_res['pass'] else 'FAIL'} "
        f"(total={wav_res['total_wav_count']}, "
        f"F01..F05={wav_res['batch_f01_f05_count']}, "
        f"F06..F10={wav_res['batch_f06_f10_count']})"
    )

    if docs_res is not None:
        print(
            f"[3/3] Docs & Parité    : "
            f"{'PASS' if docs_res['pass'] else 'FAIL'} "
            f"(clés retenues={docs_res['sound_key_parity']['familles_retained_count']}, "
            f"wav ref={docs_res['wav_crossref']['referenced_in_familles']})"
        )
    else:
        print("[3/3] Docs & Parité    : SKIP (--stage wavs-only)")

    overall_pass = (
        baseline_res["pass"]
        and wav_res["pass"]
        and (True if docs_res is None else docs_res["pass"])
    )

    all_errors: list[str] = []
    all_errors.extend(f"[BASELINE] {e}" for e in baseline_res["errors"])
    all_errors.extend(f"[WAV] {e}" for e in wav_res["errors"])
    if docs_res is not None:
        all_errors.extend(f"[DOCS] {e}" for e in docs_res["errors"])

    report_payload: dict[str, Any] = {
        "generated_at_utc": datetime.datetime.now(datetime.timezone.utc).isoformat(),
        "stage": args.stage,
        "overall_pass": overall_pass,
        "baseline_integrity": baseline_res,
        "audio_qa": wav_res,
        "docs_and_parity": docs_res,
        "error_count": len(all_errors),
        "errors": all_errors,
    }

    if report_path.parent.is_dir():
        report_path.write_text(
            json.dumps(report_payload, indent=2, ensure_ascii=False),
            encoding="utf-8",
        )
        print(f"Rapport JSON écrit : {report_path}")
    else:
        print(
            f"Avertissement : dossier parent absent, rapport non écrit ({report_path})",
            file=sys.stderr,
        )

    if all_errors:
        print("\n--- ÉCHECS DÉTECTÉS ---")
        for err in all_errors:
            print(f"  - {err}")
        print(f"\nRESULTAT FINAL : FAIL ({len(all_errors)} erreur(s))")
        return 1

    print("\nRESULTAT FINAL : PASS (0 erreur)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
