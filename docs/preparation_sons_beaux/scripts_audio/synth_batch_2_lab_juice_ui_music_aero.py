# -*- coding: utf-8 -*-
"""
synth_batch_2_lab_juice_ui_music_aero.py
================================================================================
Synthétiseur Python/NumPy autonome pour les Familles F06 à F10 (Brainrot Garden) :
  - F06 : Labo ADN 3D & Vue Explosée (8 prototypes)
  - F07 : Coup de Jus / Survoltage 4 s (6 prototypes, STRICTEMENT Mono 1 ch, boucle 4.000 s exacte)
  - F08 : Interface Utilisateur UI mobile-safe (8 prototypes)
  - F09 : Ambiance & Musique dynamique + Défaite pédagogique (9 prototypes, boucles sans clic)
  - F10 : Frutiger Aero / Biome 39B / Météo Aqua (6 prototypes, boucles sans clic)

Total : 37 prototypes .wav 44.1 kHz / 16-bit PCM, normalisés dans [-3.0, -1.0] dBFS,
0 clipping, |DC| < 0.002, SHA-256 100 % uniques, lisibilité mobile 300 Hz-4 kHz.

Exécution :
  "C:\\Program Files\\Blender Foundation\\Blender 5.3\\5.3\\python\\bin\\python.exe" ^
    "c:\\Users\\steve\\Desktop\\Roblox\\docs\\preparation_sons_beaux\\scripts_audio\\synth_batch_2_lab_juice_ui_music_aero.py"
================================================================================
"""

from __future__ import annotations

import hashlib
import math
import os
import struct
import wave
from typing import Dict, List, Tuple

import numpy as np

SR = 44100
TARGET_PEAK_DBFS = -1.8  # Dans [-3.0, -1.0] dBFS (amplitude ~0.8128)
OUT_DIR = os.path.abspath(
    os.path.join(os.path.dirname(__file__), "..", "prototypes_audio")
)


# ==============================================================================
# Outils DSP propres (NumPy pur, sans dépendance externe)
# ==============================================================================

def db_to_lin(db: float) -> float:
    return 10.0 ** (db / 20.0)


def lin_to_db(lin: float) -> float:
    return 20.0 * math.log10(max(lin, 1e-12))


def adsr_env(n: int, att_s: float, dec_s: float, sus_lvl: float, rel_s: float) -> np.ndarray:
    env = np.ones(n, dtype=np.float64) * sus_lvl
    att_n = max(1, int(att_s * SR))
    dec_n = max(1, int(dec_s * SR))
    rel_n = max(1, int(rel_s * SR))

    a_end = min(n, att_n)
    env[:a_end] = np.linspace(0.0, 1.0, a_end, endpoint=False)

    d_start = a_end
    d_end = min(n, d_start + dec_n)
    if d_end > d_start:
        env[d_start:d_end] = np.linspace(1.0, sus_lvl, d_end - d_start, endpoint=False)

    r_start = max(0, n - rel_n)
    if n > r_start:
        start_val = env[r_start] if r_start > 0 else sus_lvl
        env[r_start:] = np.linspace(start_val, 0.0, n - r_start)
    return env


def exp_decay(t: np.ndarray, tau_s: float) -> np.ndarray:
    return np.exp(-t / max(tau_s, 1e-4))


def fade_io(sig: np.ndarray, fade_in_s: float = 0.004, fade_out_s: float = 0.012) -> np.ndarray:
    out = sig.copy()
    n = out.shape[0]
    fi = min(n // 4, max(1, int(fade_in_s * SR)))
    fo = min(n // 2, max(1, int(fade_out_s * SR)))
    ramp_in = 0.5 * (1.0 - np.cos(np.pi * np.linspace(0.0, 1.0, fi)))
    ramp_out = 0.5 * (1.0 + np.cos(np.pi * np.linspace(0.0, 1.0, fo)))
    if out.ndim == 1:
        out[:fi] *= ramp_in
        out[-fo:] *= ramp_out
    else:
        out[:fi, :] *= ramp_in[:, None]
        out[-fo:, :] *= ramp_out[:, None]
    return out


def fft_bandpass(sig: np.ndarray, low_hz: float, high_hz: float) -> np.ndarray:
    """Filtre passe-bande doux dans le domaine fréquentiel (sans ringing agressif)."""
    n = sig.shape[0]
    freqs = np.fft.rfftfreq(n, d=1.0 / SR)
    mask = np.ones_like(freqs)
    if low_hz > 0.0:
        # Transition douce sur +/- 25 % autour de low_hz
        mask *= 1.0 / (1.0 + (low_hz / np.maximum(freqs, 1.0)) ** 4)
    if high_hz < SR * 0.49:
        mask *= 1.0 / (1.0 + (freqs / max(high_hz, 1.0)) ** 4)
    if sig.ndim == 1:
        spec = np.fft.rfft(sig)
        return np.fft.irfft(spec * mask, n=n)
    out = np.empty_like(sig)
    for ch in range(sig.shape[1]):
        spec = np.fft.rfft(sig[:, ch])
        out[:, ch] = np.fft.irfft(spec * mask, n=n)
    return out


def soft_clip(sig: np.ndarray, drive: float = 1.2) -> np.ndarray:
    return np.tanh(sig * drive) / math.tanh(max(drive, 1e-3))


def simple_reverb(sig: np.ndarray, wet: float = 0.18, decay: float = 0.35) -> np.ndarray:
    """Réverbération multi-délais courte et chaleureuse (compatible mono/stéréo)."""
    out = sig.copy()
    taps_ms = [17.3, 29.1, 43.7, 61.9, 83.4]
    gains = [0.42, 0.33, 0.25, 0.18, 0.12]
    n = sig.shape[0]
    tail = np.zeros_like(sig)
    for ms, g in zip(taps_ms, gains):
        d = int(ms * 0.001 * SR)
        if d < n:
            if sig.ndim == 1:
                tail[d:] += sig[:-d] * g * decay
            else:
                # Léger croisement stéréo pour largeur naturelle
                tail[d:, 0] += (0.75 * sig[:-d, 0] + 0.25 * sig[:-d, 1]) * g * decay
                tail[d:, 1] += (0.75 * sig[:-d, 1] + 0.25 * sig[:-d, 0]) * g * decay
    tail = fft_bandpass(tail, 180.0, 4200.0)
    return (1.0 - wet) * out + wet * tail


def make_seamless_loop(sig: np.ndarray, target_len: int, xfade_s: float = 0.25) -> np.ndarray:
    """
    Crée une boucle parfaitement sans couture de longueur exacte `target_len`
    en effectuant un fondu enchaîné circulaire sur une queue de `xfade_s` secondes.
    """
    xfade_n = min(target_len // 4, max(64, int(xfade_s * SR)))
    assert sig.shape[0] >= target_len + xfade_n, "Signal source trop court pour crossfade loop"
    body = sig[:target_len].copy()
    tail = sig[target_len:target_len + xfade_n].copy()

    w_in = 0.5 * (1.0 - np.cos(np.pi * np.linspace(0.0, 1.0, xfade_n)))
    w_out = 1.0 - w_in
    if body.ndim == 1:
        body[:xfade_n] = body[:xfade_n] * w_in + tail * w_out
        # Egalisation subtile des 8 derniers échantillons vers le premier pour garantir |end-start| < 0.003
        diff = body[0] - body[-1]
        ramp = np.linspace(0.0, 1.0, 16)
        body[-16:] += diff * ramp
    else:
        body[:xfade_n, :] = body[:xfade_n, :] * w_in[:, None] + tail * w_out[:, None]
        for ch in range(body.shape[1]):
            diff = body[0, ch] - body[-1, ch]
            ramp = np.linspace(0.0, 1.0, 16)
            body[-16:, ch] += diff * ramp
    return body


def pan_stereo(mono: np.ndarray, pan: float = 0.0) -> np.ndarray:
    """pan in [-1.0, +1.0] (loi puissance constante)."""
    angle = (np.clip(pan, -1.0, 1.0) + 1.0) * (math.pi / 4.0)
    l_gain = math.cos(angle)
    r_gain = math.sin(angle)
    return np.stack([mono * l_gain, mono * r_gain], axis=1)


def mix_into(dst: np.ndarray, src: np.ndarray, start_s: float, gain: float = 1.0) -> None:
    idx = max(0, int(start_s * SR))
    if idx >= dst.shape[0]:
        return
    avail = min(src.shape[0], dst.shape[0] - idx)
    if dst.ndim == 1:
        s = src[:avail] if src.ndim == 1 else np.mean(src[:avail], axis=1)
        dst[idx:idx + avail] += s * gain
    else:
        if src.ndim == 1:
            dst[idx:idx + avail, 0] += src[:avail] * gain
            dst[idx:idx + avail, 1] += src[:avail] * gain
        else:
            dst[idx:idx + avail, :] += src[:avail, :] * gain


def midi_to_hz(midi: float) -> float:
    return 440.0 * (2.0 ** ((midi - 69.0) / 12.0))


def marimba_note(freq_hz: float, dur_s: float = 0.32, warm: float = 0.5) -> np.ndarray:
    """Note marimba/kalimba organique avec harmonique 4x bois et attaque feutrée."""
    n = max(64, int(dur_s * SR))
    t = np.arange(n, dtype=np.float64) / SR
    f0 = freq_hz
    body = np.sin(2.0 * math.pi * f0 * t) * exp_decay(t, dur_s * 0.42)
    h2 = 0.28 * warm * np.sin(2.0 * math.pi * (f0 * 2.0) * t) * exp_decay(t, dur_s * 0.22)
    h4 = 0.22 * np.sin(2.0 * math.pi * (f0 * 3.98) * t) * exp_decay(t, 0.032)
    # Transitoire feutre doux (250-1200 Hz)
    rng = np.random.default_rng(int(freq_hz * 100) % 99991)
    mallet = rng.standard_normal(n) * exp_decay(t, 0.008)
    mallet = fft_bandpass(mallet, 300.0, 1800.0) * 0.25
    env = adsr_env(n, 0.003, 0.03, 0.6, dur_s * 0.35)
    return fade_io((body + h2 + h4 + mallet) * env, 0.002, 0.015)


def glass_chime_note(freq_hz: float, dur_s: float = 0.55, brightness: float = 0.45) -> np.ndarray:
    """Note cristal/verre douce (dominante 600 Hz - 3.2 kHz, jamais stridente)."""
    n = max(64, int(dur_s * SR))
    t = np.arange(n, dtype=np.float64) / SR
    f0 = freq_hz
    p1 = np.sin(2.0 * math.pi * f0 * t) * exp_decay(t, dur_s * 0.45)
    p2 = 0.35 * brightness * np.sin(2.0 * math.pi * (f0 * 2.0) * t) * exp_decay(t, dur_s * 0.26)
    p3 = 0.14 * brightness * np.sin(2.0 * math.pi * (f0 * 3.01) * t) * exp_decay(t, dur_s * 0.16)
    env = adsr_env(n, 0.005, 0.04, 0.55, dur_s * 0.35)
    return fade_io((p1 + p2 + p3) * env, 0.003, 0.02)


def water_droplet(f_start: float, f_end: float, dur_s: float = 0.11, seed: int = 1) -> np.ndarray:
    """Goutte d'eau glossy Frutiger Aero (chirp sinusoïdal ascendant résonant)."""
    n = max(64, int(dur_s * SR))
    t = np.arange(n, dtype=np.float64) / SR
    progress = t / max(dur_s, 1e-4)
    freq = f_start + (f_end - f_start) * (progress ** 0.72)
    phase = 2.0 * math.pi * np.cumsum(freq) / SR
    sig = np.sin(phase) * exp_decay(t, dur_s * 0.36)
    # Micro bulle harmonique
    sig += 0.22 * np.sin(2.0 * phase) * exp_decay(t, dur_s * 0.20)
    rng = np.random.default_rng(seed)
    splash = fft_bandpass(rng.standard_normal(n) * exp_decay(t, 0.015), 900.0, 3200.0) * 0.12
    return fade_io(sig + splash, 0.002, 0.012)


def finalize_and_save(
    filename: str,
    raw: np.ndarray,
    mono: bool = False,
    target_peak_dbfs: float = TARGET_PEAK_DBFS,
    is_loop: bool = False,
) -> Dict[str, object]:
    """
    Supprime le DC, normalise strictement dans [-3.0, -1.0] dBFS sans clipping,
    écrit le .wav 44.1 kHz 16-bit PCM et retourne les métriques QA empiriques.
    """
    os.makedirs(OUT_DIR, exist_ok=True)
    sig = raw.astype(np.float64)

    if mono and sig.ndim == 2:
        sig = np.mean(sig, axis=1)
    elif (not mono) and sig.ndim == 1:
        sig = np.stack([sig, sig], axis=1)

    # Suppression DC par canal
    if sig.ndim == 1:
        sig = sig - np.mean(sig)
    else:
        sig[:, 0] -= np.mean(sig[:, 0])
        sig[:, 1] -= np.mean(sig[:, 1])

    # Si boucle, on verrouille les bords avant normalisation
    if is_loop:
        if sig.ndim == 1:
            diff = sig[0] - sig[-1]
            sig[-16:] += diff * np.linspace(0.0, 1.0, 16)
        else:
            for ch in range(sig.shape[1]):
                diff = sig[0, ch] - sig[-1, ch]
                sig[-16:, ch] += diff * np.linspace(0.0, 1.0, 16)

    peak = float(np.max(np.abs(sig)))
    if peak < 1e-9:
        raise ValueError(f"Signal vide détecté pour {filename}")
    target_lin = db_to_lin(target_peak_dbfs)
    sig = sig * (target_lin / peak)

    # Sécurité anti-clipping int16
    pcm_f = np.round(sig * 32767.0)
    pcm_i = np.clip(pcm_f, -32766, 32766).astype(np.int16)

    # Vérification métriques réelles sur PCM écrit
    norm_f = pcm_i.astype(np.float64) / 32767.0
    actual_peak = float(np.max(np.abs(norm_f)))
    actual_peak_db = lin_to_db(actual_peak)
    clipped = int(np.sum(np.abs(pcm_i) >= 32767))
    dc_offset = float(abs(np.mean(norm_f)))

    mono_for_fft = norm_f if norm_f.ndim == 1 else np.mean(norm_f, axis=1)
    freqs = np.fft.rfftfreq(mono_for_fft.shape[0], d=1.0 / SR)
    spec_pow = np.abs(np.fft.rfft(mono_for_fft)) ** 2
    tot_pow = float(np.sum(spec_pow)) + 1e-12
    mid_mask = (freqs >= 300.0) & (freqs <= 4000.0)
    harsh_mask = (freqs >= 2500.0) & (freqs <= 5000.0)
    mobile_ratio = float(np.sum(spec_pow[mid_mask]) / tot_pow)
    harsh_ratio = float(np.sum(spec_pow[harsh_mask]) / tot_pow)

    if norm_f.ndim == 1:
        loop_disc = float(abs(norm_f[-1] - norm_f[0]))
    else:
        loop_disc = float(max(abs(norm_f[-1, 0] - norm_f[0, 0]), abs(norm_f[-1, 1] - norm_f[0, 1])))

    out_path = os.path.join(OUT_DIR, filename)
    n_ch = 1 if pcm_i.ndim == 1 else pcm_i.shape[1]
    with wave.open(out_path, "wb") as wf:
        wf.setnchannels(n_ch)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm_i.tobytes())

    with open(out_path, "rb") as f:
        sha256 = hashlib.sha256(f.read()).hexdigest()

    return {
        "file": filename,
        "channels": n_ch,
        "samples": int(pcm_i.shape[0]),
        "duration_s": round(pcm_i.shape[0] / SR, 4),
        "peak_dbfs": round(actual_peak_db, 2),
        "clipped": clipped,
        "dc_offset": round(dc_offset, 6),
        "mobile_300_4k_pct": round(mobile_ratio * 100.0, 1),
        "harsh_2k5_5k_pct": round(harsh_ratio * 100.0, 1),
        "loop_disc": round(loop_disc, 5),
        "sha256": sha256[:16],
    }


# ==============================================================================
# F06 — Labo ADN 3D & Vue Explosée (8 prototypes)
# ==============================================================================

def synth_f06() -> List[Dict[str, object]]:
    results: List[Dict[str, object]] = []
    rng = np.random.default_rng(600)

    # 1. F06_Lab_Open_Retenu.wav (0.42 s, Stereo)
    dur = 0.42
    n = int(dur * SR)
    t = np.arange(n) / SR
    buf = np.zeros((n, 2), dtype=np.float64)
    # Souffle sas verre doux + deux notes marimba-cristal ascendantes (C5 -> G5)
    air = fft_bandpass(rng.standard_normal(n) * exp_decay(t, 0.08), 500.0, 2200.0) * 0.22
    buf += pan_stereo(air, 0.0)
    mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(72), 0.25, 0.45), -0.22), 0.02, 0.7)
    mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(79), 0.32, 0.50), 0.22), 0.09, 0.85)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(60), 0.22, 0.5), 0.0), 0.01, 0.55)
    results.append(finalize_and_save("F06_Lab_Open_Retenu.wav", simple_reverb(buf, 0.16, 0.3)))

    # 2. F06_Lab_Explode_R1_Rejete.wav (VETO R1 : trop métallique/strident 3.8 kHz)
    dur = 0.48
    n = int(dur * SR)
    t = np.arange(n) / SR
    clang = (
        np.sin(2.0 * math.pi * 3750.0 * t) * 0.55
        + np.sin(2.0 * math.pi * 4320.0 * t) * 0.45
        + np.sin(2.0 * math.pi * 1120.0 * t) * 0.35
    ) * exp_decay(t, 0.16)
    noise_r1 = fft_bandpass(rng.standard_normal(n) * exp_decay(t, 0.06), 2200.0, 6200.0) * 0.45
    r1_buf = pan_stereo(fade_io(clang + noise_r1, 0.001, 0.02), 0.0)
    results.append(finalize_and_save("F06_Lab_Explode_R1_Rejete.wav", r1_buf))

    # 3. F06_Lab_Explode_R2_Retenu.wav (Round 2 retenu : micro-frémissement 0.06s -> sas pneumatique + 6 harmoniques déployées)
    dur = 0.56
    n = int(dur * SR)
    t = np.arange(n) / SR
    buf = np.zeros((n, 2), dtype=np.float64)
    # Anticipation 0.06 s : micro-vibration chaude 180->260 Hz
    t_ant = t[:int(0.065 * SR)]
    ant = np.sin(2.0 * math.pi * np.linspace(170.0, 260.0, len(t_ant)) * t_ant) * np.linspace(0.2, 0.65, len(t_ant))
    mix_into(buf, pan_stereo(fade_io(ant, 0.005, 0.008), 0.0), 0.0, 0.5)
    # Pop pneumatique doux à 0.06 s + éventail 6 harmoniques stéréo
    pop_t = np.arange(int(0.22 * SR)) / SR
    pneumatic = np.sin(2.0 * math.pi * (420.0 * np.exp(-pop_t * 12.0) + 140.0) * pop_t) * exp_decay(pop_t, 0.065)
    air_whoosh = fft_bandpass(rng.standard_normal(len(pop_t)) * exp_decay(pop_t, 0.075), 400.0, 2400.0) * 0.35
    mix_into(buf, pan_stereo(fade_io(pneumatic + air_whoosh, 0.002, 0.02), 0.0), 0.06, 0.85)
    spread_midis = [64, 67, 71, 74, 76, 79]
    pans = [-0.65, -0.40, -0.15, 0.15, 0.40, 0.65]
    for i, (m, p) in enumerate(zip(spread_midis, pans)):
        note = glass_chime_note(midi_to_hz(m), 0.28, 0.42)
        mix_into(buf, pan_stereo(note, p), 0.065 + i * 0.024, 0.45)
    results.append(finalize_and_save("F06_Lab_Explode_R2_Retenu.wav", simple_reverb(buf, 0.18, 0.32)))

    # 4. F06_Lab_SelectOrgan_Retenu.wav (0.14 s, tactile verre-bois)
    dur = 0.15
    n = int(dur * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(76), 0.11, 0.4), 0.0), 0.0, 0.8)
    mix_into(buf, pan_stereo(water_droplet(720.0, 1180.0, 0.09, seed=64), 0.15), 0.006, 0.55)
    results.append(finalize_and_save("F06_Lab_SelectOrgan_Retenu.wav", buf))

    # 5. F06_Lab_Graft_Sequence_Retenu.wav (1.45 s : OldOrganOut -> NewOrganIn -> Reassemble -> GraftSuccess)
    dur = 1.45
    n = int(dur * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    # 0.00 s : OldOrganOut (aspiration descendante + pop bouchon)
    t1 = np.arange(int(0.24 * SR)) / SR
    out_chirp = np.sin(2.0 * math.pi * np.linspace(640.0, 220.0, len(t1)) * t1) * exp_decay(t1, 0.075)
    mix_into(buf, pan_stereo(fade_io(out_chirp, 0.003, 0.015), -0.35), 0.02, 0.72)
    # 0.34 s : NewOrganIn (swoosh entrant montant + verrouillage magnétique chaleureux)
    t2 = np.arange(int(0.28 * SR)) / SR
    in_chirp = np.sin(2.0 * math.pi * np.linspace(260.0, 740.0, len(t2)) * t2) * exp_decay(t2, 0.09)
    mix_into(buf, pan_stereo(fade_io(in_chirp, 0.004, 0.015), 0.30), 0.34, 0.72)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(67), 0.18, 0.6), 0.0), 0.44, 0.85)
    # 0.68 s : Reassemble (cascade 6 organes toutes les 0.04 s, conforme OrganViewportPreview)
    cascade_midis = [60, 64, 67, 71, 72, 76]
    for i, m in enumerate(cascade_midis):
        mix_into(buf, pan_stereo(marimba_note(midi_to_hz(m), 0.20, 0.45), (i - 2.5) * 0.18), 0.68 + i * 0.042, 0.55)
    # 1.00 s : GraftSuccess (accord Cmaj9 lumineux + éclat doux)
    for m, p in [(72, -0.3), (76, 0.0), (79, 0.3), (86, 0.15)]:
        mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(m), 0.40, 0.42), p), 1.00, 0.52)
    results.append(finalize_and_save("F06_Lab_Graft_Sequence_Retenu.wav", simple_reverb(buf, 0.18, 0.32)))

    # 6. F06_Lab_HybridBirth_A_Rejete.wav (Agent A R1 : simple cloche plate, sans spirale ADN)
    dur = 0.75
    n = int(dur * SR)
    buf = pan_stereo(glass_chime_note(midi_to_hz(72), dur, 0.35), 0.0)
    results.append(finalize_and_save("F06_Lab_HybridBirth_A_Rejete.wav", buf))

    # 7. F06_Lab_HybridBirth_R2_Retenu.wav (1.40 s : spirale ADN 6 notes -> burst naissance + synergie prisme)
    dur = 1.40
    n = int(dur * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    spiral_midis = [60, 64, 67, 71, 74, 79, 84]
    for i, m in enumerate(spiral_midis):
        pan = math.sin(i * 1.1) * 0.55
        mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(m), 0.30, 0.45), pan), 0.02 + i * 0.065, 0.52)
        mix_into(buf, pan_stereo(marimba_note(midi_to_hz(m - 12), 0.22, 0.55), -pan * 0.5), 0.02 + i * 0.065, 0.42)
    # 0.52 s : Bloom naissance (sub-basse chaude 130 Hz + accord majeur brillant + gouttes cristal)
    t_sub = np.arange(int(0.55 * SR)) / SR
    sub = np.sin(2.0 * math.pi * 130.8 * t_sub) * exp_decay(t_sub, 0.22) * 0.55
    mix_into(buf, pan_stereo(fade_io(sub, 0.01, 0.05), 0.0), 0.50, 0.85)
    for m, p in [(72, -0.4), (76, -0.15), (79, 0.15), (83, 0.4), (84, 0.0)]:
        mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(m), 0.78, 0.48), p), 0.52, 0.52)
    mix_into(buf, pan_stereo(water_droplet(880.0, 1760.0, 0.14, seed=67), 0.35), 0.62, 0.45)
    mix_into(buf, pan_stereo(water_droplet(1046.0, 2093.0, 0.14, seed=68), -0.35), 0.74, 0.42)
    results.append(finalize_and_save("F06_Lab_HybridBirth_R2_Retenu.wav", simple_reverb(buf, 0.22, 0.36)))

    # 8. F06_Lab_Error_Soft_Retenu.wav (0.28 s : refus bois-caoutchouc doux, tierce mineure descendante lisible mobile)
    dur = 0.28
    n = int(dur * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(67), 0.14, 0.55), -0.1), 0.00, 0.85)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(64), 0.18, 0.50), 0.1), 0.09, 0.80)
    results.append(finalize_and_save("F06_Lab_Error_Soft_Retenu.wav", fade_io(fft_bandpass(buf, 220.0, 2400.0), 0.002, 0.02)))

    return results


# ==============================================================================
# F07 — Coup de Jus / Survoltage 4 s (6 prototypes STRICTEMENT MONO 1 ch)
# ==============================================================================

def synth_f07() -> List[Dict[str, object]]:
    results: List[Dict[str, object]] = []
    rng = np.random.default_rng(700)

    # 1. F07_Juice_GaugeFull_Retenu.wav (0.65 s, Mono)
    dur = 0.65
    n = int(dur * SR)
    t = np.arange(n) / SR
    buf = np.zeros(n, dtype=np.float64)
    # Montée fizz agrumes + carillon 3 notes 100 % prêt
    fizz = fft_bandpass(rng.standard_normal(n) * np.linspace(0.05, 0.7, n) * exp_decay(t, 0.25), 900.0, 3600.0) * 0.25
    buf += fizz
    for i, m in enumerate([72, 76, 79, 84]):
        mix_into(buf, glass_chime_note(midi_to_hz(m), 0.35, 0.45), 0.04 + i * 0.065, 0.55)
    mix_into(buf, water_droplet(660.0, 1480.0, 0.14, seed=71), 0.18, 0.45)
    results.append(finalize_and_save("F07_Juice_GaugeFull_Retenu.wav", simple_reverb(buf, 0.14, 0.28), mono=True))

    # 2. F07_Juice_Activate_R1_Rejete.wav (VETO R1 : sirène stridente 3.6 kHz + saturation boueuse)
    dur = 0.80
    n = int(dur * SR)
    t = np.arange(n) / SR
    siren = np.sin(2.0 * math.pi * (2800.0 + 900.0 * np.sin(2.0 * math.pi * 12.0 * t)) * t) * 0.6
    mud = np.tanh(3.5 * np.sin(2.0 * math.pi * 75.0 * t)) * 0.5
    r1 = fade_io((siren + mud) * exp_decay(t, 0.35), 0.004, 0.03)
    results.append(finalize_and_save("F07_Juice_Activate_R1_Rejete.wav", r1, mono=True))

    # 3. F07_Juice_Activate_R2_Retenu.wav (Round 2 retenu : pop bouchon jus + montée électrique chaleureuse + frappe accord, 0.85 s, Mono)
    dur = 0.85
    n = int(dur * SR)
    t = np.arange(n) / SR
    buf = np.zeros(n, dtype=np.float64)
    # Pop jus initial (0.00 - 0.12 s)
    t_pop = np.arange(int(0.14 * SR)) / SR
    pop = np.sin(2.0 * math.pi * np.linspace(240.0, 880.0, len(t_pop)) * t_pop) * exp_decay(t_pop, 0.045)
    mix_into(buf, fade_io(pop, 0.002, 0.01), 0.0, 0.78)
    # Surge dynamique médium-basse (0.05 - 0.60 s)
    t_s = np.arange(int(0.55 * SR)) / SR
    freq_s = np.linspace(146.8, 293.7, len(t_s))
    surge = (
        0.65 * np.sin(2.0 * math.pi * np.cumsum(freq_s) / SR)
        + 0.35 * np.sin(4.0 * math.pi * np.cumsum(freq_s) / SR)
        + 0.20 * np.sin(6.0 * math.pi * np.cumsum(freq_s) / SR)
    ) * adsr_env(len(t_s), 0.03, 0.12, 0.65, 0.22)
    mix_into(buf, soft_clip(fft_bandpass(surge, 180.0, 3400.0), 1.4), 0.05, 0.72)
    # Accord éclatant à 0.14 s (D5-F#5-A5)
    for m in [74, 78, 81]:
        mix_into(buf, marimba_note(midi_to_hz(m), 0.42, 0.6), 0.14, 0.48)
        mix_into(buf, glass_chime_note(midi_to_hz(m + 12), 0.48, 0.42), 0.16, 0.32)
    # Pétillement agrume propre
    spark = fft_bandpass(rng.standard_normal(n) * exp_decay(t, 0.22), 1100.0, 3600.0) * 0.22
    buf += spark
    results.append(finalize_and_save("F07_Juice_Activate_R2_Retenu.wav", simple_reverb(buf, 0.15, 0.28), mono=True))

    # 4. F07_Juice_Loop4s_A_Rejete.wav (EXACT 4.000 s = 176400 samples, Mono — Agent A trop plat/monotone)
    n4 = 4 * SR  # 176400 exact
    t4 = np.arange(n4, dtype=np.float64) / SR
    flat = (
        0.7 * np.sin(2.0 * math.pi * 220.0 * t4)
        + 0.25 * np.sin(2.0 * math.pi * 440.0 * t4)
    )
    results.append(finalize_and_save("F07_Juice_Loop4s_A_Rejete.wav", flat, mono=True, is_loop=True))

    # 5. F07_Juice_Loop4s_R2_Retenu.wav (EXACT 4.000 s = 176400 samples, Mono, seamless < 0.003)
    # Groove survolté 150 BPM (10 temps en 4.000 s -> 16 doubles-croches de 0.25 s pour 4.000 s exacts !)
    n_ext = n4 + int(0.30 * SR)
    t_ext = np.arange(n_ext, dtype=np.float64) / SR
    # Base harmonique vibrante à période exacte (fréquences multiples de 0.25 Hz -> phase continue à 4.000 s)
    f_root = 147.0  # ~D3, multiple exact de 1 Hz (588 cycles en 4 s !)
    pad = (
        0.55 * np.sin(2.0 * math.pi * f_root * t_ext)
        + 0.30 * np.sin(2.0 * math.pi * (f_root * 2.0) * t_ext)
        + 0.18 * np.sin(2.0 * math.pi * (f_root * 3.0) * t_ext)
    ) * (0.65 + 0.35 * np.sin(2.0 * math.pi * 4.0 * t_ext))
    loop_buf = fft_bandpass(pad, 200.0, 3200.0) * 0.42

    # 16 pulsations rythmiques nettes (toutes les 0.25 s) + arpège joyeux en boucle
    arp_midis = [62, 66, 69, 74, 69, 66, 74, 78]
    for step in range(17):
        pos = step * 0.25
        m = arp_midis[step % len(arp_midis)]
        # Micro pulse bois-synthé lisible sur téléphone (600-2800 Hz)
        pulse = marimba_note(midi_to_hz(m), 0.18, 0.55)
        mix_into(loop_buf, pulse, pos, 0.55)
        if step % 2 == 0:
            spark = water_droplet(740.0, 1380.0, 0.08, seed=700 + step)
            mix_into(loop_buf, spark, pos + 0.08, 0.32)

    loop_exact = make_seamless_loop(loop_buf, n4, xfade_s=0.25)
    assert loop_exact.shape[0] == 176400
    results.append(finalize_and_save("F07_Juice_Loop4s_R2_Retenu.wav", loop_exact, mono=True, is_loop=True))

    # 6. F07_Juice_End_Retenu.wav (0.55 s, Mono — retour au calme net, 0 coupure sèche)
    dur = 0.55
    n = int(dur * SR)
    t = np.arange(n) / SR
    buf = np.zeros(n, dtype=np.float64)
    glide = np.sin(2.0 * math.pi * np.cumsum(np.linspace(520.0, 195.0, n)) / SR) * exp_decay(t, 0.16)
    buf += fft_bandpass(glide, 180.0, 2600.0) * 0.65
    mix_into(buf, marimba_note(midi_to_hz(69), 0.16, 0.35), 0.02, 0.55)
    mix_into(buf, marimba_note(midi_to_hz(62), 0.24, 0.30), 0.14, 0.60)
    results.append(finalize_and_save("F07_Juice_End_Retenu.wav", fade_io(buf, 0.003, 0.025), mono=True))

    return results


# ==============================================================================
# F08 — Interface Utilisateur UI (8 prototypes, Stereo 2 ch, mobile-safe)
# ==============================================================================

def synth_f08() -> List[Dict[str, object]]:
    results: List[Dict[str, object]] = []
    rng = np.random.default_rng(800)

    # 1. F08_UI_Tab_Retenu.wav (0.075 s : léger tap bambou feutré)
    note = marimba_note(midi_to_hz(79), 0.072, 0.35)
    buf = pan_stereo(fft_bandpass(note, 350.0, 3100.0), 0.0)
    results.append(finalize_and_save("F08_UI_Tab_Retenu.wav", buf))

    # 2. F08_UI_Click_Retenu.wav (0.10 s : validation bois-céramique propre)
    n = int(0.10 * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(74), 0.09, 0.45), 0.0), 0.0, 0.85)
    mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(86), 0.08, 0.30), 0.0), 0.005, 0.35)
    results.append(finalize_and_save("F08_UI_Click_Retenu.wav", fft_bandpass(buf, 280.0, 3400.0)))

    # 3. F08_UI_Close_Retenu.wav (0.12 s : repli doux descendant C5 -> G4)
    n = int(0.125 * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(72), 0.06, 0.35), 0.05), 0.0, 0.75)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(67), 0.08, 0.30), -0.05), 0.032, 0.68)
    results.append(finalize_and_save("F08_UI_Close_Retenu.wav", fft_bandpass(buf, 240.0, 2800.0)))

    # 4. F08_UI_Buy_Retenu.wav (0.44 s : 2 pièces chaudes + triade joyeuse jardin)
    n = int(0.44 * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(84), 0.14, 0.42), -0.18), 0.00, 0.62)
    mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(88), 0.18, 0.45), 0.18), 0.055, 0.70)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(72), 0.22, 0.50), -0.10), 0.11, 0.72)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(76), 0.22, 0.50), 0.10), 0.17, 0.72)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(79), 0.26, 0.55), 0.0), 0.23, 0.85)
    results.append(finalize_and_save("F08_UI_Buy_Retenu.wav", fade_io(simple_reverb(buf, 0.12, 0.25), 0.002, 0.03)))

    # 5. F08_UI_Sell_Retenu.wav (0.36 s : bruissement recyclage feuille + pièce claire)
    n = int(0.36 * SR)
    t = np.arange(n) / SR
    buf = np.zeros((n, 2), dtype=np.float64)
    swoosh = fft_bandpass(rng.standard_normal(n) * adsr_env(n, 0.02, 0.08, 0.2, 0.12), 600.0, 2500.0) * 0.28
    buf += pan_stereo(swoosh, -0.25)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(69), 0.16, 0.45), 0.15), 0.07, 0.72)
    mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(81), 0.22, 0.42), 0.22), 0.12, 0.78)
    results.append(finalize_and_save("F08_UI_Sell_Retenu.wav", fade_io(simple_reverb(buf, 0.10, 0.22), 0.002, 0.025)))

    # 6. F08_UI_Error_R1_Rejete.wav (VETO R1 : buzzer agressif onde carrée 3 kHz)
    n = int(0.30 * SR)
    t = np.arange(n) / SR
    sq = np.sign(np.sin(2.0 * math.pi * 240.0 * t)) * 0.5 + np.sign(np.sin(2.0 * math.pi * 3100.0 * t)) * 0.35
    r1 = pan_stereo(fade_io(sq * adsr_env(n, 0.002, 0.04, 0.7, 0.08), 0.002, 0.015), 0.0)
    results.append(finalize_and_save("F08_UI_Error_R1_Rejete.wav", r1))

    # 7. F08_UI_Error_R2_Retenu.wav (Round 2 retenu : double toc feutré doux non punitif, lisible mobile)
    n = int(0.26 * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(67), 0.12, 0.55), -0.08), 0.00, 0.85)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(63), 0.15, 0.50), 0.08), 0.085, 0.82)
    results.append(finalize_and_save("F08_UI_Error_R2_Retenu.wav", fade_io(fft_bandpass(buf, 220.0, 2200.0), 0.002, 0.02)))

    # 8. F08_UI_Notify_Soft_Retenu.wav (0.48 s : notification kalimba pastel)
    n = int(0.48 * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(74), 0.24, 0.45), -0.15), 0.00, 0.68)
    mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(81), 0.36, 0.38), 0.15), 0.08, 0.72)
    results.append(finalize_and_save("F08_UI_Notify_Soft_Retenu.wav", simple_reverb(buf, 0.15, 0.28)))

    return results


# ==============================================================================
# F09 — Ambiance & Musique Dynamique (9 prototypes, boucles sans couture)
# ==============================================================================

def synth_f09() -> List[Dict[str, object]]:
    results: List[Dict[str, object]] = []
    rng = np.random.default_rng(900)

    # 1. F09_Music_GardenChill_Loop_Retenu.wav (8.000 s loop, 120 BPM : Cmaj9 -> Fmaj7 -> G6 -> Am7)
    dur_s = 8.0
    n_target = int(dur_s * SR)
    n_ext = n_target + int(0.40 * SR)
    t = np.arange(n_ext, dtype=np.float64) / SR
    buf = np.zeros((n_ext, 2), dtype=np.float64)
    chords = [
        (48, [64, 67, 71, 74]),  # Cmaj9
        (53, [65, 69, 72, 76]),  # Fmaj7
        (55, [67, 71, 74, 76]),  # G6
        (45, [64, 67, 72, 76]),  # Am7
    ]
    beat = 0.5  # 120 BPM
    for bar in range(4):
        bass_m, pad_ms = chords[bar]
        t_bar = bar * 2.0
        # Pad chaleureux doux
        for idx, pm in enumerate(pad_ms):
            f = midi_to_hz(pm)
            n_p = int(2.25 * SR)
            tp = np.arange(n_p) / SR
            p_sig = np.sin(2.0 * math.pi * f * tp) * adsr_env(n_p, 0.18, 0.3, 0.65, 0.35)
            mix_into(buf, pan_stereo(p_sig, (idx - 1.5) * 0.25), t_bar, 0.16)
        # Basse pizzicato ronde
        for b in range(4):
            bm = bass_m if b != 3 else bass_m + 7
            mix_into(buf, pan_stereo(marimba_note(midi_to_hz(bm), 0.35, 0.25), 0.0), t_bar + b * beat, 0.42)
        # Mélodie marimba légère et mémorable
        mel = [pad_ms[0] + 12, pad_ms[1] + 12, pad_ms[2] + 12, pad_ms[1] + 12, pad_ms[3] + 12]
        mel_times = [0.0, 0.5, 0.75, 1.25, 1.5]
        for mt, mm in zip(mel_times, mel):
            pan = math.sin((t_bar + mt) * 1.3) * 0.3
            mix_into(buf, pan_stereo(marimba_note(midi_to_hz(mm), 0.36, 0.55), pan), t_bar + mt, 0.48)
    buf = simple_reverb(fft_bandpass(buf, 110.0, 3800.0), 0.18, 0.34)
    results.append(finalize_and_save("F09_Music_GardenChill_Loop_Retenu.wav", make_seamless_loop(buf, n_target, 0.35), is_loop=True))

    # 2. F09_Amb_Garden_Hub_Loop_Retenu.wav (6.000 s loop : brise feuillage + pépiements doux flûtés)
    dur_s = 6.0
    n_target = int(dur_s * SR)
    n_ext = n_target + int(0.35 * SR)
    t = np.arange(n_ext, dtype=np.float64) / SR
    breeze_l = fft_bandpass(rng.standard_normal(n_ext), 320.0, 1450.0) * (0.28 + 0.12 * np.sin(2.0 * math.pi * (1.0 / 3.0) * t))
    breeze_r = fft_bandpass(rng.standard_normal(n_ext), 340.0, 1500.0) * (0.28 + 0.12 * np.cos(2.0 * math.pi * (1.0 / 3.0) * t))
    buf = np.stack([breeze_l, breeze_r], axis=1)
    # 5 petits trilles d'oiseaux cartoon doux (1.4-2.8 kHz)
    bird_times = [0.6, 1.85, 3.1, 4.4, 5.2]
    for i, bt in enumerate(bird_times):
        n_b = int(0.18 * SR)
        tb = np.arange(n_b) / SR
        f_base = 1650.0 + (i % 3) * 280.0
        bird = np.sin(2.0 * math.pi * (f_base + 320.0 * np.sin(2.0 * math.pi * 16.0 * tb)) * tb) * adsr_env(n_b, 0.02, 0.04, 0.5, 0.08)
        mix_into(buf, pan_stereo(bird, -0.55 if i % 2 == 0 else 0.55), bt, 0.24)
    results.append(finalize_and_save("F09_Amb_Garden_Hub_Loop_Retenu.wav", make_seamless_loop(simple_reverb(buf, 0.20, 0.3), n_target, 0.30), is_loop=True))

    # 3. F09_Music_WaveTension_Loop_Retenu.wav (6.000 s loop, 140 BPM synth-pop combat dynamique)
    dur_s = 6.0
    n_target = int(dur_s * SR)
    n_ext = n_target + int(0.35 * SR)
    buf = np.zeros((n_ext, 2), dtype=np.float64)
    step_s = 0.25  # 24 steps in 6.0 s
    bass_seq = [45, 45, 48, 45, 50, 48, 47, 45]  # Am groove
    for s in range(26):
        pos = s * step_s
        bm = bass_seq[s % len(bass_seq)]
        # Basse punchy avec harmoniques 2x/3x/4x pour haut-parleur mobile
        t_b = np.arange(int(0.20 * SR)) / SR
        fb = midi_to_hz(bm)
        b_sig = (
            0.40 * np.sin(2.0 * math.pi * fb * t_b)
            + 0.45 * np.sin(4.0 * math.pi * fb * t_b)
            + 0.40 * np.sin(6.0 * math.pi * fb * t_b)
            + 0.25 * np.sin(8.0 * math.pi * fb * t_b)
        ) * exp_decay(t_b, 0.09)
        mix_into(buf, pan_stereo(fade_io(b_sig, 0.002, 0.015), 0.0), pos, 0.50)
        if s % 2 == 0:
            mix_into(buf, pan_stereo(marimba_note(midi_to_hz(bm + 24), 0.16, 0.70), -0.35 if (s % 4 == 0) else 0.35), pos, 0.72)
        else:
            mix_into(buf, pan_stereo(marimba_note(midi_to_hz(bm + 31), 0.12, 0.55), 0.2), pos, 0.48)
        # Hat doux filtré 1.4-3.4 kHz
        hat = fft_bandpass(rng.standard_normal(int(0.05 * SR)) * exp_decay(np.arange(int(0.05 * SR)) / SR, 0.012), 1400.0, 3400.0)
        mix_into(buf, pan_stereo(hat, 0.25 if s % 2 == 0 else -0.25), pos + 0.125, 0.22)
    buf = simple_reverb(fft_bandpass(buf, 120.0, 3800.0), 0.14, 0.25)
    results.append(finalize_and_save("F09_Music_WaveTension_Loop_Retenu.wav", make_seamless_loop(buf, n_target, 0.25), is_loop=True))

    # 4. F09_Amb_Danger_Layer_Loop_Retenu.wav (4.000 s loop : battement sourd + présence médium alerte maison)
    dur_s = 4.0
    n_target = int(dur_s * SR)
    n_ext = n_target + int(0.30 * SR)
    t = np.arange(n_ext, dtype=np.float64) / SR
    wind = fft_bandpass(rng.standard_normal(n_ext), 320.0, 1450.0) * (0.28 + 0.14 * np.sin(2.0 * math.pi * 0.5 * t))
    buf = pan_stereo(wind, 0.0)
    # Double battement cardiaque avec harmoniques 2x/3x/4x lisibles sur mobile (350-900 Hz)
    for sec in range(5):
        for off, pitch_m in [(0.0, 52), (0.22, 50)]:
            n_h = int(0.18 * SR)
            th = np.arange(n_h) / SR
            fh = midi_to_hz(pitch_m)
            thump = (
                0.35 * np.sin(2.0 * math.pi * fh * th)
                + 0.55 * np.sin(4.0 * math.pi * fh * th)
                + 0.45 * np.sin(6.0 * math.pi * fh * th)
            ) * exp_decay(th, 0.065)
            mix_into(buf, pan_stereo(fade_io(thump, 0.004, 0.02), 0.0), sec + off, 0.72)
        mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(75), 0.30, 0.40), 0.3 if sec % 2 == 0 else -0.3), sec + 0.5, 0.44)
    results.append(finalize_and_save("F09_Amb_Danger_Layer_Loop_Retenu.wav", make_seamless_loop(buf, n_target, 0.25), is_loop=True))

    # 5. F09_Music_BossTheme_Loop_Retenu.wav (6.000 s loop, 130 BPM thème Boss comique et épique)
    dur_s = 6.0
    n_target = int(dur_s * SR)
    n_ext = n_target + int(0.35 * SR)
    buf = np.zeros((n_ext, 2), dtype=np.float64)
    boss_bass = [40, 40, 43, 45, 46, 45, 43, 38]  # E phrygien cartoon
    for s in range(25):
        pos = s * 0.25
        bm = boss_bass[s % len(boss_bass)]
        t_b = np.arange(int(0.22 * SR)) / SR
        fb = midi_to_hz(bm)
        brass = soft_clip(
            0.35 * np.sin(2.0 * math.pi * fb * t_b)
            + 0.45 * np.sin(4.0 * math.pi * fb * t_b)
            + 0.55 * np.sin(6.0 * math.pi * fb * t_b)
            + 0.48 * np.sin(8.0 * math.pi * fb * t_b)
            + 0.35 * np.sin(10.0 * math.pi * fb * t_b),
            1.7,
        ) * exp_decay(t_b, 0.11)
        mix_into(buf, pan_stereo(fft_bandpass(fade_io(brass, 0.003, 0.015), 140.0, 3200.0), 0.0), pos, 0.60)
        if s % 4 == 0:
            # Stomp tom avec claquement médium 350-900 Hz
            t_k = np.arange(int(0.18 * SR)) / SR
            kick = np.sin(2.0 * math.pi * np.linspace(380.0, 82.0, len(t_k)) * t_k) * exp_decay(t_k, 0.065)
            mix_into(buf, pan_stereo(fade_io(kick, 0.002, 0.015), 0.0), pos, 0.72)
        if s % 2 == 1:
            mix_into(buf, pan_stereo(marimba_note(midi_to_hz(bm + 24), 0.16, 0.80), -0.4 if (s % 4 == 1) else 0.4), pos, 0.65)
    results.append(finalize_and_save("F09_Music_BossTheme_Loop_Retenu.wav", make_seamless_loop(simple_reverb(buf, 0.15, 0.28), n_target, 0.25), is_loop=True))

    # 6. F09_Wave_Start_Cleared_Retenu.wav (1.65 s : fanfare courte Wave_Start puis Wave_Cleared/Rebirth preview)
    dur_s = 1.65
    n = int(dur_s * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    # 0.00 - 0.65 s : Wave_Start_V2 (appel cuivre-marimba C5->E5->G5)
    for i, m in enumerate([60, 64, 67]):
        mix_into(buf, pan_stereo(marimba_note(midi_to_hz(m), 0.24, 0.7), (i - 1) * 0.25), i * 0.11, 0.72)
    # 0.80 - 1.65 s : Wave_Cleared_V2 / Rebirth flourish (G5->B5->D6->G6)
    for i, m in enumerate([67, 71, 74, 79]):
        mix_into(buf, pan_stereo(marimba_note(midi_to_hz(m), 0.36, 0.6), (i - 1.5) * 0.2), 0.80 + i * 0.09, 0.65)
        mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(m + 12), 0.48, 0.45), (i - 1.5) * 0.25), 0.82 + i * 0.09, 0.38)
    results.append(finalize_and_save("F09_Wave_Start_Cleared_Retenu.wav", fade_io(simple_reverb(buf, 0.18, 0.32), 0.002, 0.03)))

    # 7. F09_House_Hit_V2_Retenu.wav (0.62 s : coup sourd porte bois + résonance 450-1200 Hz + alerte marimba courte)
    n = int(0.62 * SR)
    t_thud = np.arange(int(0.26 * SR)) / SR
    buf = np.zeros((n, 2), dtype=np.float64)
    thud = (
        0.55 * np.sin(2.0 * math.pi * np.linspace(380.0, 95.0, len(t_thud)) * t_thud)
        + 0.40 * np.sin(2.0 * math.pi * np.linspace(680.0, 320.0, len(t_thud)) * t_thud)
    ) * exp_decay(t_thud, 0.075)
    wood_knock = fft_bandpass(rng.standard_normal(len(t_thud)) * exp_decay(t_thud, 0.028), 420.0, 2200.0) * 0.58
    mix_into(buf, pan_stereo(fade_io(thud + wood_knock, 0.002, 0.02), 0.0), 0.0, 0.80)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(68), 0.20, 0.55), -0.2), 0.14, 0.78)
    mix_into(buf, pan_stereo(marimba_note(midi_to_hz(65), 0.28, 0.50), 0.2), 0.28, 0.82)
    results.append(finalize_and_save("F09_House_Hit_V2_Retenu.wav", fade_io(simple_reverb(buf, 0.14, 0.25), 0.002, 0.025)))

    # 8. F09_Game_Over_R1_Rejete.wav (VETO R1 : trombone funèbre déprimant wah-wah-waaaah)
    n = int(1.30 * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    for i, (m, d) in enumerate([(55, 0.26), (54, 0.26), (53, 0.26), (52, 0.48)]):
        t_n = np.arange(int(d * SR)) / SR
        f = midi_to_hz(m)
        if i == 3:
            f = f * (1.0 - 0.08 * (t_n / d))
        brass = soft_clip(np.sin(2.0 * math.pi * f * t_n) + 0.5 * np.sin(4.0 * math.pi * f * t_n), 2.2)
        mix_into(buf, pan_stereo(fade_io(brass * exp_decay(t_n, d * 0.8), 0.01, 0.03), 0.0), i * 0.28, 0.65)
    results.append(finalize_and_save("F09_Game_Over_R1_Rejete.wav", buf))

    # 9. F09_Game_Over_R2_Retenu.wav (Round 2 retenu : Game_Over_V2 empathique + note d'espoir RetryWave)
    n = int(1.25 * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    # Descente douce G4 -> E4 -> D4 puis résolution motivante C5 + G5
    notes_r2 = [(67, 0.00, 0.28, -0.20, 0.68), (64, 0.20, 0.28, -0.10, 0.65), (62, 0.40, 0.34, 0.0, 0.65), (67, 0.66, 0.52, 0.18, 0.72), (72, 0.76, 0.48, 0.24, 0.76)]
    for m, pos, d, pan, g in notes_r2:
        mix_into(buf, pan_stereo(marimba_note(midi_to_hz(m), d, 0.45), pan), pos, g)
    mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(79), 0.45, 0.35), 0.25), 0.78, 0.38)
    results.append(finalize_and_save("F09_Game_Over_R2_Retenu.wav", simple_reverb(buf, 0.20, 0.35)))

    return results


# ==============================================================================
# F10 — Frutiger Aero / Biome 39B / Météo Aqua (6 prototypes)
# ==============================================================================

def synth_f10() -> List[Dict[str, object]]:
    results: List[Dict[str, object]] = []

    # 1. F10_Aero_UI_Pop_Retenu.wav (0.15 s : bulle FM glossy + cristal)
    n = int(0.16 * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    mix_into(buf, pan_stereo(water_droplet(480.0, 1280.0, 0.11, seed=101), 0.0), 0.0, 0.85)
    mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(84), 0.13, 0.42), 0.15), 0.012, 0.42)
    results.append(finalize_and_save("F10_Aero_UI_Pop_Retenu.wav", simple_reverb(buf, 0.14, 0.25)))

    # 2. F10_Aero_WaterDrop_Chime_Retenu.wav (0.64 s : goutte aquatique pure + accord verre doux)
    n = int(0.64 * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    mix_into(buf, pan_stereo(water_droplet(420.0, 1420.0, 0.14, seed=102), -0.15), 0.0, 0.82)
    mix_into(buf, pan_stereo(water_droplet(640.0, 1860.0, 0.12, seed=103), 0.25), 0.09, 0.55)
    for i, m in enumerate([74, 79, 83, 86]):
        mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(m), 0.46, 0.45), (i - 1.5) * 0.22), 0.07 + i * 0.045, 0.46)
    results.append(finalize_and_save("F10_Aero_WaterDrop_Chime_Retenu.wav", simple_reverb(buf, 0.22, 0.36)))

    # 3. F10_Aero_Crystal_Harmonic_R1_Rejete.wav (VETO R1 : verre strident 4.8 kHz fatigant)
    n = int(0.75 * SR)
    t = np.arange(n) / SR
    screech = (
        np.sin(2.0 * math.pi * 4650.0 * t) * 0.65
        + np.sin(2.0 * math.pi * 5180.0 * t) * 0.45
    ) * adsr_env(n, 0.004, 0.10, 0.7, 0.25)
    results.append(finalize_and_save("F10_Aero_Crystal_Harmonic_R1_Rejete.wav", pan_stereo(screech, 0.0)))

    # 4. F10_Aero_Crystal_Harmonic_R2_Retenu.wav (Round 2 retenu : célesta-verre 1.0-3.0 kHz soyeux)
    n = int(0.85 * SR)
    buf = np.zeros((n, 2), dtype=np.float64)
    for i, m in enumerate([72, 76, 79, 83, 86]):
        mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(m), 0.68, 0.38), (i - 2) * 0.22), i * 0.048, 0.48)
    mix_into(buf, pan_stereo(water_droplet(560.0, 1320.0, 0.13, seed=104), 0.0), 0.02, 0.40)
    results.append(finalize_and_save("F10_Aero_Crystal_Harmonic_R2_Retenu.wav", simple_reverb(fft_bandpass(buf, 220.0, 3600.0), 0.24, 0.38)))

    # 5. F10_Amb_FrutigerAero_Loop_Retenu.wav (6.000 s loop : bulles aquatiques douces + fontaine + reflets cristal)
    dur_s = 6.0
    n_target = int(dur_s * SR)
    n_ext = n_target + int(0.35 * SR)
    rng = np.random.default_rng(105)
    t = np.arange(n_ext, dtype=np.float64) / SR
    # Fontaine douce filtrée (400-2200 Hz)
    stream_l = fft_bandpass(rng.standard_normal(n_ext), 380.0, 2100.0) * (0.22 + 0.08 * np.sin(2.0 * math.pi * 0.5 * t))
    stream_r = fft_bandpass(rng.standard_normal(n_ext), 400.0, 2200.0) * (0.22 + 0.08 * np.cos(2.0 * math.pi * 0.5 * t))
    buf = np.stack([stream_l, stream_r], axis=1)
    # Bulles aléatoires douces
    for k in range(18):
        pos = 0.2 + k * 0.32
        f1 = 360.0 + (k % 5) * 90.0
        f2 = f1 * 2.1
        pan = math.sin(k * 1.7) * 0.65
        mix_into(buf, pan_stereo(water_droplet(f1, f2, 0.11, seed=200 + k), pan), pos, 0.42)
    # 3 reflets harmoniques doux
    for pos, m, pan in [(1.1, 79, -0.4), (3.1, 83, 0.4), (4.9, 86, 0.0)]:
        mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(m), 0.70, 0.32), pan), pos, 0.24)
    results.append(finalize_and_save("F10_Amb_FrutigerAero_Loop_Retenu.wav", make_seamless_loop(simple_reverb(buf, 0.22, 0.35), n_target, 0.30), is_loop=True))

    # 6. F10_Music_FrutigerAero_Loop_Retenu.wav (8.000 s loop : piano électrique aqua + arpège bulles Y2K)
    dur_s = 8.0
    n_target = int(dur_s * SR)
    n_ext = n_target + int(0.40 * SR)
    buf = np.zeros((n_ext, 2), dtype=np.float64)
    aero_chords = [
        (53, [65, 69, 72, 76]),  # Fmaj7
        (55, [67, 71, 74, 79]),  # G6
        (52, [64, 67, 71, 74]),  # Em7
        (57, [69, 72, 76, 79]),  # Am7
    ]
    for bar in range(4):
        bass_m, notes = aero_chords[bar]
        tb = bar * 2.0
        # Pad glossy aqua
        for idx, nm in enumerate(notes):
            np_len = int(2.2 * SR)
            tp = np.arange(np_len) / SR
            f = midi_to_hz(nm)
            ep = (np.sin(2.0 * math.pi * f * tp) + 0.22 * np.sin(4.0 * math.pi * f * tp)) * adsr_env(np_len, 0.14, 0.3, 0.65, 0.3)
            mix_into(buf, pan_stereo(ep, (idx - 1.5) * 0.25), tb, 0.16)
        # Basse douce
        mix_into(buf, pan_stereo(marimba_note(midi_to_hz(bass_m), 0.75, 0.20), 0.0), tb, 0.40)
        mix_into(buf, pan_stereo(marimba_note(midi_to_hz(bass_m + 7), 0.55, 0.20), 0.0), tb + 1.0, 0.32)
        # Arpège cristal-bulles (4 notes par mesure)
        for j, nm in enumerate(notes):
            mix_into(buf, pan_stereo(glass_chime_note(midi_to_hz(nm + 12), 0.42, 0.40), (j - 1.5) * 0.3), tb + j * 0.5, 0.36)
            if j % 2 == 0:
                mix_into(buf, pan_stereo(water_droplet(620.0 + j * 90.0, 1480.0 + j * 120.0, 0.10, seed=300 + bar * 4 + j), -0.35 if j == 0 else 0.35), tb + j * 0.5 + 0.25, 0.26)
    buf = simple_reverb(fft_bandpass(buf, 110.0, 3800.0), 0.22, 0.36)
    results.append(finalize_and_save("F10_Music_FrutigerAero_Loop_Retenu.wav", make_seamless_loop(buf, n_target, 0.35), is_loop=True))

    return results


def main() -> None:
    all_reports: List[Dict[str, object]] = []
    all_reports.extend(synth_f06())
    all_reports.extend(synth_f07())
    all_reports.extend(synth_f08())
    all_reports.extend(synth_f09())
    all_reports.extend(synth_f10())

    shas = [r["sha256"] for r in all_reports]
    unique_shas = len(set(shas))
    print(f"=== SYNTHÈSE BATCH 2 TERMINÉE : {len(all_reports)} fichiers .wav ({unique_shas} SHA-256 uniques) ===")
    for r in all_reports:
        print(
            f"  {r['file']:42s} | ch={r['channels']} | dur={r['duration_s']:6.4f}s "
            f"| peak={r['peak_dbfs']:5.2f} dBFS | clip={r['clipped']} | dc={r['dc_offset']:.5f} "
            f"| 300-4k={r['mobile_300_4k_pct']:5.1f}% | 2.5-5k={r['harsh_2k5_5k_pct']:5.1f}% | loop_disc={r['loop_disc']:.5f}"
        )


if __name__ == "__main__":
    main()
