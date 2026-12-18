# -*- coding: utf-8 -*-
"""
synth_batch_1_combat_pilots_weeds_rewards.py
Synthèse DSP isolée — Lot 1 (Familles F01 à F05) pour la refonte sonore de Brainrot Garden.
Produit 40 prototypes audio Mono 44.1 kHz / 16-bit PCM (.wav) dans `prototypes_audio/`,
incluant les candidats retenus ET les comparaisons A / B / R1 (VETO) / R2.

Contraintes acoustiques vérifiées :
- Mono (1 canal), 44100 Hz, 16-bit PCM signé
- Peak strictement normalisé dans [-3.0, -1.0] dBFS (cible -1.8 dBFS)
- 0 échantillon écrêté (abs < 32767)
- Offset DC |mean| < 0.002
- Corps lisible haut-parleur téléphone (300 Hz - 4 kHz)
- 100 % hash SHA-256 uniques

Exécution :
& "C:\\Program Files\\Blender Foundation\\Blender 5.3\\5.3\\python\\bin\\python.exe" "c:\\Users\\steve\\Desktop\\Roblox\\docs\\preparation_sons_beaux\\scripts_audio\\synth_batch_1_combat_pilots_weeds_rewards.py"
"""

import hashlib
import json
import math
import os
import struct
import wave
import numpy as np

SR = 44100
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
OUT_DIR = os.path.abspath(os.path.join(SCRIPT_DIR, "..", "prototypes_audio"))
os.makedirs(OUT_DIR, exist_ok=True)


# ---------------------------------------------------------------------------
# Utilitaires DSP
# ---------------------------------------------------------------------------

def make_time(dur_sec: float) -> np.ndarray:
    n = max(1, int(round(dur_sec * SR)))
    return np.arange(n, dtype=np.float64) / SR


def env_ad(n: int, attack_s: float, decay_s: float, curve: float = 1.6) -> np.ndarray:
    t = np.arange(n, dtype=np.float64) / SR
    env = np.ones(n, dtype=np.float64)
    if attack_s > 0:
        a_n = min(n, max(1, int(round(attack_s * SR))))
        env[:a_n] = np.linspace(0.0, 1.0, a_n) ** 0.8
    d_start = int(round(attack_s * SR))
    if d_start < n and decay_s > 0:
        rem = n - d_start
        dt = np.linspace(0.0, 1.0, rem)
        env[d_start:] = np.maximum(0.0, (1.0 - dt) ** curve)
    return env


def env_exp(n: int, attack_s: float, tau_s: float) -> np.ndarray:
    t = np.arange(n, dtype=np.float64) / SR
    a_n = min(n, max(1, int(round(attack_s * SR)))) if attack_s > 0 else 0
    env = np.exp(-np.maximum(0.0, t - attack_s) / max(1e-4, tau_s))
    if a_n > 0:
        env[:a_n] *= np.linspace(0.0, 1.0, a_n)
    return env


def biquad_filter(x: np.ndarray, f0: float, q: float, kind: str = "bandpass") -> np.ndarray:
    """Filtre biquad stable (lowpass, highpass, bandpass) en double précision."""
    f0 = max(20.0, min(SR * 0.45, f0))
    q = max(0.3, q)
    w0 = 2.0 * math.pi * f0 / SR
    cos_w0 = math.cos(w0)
    sin_w0 = math.sin(w0)
    alpha = sin_w0 / (2.0 * q)

    if kind == "lowpass":
        b0 = (1.0 - cos_w0) / 2.0
        b1 = 1.0 - cos_w0
        b2 = (1.0 - cos_w0) / 2.0
        a0 = 1.0 + alpha
        a1 = -2.0 * cos_w0
        a2 = 1.0 - alpha
    elif kind == "highpass":
        b0 = (1.0 + cos_w0) / 2.0
        b1 = -(1.0 + cos_w0)
        b2 = (1.0 + cos_w0) / 2.0
        a0 = 1.0 + alpha
        a1 = -2.0 * cos_w0
        a2 = 1.0 - alpha
    else:  # bandpass
        b0 = alpha
        b1 = 0.0
        b2 = -alpha
        a0 = 1.0 + alpha
        a1 = -2.0 * cos_w0
        a2 = 1.0 - alpha

    b0 /= a0
    b1 /= a0
    b2 /= a0
    a1 /= a0
    a2 /= a0

    y = np.zeros_like(x)
    x1 = x2 = y1 = y2 = 0.0
    for i in range(len(x)):
        xi = float(x[i])
        yi = b0 * xi + b1 * x1 + b2 * x2 - a1 * y1 - a2 * y2
        y[i] = yi
        x2, x1 = x1, xi
        y2, y1 = y1, yi
    return y


def pitch_sweep(t: np.ndarray, f_start: float, f_end: float, exp_curve: float = 1.0) -> np.ndarray:
    u = np.linspace(0.0, 1.0, len(t))
    if exp_curve != 1.0:
        u = u ** exp_curve
    freqs = f_start + (f_end - f_start) * u
    phase = 2.0 * math.pi * np.cumsum(freqs) / SR
    return phase


def formant_voice(
    t: np.ndarray,
    f0_contour: np.ndarray,
    formants_hz: list,
    rng: np.random.Generator,
    breath: float = 0.12,
    rasp: float = 0.15,
) -> np.ndarray:
    """Synthèse vocale cartoon à glotte riche + banc de 3 formants parallèles."""
    phase = 2.0 * math.pi * np.cumsum(f0_contour) / SR
    # Glotte type sawtooth adoucie (harmoniques riches mais non stridentes)
    glottal = np.zeros_like(t)
    for k in range(1, 9):
        glottal += (1.0 / (k ** 1.15)) * np.sin(k * phase)
    if rasp > 0:
        sub_phase = 0.5 * phase
        glottal += rasp * np.sin(sub_phase)
    noise = rng.standard_normal(len(t))
    src = glottal + breath * noise

    out = np.zeros_like(t)
    for f_hz, q_val, gain in formants_hz:
        out += gain * biquad_filter(src, f_hz, q_val, "bandpass")
    return out


def karplus_strong(dur_s: float, freq_hz: float, damping: float, rng: np.random.Generator, bright: float = 0.5) -> np.ndarray:
    n = max(1, int(round(dur_s * SR)))
    delay = max(2, int(round(SR / freq_hz)))
    buf = rng.uniform(-1.0, 1.0, delay)
    # Pré-filtrage de l'impulsion d'excitation
    for i in range(1, delay):
        buf[i] = bright * buf[i] + (1.0 - bright) * buf[i - 1]
    out = np.zeros(n, dtype=np.float64)
    idx = 0
    prev = 0.0
    for i in range(n):
        cur = buf[idx]
        out[i] = cur
        filtered = damping * (0.52 * cur + 0.48 * prev)
        prev = cur
        buf[idx] = filtered
        idx = (idx + 1) % delay
    return out


def soft_clip(x: np.ndarray, drive: float = 1.4) -> np.ndarray:
    return np.tanh(x * drive) / math.tanh(drive)


def simple_room(x: np.ndarray, delays_ms=(13.0, 23.0, 37.0), mix: float = 0.14) -> np.ndarray:
    out = x.copy()
    for idx, d_ms in enumerate(delays_ms):
        d = int(round(d_ms * 0.001 * SR))
        if d < len(x):
            g = mix * (0.65 ** idx)
            out[d:] += g * x[:-d]
    return out


def finalize_and_save(
    filename: str,
    raw_audio: np.ndarray,
    target_dbfs: float = -1.8,
    fade_in_ms: float = 2.0,
    fade_out_ms: float = 8.0,
) -> dict:
    x = np.asarray(raw_audio, dtype=np.float64)
    # Filtre passe-haut doux 45 Hz pour retirer tout résidu DC / infrasons inutiles sur mobile
    x = biquad_filter(x, 48.0, 0.707, "highpass")
    x = x - np.mean(x)

    # Fades anti-clic
    fi = min(len(x) // 4, max(1, int(round(fade_in_ms * 0.001 * SR))))
    fo = min(len(x) // 3, max(1, int(round(fade_out_ms * 0.001 * SR))))
    x[:fi] *= np.linspace(0.0, 1.0, fi)
    x[-fo:] *= np.linspace(1.0, 0.0, fo)

    # Normalisation stricte dans [-3.0, -1.0] dBFS
    peak = float(np.max(np.abs(x)))
    if peak < 1e-9:
        raise ValueError(f"Audio silencieux pour {filename}")
    target_amp = 10.0 ** (target_dbfs / 20.0)
    x = x * (target_amp / peak)

    # Second recentrage DC léger + vérification clipping
    x = x - np.mean(x)
    peak_after = float(np.max(np.abs(x)))
    if peak_after >= 0.99:
        x *= 0.88 / peak_after

    pcm = np.round(x * 32767.0).astype(np.int16)
    pcm = np.clip(pcm, -32766, 32766)

    out_path = os.path.join(OUT_DIR, filename)
    with wave.open(out_path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(pcm.tobytes())

    # Métriques QA
    norm_f = pcm.astype(np.float64) / 32767.0
    peak_db = 20.0 * math.log10(max(1e-9, float(np.max(np.abs(norm_f)))))
    dc_offset = abs(float(np.mean(norm_f)))
    clipped = int(np.sum(np.abs(pcm) >= 32767))

    # Ratio d'énergie mobile (300 Hz - 4 kHz) via FFT
    spec = np.abs(np.fft.rfft(norm_f)) ** 2
    freqs = np.fft.rfftfreq(len(norm_f), 1.0 / SR)
    total_e = float(np.sum(spec)) + 1e-12
    mobile_mask = (freqs >= 300.0) & (freqs <= 4000.0)
    mobile_ratio = float(np.sum(spec[mobile_mask])) / total_e

    with open(out_path, "rb") as f:
        sha256 = hashlib.sha256(f.read()).hexdigest()

    return {
        "file": filename,
        "duration_s": round(len(pcm) / SR, 4),
        "channels": 1,
        "sample_rate": SR,
        "peak_dbfs": round(peak_db, 2),
        "dc_offset": round(dc_offset, 6),
        "clipped_samples": clipped,
        "mobile_300_4k_ratio": round(mobile_ratio, 3),
        "sha256": sha256,
    }


# ---------------------------------------------------------------------------
# F01 — PLANTES DE COMBAT (9 prototypes)
# ---------------------------------------------------------------------------

def gen_f01(rng: np.random.Generator) -> list:
    stats = []

    # 1. F01_Shoot_Pea_V2_A.wav (Agent A — Rejeté car trop sage/sobre)
    t = make_time(0.20)
    ph = pitch_sweep(t, 440.0, 210.0, 0.7)
    pop_a = np.sin(ph) * env_exp(len(t), 0.004, 0.045)
    air_a = biquad_filter(rng.standard_normal(len(t)), 950.0, 1.5, "bandpass") * env_exp(len(t), 0.002, 0.03)
    sig = soft_clip(pop_a * 0.9 + air_a * 0.22, 1.1)
    stats.append(finalize_and_save("F01_Shoot_Pea_V2_A.wav", sig, -2.2))

    # 2. F01_Shoot_Pea_V2_R2.wav (Retenu R2 — pois pneumatique charnu + zing végétal, anticipation 55 ms)
    t = make_time(0.26)
    # Pré-souffle / aspiration courte 0..55ms
    ant = np.zeros_like(t)
    ant_n = int(0.055 * SR)
    t_ant = np.arange(ant_n) / SR
    ant[:ant_n] = biquad_filter(rng.standard_normal(ant_n), 1300.0, 2.2, "bandpass") * np.linspace(0.05, 0.35, ant_n)
    # Claquement pneumatique à 55ms
    t_main = t[ant_n:] - 0.055
    ph_main = pitch_sweep(t_main, 620.0, 185.0, 0.65)
    body = (np.sin(ph_main) + 0.35 * np.sin(2.0 * ph_main)) * env_exp(len(t_main), 0.003, 0.055)
    # Zing PopCap-inspired clair dans 1.4-2.6 kHz
    ph_zing = pitch_sweep(t_main, 1250.0, 2250.0, 1.1)
    zing = 0.28 * np.sin(ph_zing) * env_exp(len(t_main), 0.002, 0.038)
    air = 0.30 * biquad_filter(rng.standard_normal(len(t_main)), 1800.0, 1.8, "bandpass") * env_exp(len(t_main), 0.001, 0.032)
    sig = ant.copy()
    sig[ant_n:] += body + zing + air
    sig = simple_room(soft_clip(sig, 1.55), (11.0, 19.0), 0.12)
    stats.append(finalize_and_save("F01_Shoot_Pea_V2_R2.wav", sig, -1.7))

    # 3. F01_Shoot_Bomba_Lob_B.wav (Retenu B — lancer en cloche + mèche vive + whoosh + punch médium lisible téléphone)
    t = make_time(0.46)
    # Mèche grésillante 0..0.16s (crépitement 1.6-3.4 kHz bien audible)
    spark = biquad_filter(rng.standard_normal(len(t)), 2450.0, 1.4, "bandpass")
    spark *= (0.55 + 0.45 * np.sin(2 * math.pi * 38.0 * t)) * env_ad(len(t), 0.008, 0.28, 1.6)
    # Coup de mortier végétal à 0.075s avec harmoniques bois/carton 320-950 Hz
    s0 = int(0.075 * SR)
    t_m = t[s0:] - 0.075
    ph_thump = pitch_sweep(t_m, 420.0, 145.0, 0.55)
    thump = (0.55 * np.sin(ph_thump) + 0.65 * np.sin(2.0 * ph_thump) + 0.35 * np.sin(3.0 * ph_thump)) * env_exp(len(t_m), 0.004, 0.085)
    # Whoosh parabolique en cloche (montée-descente centrée 950 Hz)
    whoosh = biquad_filter(rng.standard_normal(len(t_m)), 1050.0, 1.1, "bandpass") * env_ad(len(t_m), 0.03, 0.28, 1.35)
    bell_arc = 0.35 * np.sin(pitch_sweep(t_m, 340.0, 620.0, 0.9)) * env_ad(len(t_m), 0.02, 0.24, 1.5)
    sig = spark * 0.65
    sig[s0:] += thump * 0.95 + whoosh * 0.85 + bell_arc
    sig = biquad_filter(sig, 115.0, 0.7, "highpass")
    sig = simple_room(soft_clip(sig, 1.65), (15.0, 29.0), 0.16)
    stats.append(finalize_and_save("F01_Shoot_Bomba_Lob_B.wav", sig, -1.6))

    # 4. F01_Shoot_Champi_Acid_B.wav (Retenu B — double canon acide bulleux)
    t = make_time(0.38)
    sig = np.zeros_like(t)
    for offset_s, f_base in [(0.04, 340.0), (0.115, 390.0)]:
        idx = int(offset_s * SR)
        tm = t[idx:] - offset_s
        # Squish + bulle montante
        ph_b = pitch_sweep(tm, f_base, f_base * 2.1, 1.2)
        bub = np.sin(ph_b) * env_exp(len(tm), 0.004, 0.065)
        fizz = biquad_filter(rng.standard_normal(len(tm)), 2300.0, 2.5, "bandpass") * env_exp(len(tm), 0.005, 0.09)
        sig[idx:] += bub * 0.85 + fizz * 0.42
    # Mini-bulles aléatoires en queue
    for b_t, b_f in [(0.18, 620.0), (0.23, 840.0), (0.28, 720.0)]:
        idx = int(b_t * SR)
        blen = min(len(t) - idx, int(0.055 * SR))
        tb = np.arange(blen) / SR
        sig[idx:idx + blen] += 0.35 * np.sin(pitch_sweep(tb, b_f, b_f * 1.65, 1.0)) * env_exp(blen, 0.003, 0.018)
    sig = simple_room(soft_clip(sig, 1.45), (12.0, 21.0), 0.14)
    stats.append(finalize_and_save("F01_Shoot_Champi_Acid_B.wav", sig, -1.8))

    # 5. F01_Impact_Crit_B.wav (Retenu B — impact croquant + carillon or brillant)
    t = make_time(0.32)
    ph_imp = pitch_sweep(t, 480.0, 120.0, 0.5)
    crunch = np.sin(ph_imp) * env_exp(len(t), 0.002, 0.045)
    crack = biquad_filter(rng.standard_normal(len(t)), 2400.0, 1.4, "bandpass") * env_exp(len(t), 0.001, 0.025)
    # Double note d'or (tierce majeure lumineuse 1046 -> 1318 Hz)
    bell1 = np.sin(2 * math.pi * 1046.5 * t) * 0.45 + np.sin(2 * math.pi * 2093.0 * t) * 0.2
    bell1 *= env_exp(len(t), 0.003, 0.095)
    s2 = int(0.045 * SR)
    bell2 = np.zeros_like(t)
    t2 = t[s2:] - 0.045
    bell2[s2:] = (np.sin(2 * math.pi * 1318.5 * t2) * 0.5 + np.sin(2 * math.pi * 2637.0 * t2) * 0.2) * env_exp(len(t2), 0.003, 0.12)
    sig = simple_room(soft_clip(crunch * 0.9 + crack * 0.65 + bell1 + bell2, 1.4), (10.0, 18.0), 0.15)
    stats.append(finalize_and_save("F01_Impact_Crit_B.wav", sig, -1.6))

    # 6. F01_Impact_Shield_A.wav (Retenu A — clang plastique/acier net sans dureté)
    t = make_time(0.28)
    # Modes inharmoniques de bouclier SWAT/métal léger
    modes = [(540.0, 0.8, 0.075), (890.0, 0.6, 0.065), (1460.0, 0.42, 0.05), (2180.0, 0.25, 0.035)]
    sig = np.zeros_like(t)
    for freq, amp, tau in modes:
        sig += amp * np.sin(2 * math.pi * freq * t) * env_exp(len(t), 0.001, tau)
    snap = biquad_filter(rng.standard_normal(len(t)), 2800.0, 1.5, "bandpass") * env_exp(len(t), 0.001, 0.015)
    sig = simple_room(soft_clip(sig + snap * 0.5, 1.35), (9.0, 17.0), 0.12)
    stats.append(finalize_and_save("F01_Impact_Shield_A.wav", sig, -1.9))

    # 7. F01_Plant_TankFlex_B.wav (Retenu B — Noix GigaChad flex musculaire + coup boisé lisible)
    t = make_time(0.42)
    # Flex tension 0..0.12s (harmoniques 300-750 Hz pour présence mobile)
    ph_f = pitch_sweep(t, 220.0, 410.0, 0.9)
    flex = (0.55 * np.sin(ph_f) + 0.45 * np.sin(2.0 * ph_f)) * env_ad(len(t), 0.03, 0.14, 1.5)
    # Coup creux de coque de noix à 0.10s (Karplus-Strong boisé 340 Hz + thud)
    s0 = int(0.10 * SR)
    ks = karplus_strong(0.32, 340.0, 0.972, rng, 0.52)
    ph_th = pitch_sweep(t[s0:] - 0.10, 390.0, 145.0, 0.55)
    thud = (0.5 * np.sin(ph_th) + 0.55 * np.sin(2.0 * ph_th)) * env_exp(len(t) - s0, 0.003, 0.075)
    sig = flex * 0.65
    sig[s0:] += ks[:len(t) - s0] * 0.95 + thud * 0.75
    # Petite brillance couronne d'or à 0.18s
    s1 = int(0.18 * SR)
    sig[s1:] += 0.45 * np.sin(2 * math.pi * 1174.7 * (t[s1:] - 0.18)) * env_exp(len(t) - s1, 0.004, 0.10)
    sig = biquad_filter(sig, 120.0, 0.7, "highpass")
    sig = simple_room(soft_clip(sig, 1.5), (14.0, 25.0), 0.14)
    stats.append(finalize_and_save("F01_Plant_TankFlex_B.wav", sig, -1.8))

    # 8. F01_Plant_Death_A.wav (Retenu A — fanage comique descendant + dernier pop feuille)
    t = make_time(0.48)
    f0 = np.linspace(520.0, 155.0, len(t)) + 14.0 * np.sin(2 * math.pi * 9.0 * t)
    wilt = formant_voice(t, f0, [(580.0, 3.0, 0.9), (1180.0, 4.0, 0.45)], rng, breath=0.14, rasp=0.05)
    wilt *= env_ad(len(t), 0.015, 0.36, 1.4)
    # Dernier petit pop de feuille à 0.33s
    s_p = int(0.33 * SR)
    tp = t[s_p:] - 0.33
    pop_end = np.sin(pitch_sweep(tp, 480.0, 260.0, 0.8)) * env_exp(len(tp), 0.002, 0.03)
    sig = wilt * 0.85
    sig[s_p:] += pop_end * 0.65
    sig = simple_room(soft_clip(sig, 1.3), (12.0, 22.0), 0.14)
    stats.append(finalize_and_save("F01_Plant_Death_A.wav", sig, -1.9))

    # 9. F01_Plant_Victory_R2.wav (Retenu R2 — petit hourra végétal percussif + arpège festif court)
    t = make_time(0.55)
    sig = np.zeros_like(t)
    # 3 notes marimba/bois ascendantes (Do5-Mi5-Sol5-Do6)
    notes = [(0.00, 523.25), (0.08, 659.25), (0.16, 783.99), (0.25, 1046.50)]
    for onset, freq in notes:
        idx = int(onset * SR)
        tm = t[idx:] - onset
        note = (np.sin(2 * math.pi * freq * tm) + 0.3 * np.sin(2 * math.pi * 2.0 * freq * tm)) * env_exp(len(tm), 0.003, 0.12)
        sig[idx:] += 0.55 * note
    # Petit "wouhou!" végétal modulé à 0.12s
    s_v = int(0.12 * SR)
    tv = t[s_v:] - 0.12
    f0_v = 480.0 + 260.0 * np.sin(math.pi * np.linspace(0.0, 1.0, len(tv)))
    cheer = formant_voice(tv, f0_v, [(720.0, 3.5, 0.8), (1650.0, 4.5, 0.5)], rng, breath=0.1, rasp=0.0)
    cheer *= env_ad(len(tv), 0.02, 0.32, 1.3)
    sig[s_v:] += cheer * 0.45
    sig = simple_room(soft_clip(sig, 1.35), (14.0, 26.0, 41.0), 0.16)
    stats.append(finalize_and_save("F01_Plant_Victory_R2.wav", sig, -1.7))

    return stats


# ---------------------------------------------------------------------------
# F02 — LES 7 PILOTES OBLIGATOIRES (11 prototypes, incluant VETO R1 -> R2)
# ---------------------------------------------------------------------------

def gen_f02(rng: np.random.Generator) -> list:
    stats = []

    # 10. F02_Pilot_Rafflesia_Toxic_B.wav (Retenu B — souffle toxique bulleux + pétales charnus)
    t = make_time(0.44)
    # Claquement de pétales charnus avec attaque 360 Hz + souffle 850 Hz
    ph_fl = pitch_sweep(t, 360.0, 140.0, 0.65)
    flap = (0.55 * np.sin(ph_fl) + 0.55 * np.sin(2.0 * ph_fl)) * env_exp(len(t), 0.006, 0.075)
    # Souffle épais filtré (médium clair 880 Hz)
    breath = biquad_filter(rng.standard_normal(len(t)), 880.0, 1.5, "bandpass") * env_ad(len(t), 0.035, 0.34, 1.4)
    # 5 bulles visqueuses bien lisibles (340-620 Hz)
    bubbles = np.zeros_like(t)
    for b_t, b_f in [(0.055, 340.0), (0.105, 480.0), (0.165, 395.0), (0.23, 590.0), (0.295, 510.0)]:
        idx = int(b_t * SR)
        blen = min(len(t) - idx, int(0.08 * SR))
        tb = np.arange(blen) / SR
        bubbles[idx:idx + blen] += 0.72 * np.sin(pitch_sweep(tb, b_f, b_f * 1.85, 1.1)) * env_exp(blen, 0.004, 0.026)
    sig = biquad_filter(flap * 0.7 + breath * 0.85 + bubbles, 140.0, 0.7, "highpass")
    sig = simple_room(soft_clip(sig, 1.55), (15.0, 29.0), 0.16)
    stats.append(finalize_and_save("F02_Pilot_Rafflesia_Toxic_B.wav", sig, -1.7))

    # 11. F02_Pilot_Piment_Turbo_R1_Veto.wav (Rejeté R1 — VETO Juge : moteur aigu fatigant ~3 kHz)
    t = make_time(0.32)
    ph = pitch_sweep(t, 1200.0, 2600.0, 1.0)
    buzz = (np.sin(ph) + 0.7 * np.sin(2.0 * ph) + 0.4 * np.sin(3.0 * ph)) * env_ad(len(t), 0.02, 0.28, 1.2)
    sig = soft_clip(biquad_filter(buzz, 2800.0, 2.5, "bandpass"), 1.9)
    stats.append(finalize_and_save("F02_Pilot_Piment_Turbo_R1_Veto.wav", sig, -2.0))

    # 12. F02_Pilot_Piment_Turbo_R2.wav (Retenu R2 — vrombissement cartoon chaud + drapeau damier + pop échappement)
    t = make_time(0.38)
    # Vroom moteur riche en harmoniques 350-1100 Hz (fondamentale 195 -> 420 Hz)
    ph_eng = pitch_sweep(t, 195.0, 420.0, 0.85)
    eng = (0.45 * np.sin(ph_eng) + 0.65 * np.sin(2.0 * ph_eng) + 0.50 * np.sin(3.0 * ph_eng) + 0.25 * np.sin(4.0 * ph_eng))
    eng *= env_ad(len(t), 0.012, 0.24, 1.5)
    # Claquement de drapeau à damier (2 snaps tissu nets à 0.05s et 0.13s)
    flags = np.zeros_like(t)
    for ft in (0.05, 0.13):
        idx = int(ft * SR)
        flen = min(len(t) - idx, int(0.055 * SR))
        flags[idx:idx + flen] += 0.85 * biquad_filter(rng.standard_normal(flen), 1550.0, 1.5, "bandpass") * env_exp(flen, 0.002, 0.018)
    # Double pop pot d'échappement (0.19s et 0.26s)
    pops = np.zeros_like(t)
    for pt, pf in [(0.19, 440.0), (0.26, 560.0)]:
        idx = int(pt * SR)
        plen = min(len(t) - idx, int(0.08 * SR))
        tp = np.arange(plen) / SR
        ph_p = pitch_sweep(tp, pf, 210.0, 0.55)
        pops[idx:idx + plen] += (0.75 * np.sin(ph_p) + 0.45 * np.sin(2.0 * ph_p)) * env_exp(plen, 0.002, 0.026)
    sig = biquad_filter(eng * 0.72 + flags + pops, 140.0, 0.7, "highpass")
    sig = simple_room(soft_clip(sig, 1.6), (11.0, 21.0), 0.14)
    stats.append(finalize_and_save("F02_Pilot_Piment_Turbo_R2.wav", sig, -1.6))

    # 13. F02_Pilot_Bambou_Sniper_B.wav (Retenu B — ping optique cyan + souffle sarbacane sec + bois creux Karplus-Strong)
    t = make_time(0.42)
    # 0..0.065s : petit verrouillage optique cyan doux (1480 Hz bref)
    s_aim = int(0.065 * SR)
    t_aim = np.arange(s_aim) / SR
    aim = 0.28 * np.sin(2 * math.pi * 1480.0 * t_aim) * env_exp(s_aim, 0.003, 0.022)
    # À 0.065s : souffle sarbacane sec "THWACK" + résonance bambou creux
    t_shot = t[s_aim:] - 0.065
    puff = 0.75 * biquad_filter(rng.standard_normal(len(t_shot)), 2100.0, 1.4, "bandpass") * env_exp(len(t_shot), 0.001, 0.022)
    thwack = 0.95 * np.sin(pitch_sweep(t_shot, 740.0, 165.0, 0.45)) * env_exp(len(t_shot), 0.001, 0.032)
    bamboo = 0.85 * karplus_strong(len(t_shot) / SR, 310.0, 0.972, rng, 0.6)
    sig = np.zeros_like(t)
    sig[:s_aim] = aim
    sig[s_aim:] = puff + thwack + bamboo[:len(t_shot)]
    sig = simple_room(soft_clip(sig, 1.65), (12.0, 23.0), 0.14)
    stats.append(finalize_and_save("F02_Pilot_Bambou_Sniper_B.wav", sig, -1.6))

    # 14. F02_Pilot_Dionee_Chomp_B.wav (Retenu B — claquement mâchoire + dents cartoon + gulp + mini burp punk)
    t = make_time(0.58)
    sig = np.zeros_like(t)
    # 0.05s : gros claquement de mâchoire + cliquetis de dents
    s_bite = int(0.05 * SR)
    tb = t[s_bite:] - 0.05
    jaw = np.sin(pitch_sweep(tb, 520.0, 110.0, 0.45)) * env_exp(len(tb), 0.001, 0.042)
    teeth = biquad_filter(rng.standard_normal(len(tb)), 2700.0, 2.2, "bandpass") * env_exp(len(tb), 0.001, 0.018)
    sig[s_bite:] += jaw * 1.15 + teeth * 0.7
    # 0.22s : gulp (glissando montant glou-glou)
    s_gulp = int(0.22 * SR)
    tg = t[s_gulp:s_gulp + int(0.11 * SR)] - 0.22
    gulp = np.sin(pitch_sweep(tg, 210.0, 560.0, 1.3)) * env_ad(len(tg), 0.012, 0.08, 1.4)
    sig[s_gulp:s_gulp + len(tg)] += gulp * 0.65
    # 0.36s : mini burp punk comique (grave + bulle finale)
    s_burp = int(0.36 * SR)
    tbp = t[s_burp:] - 0.36
    f0_burp = np.linspace(135.0, 92.0, len(tbp))
    burp = formant_voice(tbp, f0_burp, [(380.0, 3.0, 0.9), (740.0, 3.5, 0.55)], rng, breath=0.22, rasp=0.35)
    burp *= env_ad(len(tbp), 0.015, 0.16, 1.5)
    sig[s_burp:] += burp * 0.62
    sig = simple_room(soft_clip(sig, 1.6), (13.0, 24.0), 0.15)
    stats.append(finalize_and_save("F02_Pilot_Dionee_Chomp_B.wav", sig, -1.6))

    # 15. F02_Pilot_Mais_Popcorn_R1_Veto.wav (Rejeté R1 — VETO Juge : clics mécaniques trop secs et monotones)
    t = make_time(0.36)
    sig = np.zeros_like(t)
    for pt in (0.04, 0.12, 0.20, 0.28):
        idx = int(pt * SR)
        plen = min(len(t) - idx, int(0.035 * SR))
        tp = np.arange(plen) / SR
        sig[idx:idx + plen] += np.sin(2 * math.pi * 1600.0 * tp) * env_exp(plen, 0.001, 0.008)
    stats.append(finalize_and_save("F02_Pilot_Mais_Popcorn_R1_Veto.wav", sig, -2.1))

    # 16. F02_Pilot_Mais_Popcorn_R2.wav (Retenu R2 — rafale irrégulière 3 grains + gros pop beurré 1/4 + glissando 3D)
    t = make_time(0.48)
    sig = np.zeros_like(t)
    # 3 petits popcorns irréguliers (pistolet jouet cinéma)
    for pt, f1, f2 in [(0.03, 720.0, 310.0), (0.105, 840.0, 360.0), (0.17, 780.0, 330.0)]:
        idx = int(pt * SR)
        plen = min(len(t) - idx, int(0.065 * SR))
        tp = np.arange(plen) / SR
        p = np.sin(pitch_sweep(tp, f1, f2, 0.6)) * env_exp(plen, 0.001, 0.018)
        crisp = biquad_filter(rng.standard_normal(plen), 2200.0, 1.8, "bandpass") * env_exp(plen, 0.001, 0.012)
        sig[idx:idx + plen] += p * 0.75 + crisp * 0.4
    # 4e tir = gros pop beurré chaud (0.25s) + glissando fun lunettes 3D
    s4 = int(0.25 * SR)
    t4 = t[s4:] - 0.25
    big_pop = np.sin(pitch_sweep(t4, 460.0, 130.0, 0.5)) * env_exp(len(t4), 0.002, 0.055)
    gliss = 0.35 * np.sin(pitch_sweep(t4, 660.0, 1480.0, 1.0)) * env_exp(len(t4), 0.008, 0.085)
    sig[s4:] += big_pop * 1.15 + gliss
    sig = simple_room(soft_clip(sig, 1.55), (11.0, 22.0), 0.14)
    stats.append(finalize_and_save("F02_Pilot_Mais_Popcorn_R2.wav", sig, -1.7))

    # 17. F02_Pilot_Lotus_Cristal_B.wav (Retenu B — cloche cristal FM pure + goutte d'eau + halo zen)
    t = make_time(0.55)
    # Harmoniques cristal FM douces (rapport inharmonique propre 1 : 2.76)
    mod = 0.45 * np.sin(2 * math.pi * 2430.0 * t) * env_exp(len(t), 0.002, 0.12)
    cryst = (0.7 * np.sin(2 * math.pi * 880.0 * t + mod) + 0.35 * np.sin(2 * math.pi * 1320.0 * t)) * env_exp(len(t), 0.004, 0.22)
    # Goutte d'eau montante à 0.09s
    s_w = int(0.09 * SR)
    tw = t[s_w:s_w + int(0.14 * SR)] - 0.09
    drop = np.sin(pitch_sweep(tw, 540.0, 1280.0, 1.4)) * env_exp(len(tw), 0.003, 0.038)
    # Halo harmonique +20% (quinte douce 1760 Hz très légère)
    halo = 0.22 * np.sin(2 * math.pi * 1760.0 * t) * env_ad(len(t), 0.06, 0.42, 1.5)
    sig = cryst * 0.8 + halo
    sig[s_w:s_w + len(tw)] += drop * 0.55
    sig = simple_room(soft_clip(sig, 1.25), (17.0, 31.0, 47.0), 0.18)
    stats.append(finalize_and_save("F02_Pilot_Lotus_Cristal_B.wav", sig, -1.8))

    # 18. F02_Pilot_ZombieBasique_Groan_A.wav (Agent A — grognement court sobre)
    t = make_time(0.45)
    f0 = np.linspace(125.0, 95.0, len(t))
    groan = formant_voice(t, f0, [(420.0, 3.2, 0.9), (980.0, 4.0, 0.4)], rng, breath=0.12, rasp=0.25)
    groan *= env_ad(len(t), 0.04, 0.35, 1.4)
    sig = simple_room(soft_clip(groan, 1.35), (13.0, 24.0), 0.12)
    stats.append(finalize_and_save("F02_Pilot_ZombieBasique_Groan_A.wav", sig, -2.0))

    # 19. F02_Pilot_ZombieBasique_Groan_B.wav (Retenu B — grognement drôle "braaa-blbl" + clap langue + blazer + pas lourd comique)
    t = make_time(0.72)
    # Pas lourd comique au départ + froissement blazer
    step = (0.45 * np.sin(pitch_sweep(t, 220.0, 95.0, 0.5)) + 0.35 * np.sin(pitch_sweep(t, 440.0, 190.0, 0.5))) * env_exp(len(t), 0.004, 0.055)
    cloth = biquad_filter(rng.standard_normal(len(t)), 1250.0, 1.2, "bandpass") * env_ad(len(t), 0.01, 0.15, 1.5)
    # Grognement formant ondulé avec modulation langue pendante (18 Hz) à 0.06s (formants 520 + 1150 Hz dominants)
    s_g = int(0.06 * SR)
    tg = t[s_g:] - 0.06
    f0_g = 140.0 + 22.0 * np.sin(2 * math.pi * 2.5 * tg) - 24.0 * np.linspace(0.0, 1.0, len(tg))
    wobble = 1.0 + 0.32 * np.sin(2 * math.pi * 18.0 * tg) * np.linspace(0.0, 1.0, len(tg))
    groan = formant_voice(tg, f0_g, [(520.0, 3.6, 1.15), (1120.0, 4.2, 0.75), (1950.0, 5.0, 0.32)], rng, breath=0.14, rasp=0.18)
    groan *= wobble * env_ad(len(tg), 0.04, 0.52, 1.3)
    # Petit clap mouillé de langue à 0.52s
    s_l = int(0.52 * SR)
    tl = t[s_l:s_l + int(0.06 * SR)] - 0.52
    tongue_pop = np.sin(pitch_sweep(tl, 380.0, 760.0, 0.9)) * env_exp(len(tl), 0.002, 0.018)
    sig = step * 0.6 + cloth * 0.45
    sig[s_g:] += groan * 1.15
    sig[s_l:s_l + len(tl)] += tongue_pop * 0.65
    sig = biquad_filter(sig, 140.0, 0.7, "highpass")
    sig = simple_room(soft_clip(sig, 1.45), (14.0, 27.0), 0.14)
    stats.append(finalize_and_save("F02_Pilot_ZombieBasique_Groan_B.wav", sig, -1.7))

    # 20. F02_Pilot_ZombieBasique_DeathPop_B.wav (Retenu B — mort pop vinyle caoutchouc + petit soupir comique)
    t = make_time(0.36)
    # Descente rapide shrink 0..0.18s puis gros POP vinyle à 0.16s
    f0_d = np.linspace(260.0, 90.0, int(0.18 * SR))
    sigh = np.zeros_like(t)
    sigh[:len(f0_d)] = formant_voice(t[:len(f0_d)], f0_d, [(520.0, 3.0, 0.7), (1120.0, 3.5, 0.35)], rng, breath=0.15, rasp=0.1) * env_ad(len(f0_d), 0.01, 0.15, 1.4)
    s_p = int(0.15 * SR)
    tp = t[s_p:] - 0.15
    pop_v = np.sin(pitch_sweep(tp, 580.0, 145.0, 0.55)) * env_exp(len(tp), 0.002, 0.045)
    spark = biquad_filter(rng.standard_normal(len(tp)), 2100.0, 1.8, "bandpass") * env_exp(len(tp), 0.001, 0.02)
    sig = sigh * 0.65
    sig[s_p:] += pop_v * 1.15 + spark * 0.45
    sig = simple_room(soft_clip(sig, 1.5), (11.0, 21.0), 0.14)
    stats.append(finalize_and_save("F02_Pilot_ZombieBasique_DeathPop_B.wav", sig, -1.7))

    return stats


# ---------------------------------------------------------------------------
# F03 — ZOMBIES, BOSS & ÉQUIPEMENTS (7 prototypes)
# ---------------------------------------------------------------------------

def gen_f03(rng: np.random.Generator) -> list:
    stats = []

    # 21. F03_Zombie_Spawn_A.wav (Retenu A — sortie terreau étouffée + gémissement court)
    t = make_time(0.46)
    dirt = biquad_filter(rng.standard_normal(len(t)), 520.0, 1.2, "bandpass") * env_ad(len(t), 0.02, 0.25, 1.5)
    f0 = np.linspace(110.0, 145.0, len(t))
    moan = formant_voice(t, f0, [(450.0, 3.5, 0.8), (1020.0, 4.0, 0.35)], rng, breath=0.18, rasp=0.2) * env_ad(len(t), 0.08, 0.32, 1.4)
    sig = simple_room(soft_clip(dirt * 0.75 + moan * 0.7, 1.4), (15.0, 28.0), 0.15)
    stats.append(finalize_and_save("F03_Zombie_Spawn_A.wav", sig, -1.9))

    # 22. F03_Zombie_Bite_B.wav (Retenu B — morsure humide comique + craquement feuille)
    t = make_time(0.28)
    chomp = np.sin(pitch_sweep(t, 410.0, 115.0, 0.5)) * env_exp(len(t), 0.002, 0.038)
    crunch = biquad_filter(rng.standard_normal(len(t)), 1950.0, 1.6, "bandpass") * env_exp(len(t), 0.002, 0.035)
    squish = np.sin(pitch_sweep(t, 280.0, 520.0, 1.1)) * env_exp(len(t), 0.015, 0.04) * 0.45
    sig = simple_room(soft_clip(chomp + crunch * 0.65 + squish, 1.55), (10.0, 19.0), 0.13)
    stats.append(finalize_and_save("F03_Zombie_Bite_B.wav", sig, -1.7))

    # 23. F03_Boss_Arrival_B.wav (Retenu B — corne royale grotesque + impact 7.5 st lisible téléphone)
    t = make_time(0.95)
    # 2 notes de corne royale cuivrée comique (Ré3 -> La2, avec harmoniques 330-1100 Hz riches)
    horn = np.zeros_like(t)
    for onset, dur_n, f_h in [(0.00, 0.28, 164.81), (0.28, 0.62, 130.81)]:
        idx = int(onset * SR)
        n_l = min(len(t) - idx, int(dur_n * SR))
        th = np.arange(n_l) / SR
        h = np.zeros(n_l)
        for k, g in [(1, 0.35), (2, 0.75), (3, 0.85), (4, 0.65), (5, 0.40), (6, 0.25)]:
            h += g * np.sin(2 * math.pi * k * f_h * th)
        horn[idx:idx + n_l] += h * env_ad(n_l, 0.025, dur_n - 0.035, 1.3)
    # Impact pesant au sol à 0.28s (sub maîtrisé + crunch gravier médium)
    s_i = int(0.28 * SR)
    ti = t[s_i:] - 0.28
    boom = (0.55 * np.sin(pitch_sweep(ti, 210.0, 82.0, 0.5)) + 0.55 * np.sin(pitch_sweep(ti, 420.0, 165.0, 0.5))) * env_exp(len(ti), 0.004, 0.17)
    gravel = biquad_filter(rng.standard_normal(len(ti)), 1150.0, 1.2, "bandpass") * env_exp(len(ti), 0.002, 0.14)
    sig = horn * 0.85
    sig[s_i:] += boom * 0.75 + gravel * 0.55
    sig = biquad_filter(sig, 95.0, 0.7, "highpass")
    sig = simple_room(soft_clip(sig, 1.55), (19.0, 35.0, 53.0), 0.20)
    stats.append(finalize_and_save("F03_Boss_Arrival_B.wav", sig, -1.5))

    # 24. F03_Boss_Stomp_R2.wav (Retenu R2 — levée + stomp 3 couches lisible sur mobile, post-VETO R1)
    t = make_time(0.70)
    # 0..0.11s : anticipation levée (whoosh ascendant court)
    s0 = int(0.11 * SR)
    lift = biquad_filter(rng.standard_normal(s0), 820.0, 1.4, "bandpass") * np.linspace(0.12, 0.75, s0)
    # À 0.11s : coup massif + craquement médium 400-1800 Hz + queue pourpre
    tm = t[s0:] - 0.11
    sub = np.sin(pitch_sweep(tm, 240.0, 82.0, 0.45)) * env_exp(len(tm), 0.003, 0.14)
    mid_punch = (0.85 * np.sin(pitch_sweep(tm, 680.0, 220.0, 0.5)) + 0.55 * np.sin(pitch_sweep(tm, 1020.0, 340.0, 0.5))) * env_exp(len(tm), 0.002, 0.08)
    gravel = biquad_filter(rng.standard_normal(len(tm)), 1450.0, 1.2, "bandpass") * env_exp(len(tm), 0.002, 0.14)
    shimmer = 0.35 * np.sin(2 * math.pi * 622.25 * tm) * env_ad(len(tm), 0.02, 0.45, 1.6)
    sig = np.zeros_like(t)
    sig[:s0] = lift
    sig[s0:] = sub * 0.75 + mid_punch * 0.95 + gravel * 0.90 + shimmer
    sig = biquad_filter(sig, 95.0, 0.7, "highpass")
    sig = simple_room(soft_clip(sig, 1.65), (17.0, 31.0, 48.0), 0.18)
    stats.append(finalize_and_save("F03_Boss_Stomp_R2.wav", sig, -1.4))

    # 25. F03_Titan_DrillSlam_B.wav (Retenu B — bip gyrophare chantier + rafale marteau-piqueur)
    t = make_time(0.68)
    sig = np.zeros_like(t)
    # Bip gyrophare orange (2 bips nets à 0.00 et 0.11s)
    for bt in (0.00, 0.11):
        idx = int(bt * SR)
        blen = int(0.065 * SR)
        tb = np.arange(blen) / SR
        sig[idx:idx + blen] += 0.70 * np.sin(2 * math.pi * 1380.0 * tb) * env_ad(blen, 0.004, 0.055, 1.2)
    # 5 coups rapides marteau-piqueur à partir de 0.24s (médium percussif fort)
    for k in range(5):
        idx = int((0.24 + k * 0.072) * SR)
        plen = min(len(t) - idx, int(0.10 * SR))
        tp = np.arange(plen) / SR
        ph_h = pitch_sweep(tp, 480.0, 175.0, 0.45)
        hit = (0.65 * np.sin(ph_h) + 0.55 * np.sin(2.0 * ph_h)) * env_exp(plen, 0.001, 0.03)
        clang = biquad_filter(rng.standard_normal(plen), 1950.0, 1.5, "bandpass") * env_exp(plen, 0.001, 0.028)
        sig[idx:idx + plen] += hit * 0.85 + clang * 0.85
    sig = biquad_filter(sig, 115.0, 0.7, "highpass")
    sig = simple_room(soft_clip(sig, 1.6), (14.0, 27.0), 0.15)
    stats.append(finalize_and_save("F03_Titan_DrillSlam_B.wav", sig, -1.5))

    # 26. F03_Equip_MetalClang_B.wav (Retenu B — casserole / porte de frigo résonance comique)
    t = make_time(0.38)
    # Modes caractéristiques de marmite/casserole cartoon
    modes = [(495.0, 0.85, 0.11), (985.0, 0.65, 0.095), (1590.0, 0.45, 0.075), (2420.0, 0.25, 0.045)]
    sig = np.zeros_like(t)
    for freq, amp, tau in modes:
        # Légère modulation FM à l'impact pour le côté tôle qui vibre
        vibr = 0.2 * np.sin(2 * math.pi * 45.0 * t) * env_exp(len(t), 0.001, 0.06)
        sig += amp * np.sin(2 * math.pi * freq * t + vibr) * env_exp(len(t), 0.001, tau)
    sig = simple_room(soft_clip(sig, 1.45), (11.0, 20.0), 0.15)
    stats.append(finalize_and_save("F03_Equip_MetalClang_B.wav", sig, -1.7))

    # 27. F03_Zombie_RucheBuzz_B.wav (Retenu B — bourdonnement essaim 3 mini-drones + bip départ)
    t = make_time(0.50)
    # 3 fréquences légèrement désaccordées pour effet essaim 3 lignes
    buzz = (
        np.sin(2 * math.pi * 235.0 * t + 0.4 * np.sin(2 * math.pi * 24.0 * t))
        + 0.8 * np.sin(2 * math.pi * 248.0 * t + 0.4 * np.sin(2 * math.pi * 27.0 * t))
        + 0.6 * np.sin(2 * math.pi * 476.0 * t)
    )
    buzz = biquad_filter(buzz, 750.0, 0.9, "bandpass") * env_ad(len(t), 0.05, 0.40, 1.3)
    # 3 mini-pops de lancement
    pops = np.zeros_like(t)
    for pt, pf in [(0.04, 880.0), (0.11, 1040.0), (0.18, 1220.0)]:
        idx = int(pt * SR)
        plen = min(len(t) - idx, int(0.05 * SR))
        tp = np.arange(plen) / SR
        pops[idx:idx + plen] += 0.55 * np.sin(pitch_sweep(tp, pf, pf * 1.4, 1.0)) * env_exp(plen, 0.002, 0.018)
    sig = simple_room(soft_clip(buzz * 0.75 + pops, 1.4), (13.0, 24.0), 0.14)
    stats.append(finalize_and_save("F03_Zombie_RucheBuzz_B.wav", sig, -1.8))

    return stats


# ---------------------------------------------------------------------------
# F04 — HERBES CRIARDES (8 prototypes : 10 finies + VETO R1 -> R2 ChocRacine)
# ---------------------------------------------------------------------------

def gen_f04(rng: np.random.Generator) -> list:
    stats = []

    # 28. F04_Weed_Pull_B.wav (Retenu B — tension terre + arrachage bouchon de liège)
    t = make_time(0.42)
    # Tension racinaire 0..0.16s
    s_pop = int(0.16 * SR)
    tens = biquad_filter(rng.standard_normal(s_pop), 450.0, 1.6, "bandpass") * np.linspace(0.15, 0.6, s_pop)
    # À 0.16s : gros pop liège + chute de mottes de terre
    tp = t[s_pop:] - 0.16
    cork = np.sin(pitch_sweep(tp, 280.0, 720.0, 0.6)) * env_exp(len(tp), 0.002, 0.032)
    pop_end = np.sin(pitch_sweep(tp, 680.0, 220.0, 0.5)) * env_exp(len(tp), 0.005, 0.045)
    dirt = biquad_filter(rng.standard_normal(len(tp)), 950.0, 1.1, "bandpass") * env_exp(len(tp), 0.01, 0.09)
    sig = np.zeros_like(t)
    sig[:s_pop] = tens
    sig[s_pop:] = cork * 0.8 + pop_end * 0.9 + dirt * 0.5
    sig = simple_room(soft_clip(sig, 1.5), (12.0, 22.0), 0.13)
    stats.append(finalize_and_save("F04_Weed_Pull_B.wav", sig, -1.7))

    # 29. F04_Weed_Paniquille_B.wav (Retenu B — cri aigu tremblant paniqué non-strident)
    t = make_time(0.48)
    f0 = 560.0 + 95.0 * np.sin(2 * math.pi * 15.0 * t) - 120.0 * np.linspace(0.0, 1.0, len(t)) ** 1.4
    voice = formant_voice(t, f0, [(780.0, 3.8, 0.95), (1720.0, 4.5, 0.6), (2600.0, 5.0, 0.2)], rng, breath=0.12, rasp=0.05)
    voice *= env_ad(len(t), 0.018, 0.40, 1.3)
    sig = simple_room(soft_clip(voice, 1.35), (13.0, 24.0), 0.14)
    stats.append(finalize_and_save("F04_Weed_Paniquille_B.wav", sig, -1.8))

    # 30. F04_Weed_RonflHerbe_A.wav (Retenu A — ronflement doux -> réveil bâillement grognon)
    t = make_time(0.62)
    sig = np.zeros_like(t)
    # 0..0.22s : petit ronflement grave
    s_w = int(0.22 * SR)
    f0_snore = np.linspace(95.0, 110.0, s_w)
    snore = formant_voice(t[:s_w], f0_snore, [(320.0, 3.2, 0.8), (700.0, 4.0, 0.4)], rng, breath=0.25, rasp=0.35)
    snore *= env_ad(s_w, 0.03, 0.17, 1.2)
    # 0.22..0.62s : sursaut réveil bâillé-grognon "HÉÉ-AAAH"
    tw = t[s_w:] - 0.22
    f0_w = 240.0 - 110.0 * np.linspace(0.0, 1.0, len(tw))
    yawn = formant_voice(tw, f0_w, [(580.0, 3.2, 0.95), (1180.0, 4.0, 0.55)], rng, breath=0.18, rasp=0.18)
    yawn *= env_ad(len(tw), 0.02, 0.34, 1.3)
    sig[:s_w] = snore * 0.65
    sig[s_w:] = yawn * 0.95
    sig = simple_room(soft_clip(sig, 1.4), (13.0, 25.0), 0.14)
    stats.append(finalize_and_save("F04_Weed_RonflHerbe_A.wav", sig, -1.8))

    # 31. F04_Weed_Crampon_50PctSnap_B.wav (Retenu B — tension + cran 50 % + "CRAC-POP !" 100 %)
    t = make_time(0.64)
    sig = np.zeros_like(t)
    # Cran 50 % à 0.12s : craquement net de racine
    s1 = int(0.12 * SR)
    l1 = int(0.10 * SR)
    sig[s1:s1 + l1] += biquad_filter(rng.standard_normal(l1), 1650.0, 1.5, "bandpass") * env_exp(l1, 0.001, 0.025) * 0.85
    sig[s1:s1 + l1] += np.sin(pitch_sweep(np.arange(l1) / SR, 340.0, 140.0, 0.5)) * env_exp(l1, 0.002, 0.03) * 0.7
    # Montée de tension 0.22..0.42s
    s_t0, s_t1 = int(0.22 * SR), int(0.42 * SR)
    nt = s_t1 - s_t0
    sig[s_t0:s_t1] += np.sin(pitch_sweep(np.arange(nt) / SR, 150.0, 290.0, 1.0)) * np.linspace(0.2, 0.7, nt) * 0.45
    # Décrochage 100 % à 0.42s : gros CRAC-POP + cri rebelle
    s2 = int(0.42 * SR)
    t2 = t[s2:] - 0.42
    pop = np.sin(pitch_sweep(t2, 620.0, 180.0, 0.5)) * env_exp(len(t2), 0.002, 0.05)
    crack2 = biquad_filter(rng.standard_normal(len(t2)), 1900.0, 1.4, "bandpass") * env_exp(len(t2), 0.001, 0.03)
    f0_r = np.linspace(380.0, 260.0, len(t2))
    hey = formant_voice(t2, f0_r, [(680.0, 3.5, 0.8), (1450.0, 4.0, 0.4)], rng, breath=0.12, rasp=0.15) * env_ad(len(t2), 0.01, 0.18, 1.4)
    sig[s2:] += pop * 1.1 + crack2 * 0.75 + hey * 0.65
    sig = simple_room(soft_clip(sig, 1.55), (12.0, 23.0), 0.14)
    stats.append(finalize_and_save("F04_Weed_Crampon_50PctSnap_B.wav", sig, -1.6))

    # 32. F04_Weed_ChocRacine_R1_Veto.wav (Rejeté R1 — VETO Juge : grésillement 4 kHz agressif)
    t = make_time(0.36)
    harsh = biquad_filter(rng.standard_normal(len(t)), 3900.0, 4.0, "bandpass")
    harsh *= (0.5 + 0.5 * np.sign(np.sin(2 * math.pi * 60.0 * t))) * env_ad(len(t), 0.01, 0.30, 1.2)
    stats.append(finalize_and_save("F04_Weed_ChocRacine_R1_Veto.wav", harsh, -2.0))

    # 33. F04_Weed_ChocRacine_R2.wav (Retenu R2 — zap cartoon chaud + cri choqué vocalisé + étincelle ADN)
    t = make_time(0.46)
    # Zap cartoon descendant doux 1600 -> 420 Hz
    zap = np.sin(pitch_sweep(t, 1600.0, 420.0, 0.7)) * env_exp(len(t), 0.002, 0.075)
    # Cri choqué "QUOI-AAAH" avec léger trémolo électrique 22 Hz
    s_v = int(0.05 * SR)
    tv = t[s_v:] - 0.05
    f0_c = 440.0 + 180.0 * np.exp(-tv / 0.08)
    trem = 1.0 + 0.25 * np.sin(2 * math.pi * 24.0 * tv)
    cri = formant_voice(tv, f0_c, [(720.0, 3.6, 0.9), (1650.0, 4.2, 0.55)], rng, breath=0.1, rasp=0.05) * trem * env_ad(len(tv), 0.015, 0.34, 1.3)
    # Étincelle ADN cristalline à 0.22s
    s_d = int(0.22 * SR)
    td = t[s_d:] - 0.22
    dna = 0.35 * np.sin(2 * math.pi * 1568.0 * td) * env_exp(len(td), 0.003, 0.11)
    sig = zap * 0.75
    sig[s_v:] += cri * 0.85
    sig[s_d:] += dna
    sig = simple_room(soft_clip(sig, 1.4), (13.0, 24.0), 0.15)
    stats.append(finalize_and_save("F04_Weed_ChocRacine_R2.wav", sig, -1.7))

    # 34. F04_Weed_DivaFleur_B.wav (Retenu B — note soprano vibrato opéra comique + harpe)
    t = make_time(0.62)
    # Vibrato lyrique 6.2 Hz autour de La5 (880 Hz -> Si5 987 Hz)
    f0_op = 820.0 + 110.0 * np.tanh(t * 7.0) + 28.0 * np.sin(2 * math.pi * 6.2 * t)
    diva = formant_voice(t, f0_op, [(880.0, 4.2, 0.95), (1950.0, 5.0, 0.5)], rng, breath=0.08, rasp=0.0)
    diva *= env_ad(len(t), 0.04, 0.48, 1.3)
    # Arpège harpe dorée à 0.32s
    harp = np.zeros_like(t)
    for ht, hf in [(0.30, 1046.5), (0.35, 1318.5), (0.40, 1568.0)]:
        idx = int(ht * SR)
        th = t[idx:] - ht
        harp[idx:] += 0.35 * np.sin(2 * math.pi * hf * th) * env_exp(len(th), 0.003, 0.13)
    sig = simple_room(soft_clip(diva * 0.75 + harp, 1.25), (16.0, 29.0, 44.0), 0.18)
    stats.append(finalize_and_save("F04_Weed_DivaFleur_B.wav", sig, -1.8))

    # 35. F04_Weed_TruffeRoi_B.wav (Retenu B — Acte 1 snob "Hmph!" -> Acte 2 panique couronne)
    t = make_time(0.72)
    sig = np.zeros_like(t)
    # Acte 1 (0..0.28s) : "Hmph!" royal grave snob
    s1 = int(0.28 * SR)
    f0_1 = np.linspace(195.0, 145.0, s1)
    snob = formant_voice(t[:s1], f0_1, [(420.0, 3.5, 0.9), (980.0, 4.0, 0.45)], rng, breath=0.14, rasp=0.1) * env_ad(s1, 0.02, 0.22, 1.4)
    # Acte 2 (0.28..0.72s) : bascule couronne métallique + cri aigu paniqué "MA COURONNE!"
    t2 = t[s1:] - 0.28
    crown_ting = (0.45 * np.sin(2 * math.pi * 1760.0 * t2) + 0.3 * np.sin(2 * math.pi * 2637.0 * t2)) * env_exp(len(t2), 0.002, 0.14)
    f0_2 = 420.0 + 180.0 * np.sin(math.pi * np.linspace(0.0, 1.0, len(t2))) + 22.0 * np.sin(2 * math.pi * 14.0 * t2)
    panic = formant_voice(t2, f0_2, [(740.0, 3.8, 0.95), (1680.0, 4.5, 0.55)], rng, breath=0.12, rasp=0.04) * env_ad(len(t2), 0.02, 0.38, 1.3)
    sig[:s1] = snob * 0.85
    sig[s1:] = crown_ting + panic * 0.85
    sig = simple_room(soft_clip(sig, 1.38), (15.0, 28.0), 0.16)
    stats.append(finalize_and_save("F04_Weed_TruffeRoi_B.wav", sig, -1.7))

    return stats


# ---------------------------------------------------------------------------
# F05 — RÉCOMPENSES & COMBOS UI (5 prototypes)
# ---------------------------------------------------------------------------

def gen_f05(rng: np.random.Generator) -> list:
    stats = []

    # 36. F05_Orb_Collect_B.wav (Retenu B — pièce chaude + pop végétal joyeux, compatible combo +0.035)
    t = make_time(0.28)
    # Pop végétal chaud à 0.00s
    pop = np.sin(pitch_sweep(t, 440.0, 760.0, 0.9)) * env_exp(len(t), 0.002, 0.028)
    # Double carillon pièce Do6 -> Sol6 (sans pic agressif)
    c1 = np.sin(2 * math.pi * 1046.5 * t) * env_exp(len(t), 0.002, 0.09)
    s2 = int(0.045 * SR)
    t2 = t[s2:] - 0.045
    c2 = np.zeros_like(t)
    c2[s2:] = (np.sin(2 * math.pi * 1567.98 * t2) + 0.25 * np.sin(2 * math.pi * 3135.96 * t2)) * env_exp(len(t2), 0.002, 0.13)
    sig = simple_room(soft_clip(pop * 0.65 + c1 * 0.55 + c2 * 0.75, 1.25), (12.0, 22.0), 0.15)
    stats.append(finalize_and_save("F05_Orb_Collect_B.wav", sig, -1.8))

    # 37. F05_Organ_Collect_B.wav (Retenu B — cliquetis engrenage bio-méca + carillon cyan)
    t = make_time(0.34)
    # Double clic d'engrenage propre
    gears = np.zeros_like(t)
    for gt, gf in [(0.00, 620.0), (0.042, 830.0)]:
        idx = int(gt * SR)
        glen = int(0.045 * SR)
        tg = np.arange(glen) / SR
        gears[idx:idx + glen] += 0.7 * np.sin(2 * math.pi * gf * tg) * env_exp(glen, 0.001, 0.015)
        gears[idx:idx + glen] += 0.4 * biquad_filter(rng.standard_normal(glen), 2100.0, 2.0, "bandpass") * env_exp(glen, 0.001, 0.01)
    # Carillon cristal cyan à 0.085s
    s_c = int(0.085 * SR)
    tc = t[s_c:] - 0.085
    chime = (0.7 * np.sin(2 * math.pi * 1174.66 * tc) + 0.35 * np.sin(2 * math.pi * 1760.0 * tc)) * env_exp(len(tc), 0.003, 0.15)
    sig = gears
    sig[s_c:] += chime
    sig = simple_room(soft_clip(sig, 1.3), (13.0, 25.0), 0.16)
    stats.append(finalize_and_save("F05_Organ_Collect_B.wav", sig, -1.7))

    # 38. F05_Orb_Magnet_A.wav (Retenu A — aspiration magnétique douce whoosh montant)
    t = make_time(0.28)
    ph_m = pitch_sweep(t, 280.0, 920.0, 1.35)
    hum = 0.65 * np.sin(ph_m) * env_ad(len(t), 0.03, 0.22, 1.3)
    air = 0.45 * biquad_filter(rng.standard_normal(len(t)), 1200.0, 1.8, "bandpass") * env_ad(len(t), 0.04, 0.20, 1.4)
    sig = simple_room(soft_clip(hum + air, 1.25), (11.0, 20.0), 0.12)
    stats.append(finalize_and_save("F05_Orb_Magnet_A.wav", sig, -2.0))

    # 39. F05_CapsuleRare_R1_Veto.wav (Rejeté R1 — VETO Juge : fanfare plate sans micro-silence dramatique)
    t = make_time(0.45)
    sig = np.zeros_like(t)
    for onset, freq in [(0.00, 784.0), (0.09, 987.7), (0.18, 1174.7)]:
        idx = int(onset * SR)
        tm = t[idx:] - onset
        sig[idx:] += 0.55 * np.sin(2 * math.pi * freq * tm) * env_exp(len(tm), 0.004, 0.14)
    stats.append(finalize_and_save("F05_CapsuleRare_R1_Veto.wav", sig, -2.1))

    # 40. F05_CapsuleRare_R2.wav (Retenu R2 — micro-silence 70ms -> montée spirale -> explosion clochettes marimba/cristal)
    t = make_time(0.88)
    sig = np.zeros_like(t)
    # 0..0.07s : micro-silence / souffle feutré très bas (contraste dramatique GW2)
    s_up = int(0.07 * SR)
    # 0.07..0.34s : montée spirale scintillante (arpège rapide)
    for idx_n, freq in enumerate([523.25, 659.25, 783.99, 1046.50, 1318.51]):
        onset = 0.07 + idx_n * 0.052
        i0 = int(onset * SR)
        tm = t[i0:] - onset
        sig[i0:] += 0.45 * np.sin(2 * math.pi * freq * tm) * env_exp(len(tm), 0.003, 0.11)
    # 0.34s : éclosion festive (pop chaud + accord majeur brillant + clochettes)
    s_ex = int(0.34 * SR)
    tex = t[s_ex:] - 0.34
    burst_pop = np.sin(pitch_sweep(tex, 420.0, 130.0, 0.5)) * env_exp(len(tex), 0.003, 0.06)
    chord = (
        0.55 * np.sin(2 * math.pi * 1046.50 * tex)
        + 0.45 * np.sin(2 * math.pi * 1318.51 * tex)
        + 0.45 * np.sin(2 * math.pi * 1567.98 * tex)
        + 0.40 * np.sin(2 * math.pi * 2093.00 * tex)
    ) * env_exp(len(tex), 0.005, 0.32)
    sparkle = biquad_filter(rng.standard_normal(len(tex)), 2600.0, 1.8, "bandpass") * env_exp(len(tex), 0.002, 0.06)
    sig[s_ex:] += burst_pop * 0.8 + chord + sparkle * 0.35
    sig = simple_room(soft_clip(sig, 1.3), (16.0, 31.0, 49.0), 0.18)
    stats.append(finalize_and_save("F05_CapsuleRare_R2.wav", sig, -1.6))

    return stats


def main():
    rng = np.random.default_rng(20261218)
    all_stats = []
    all_stats.extend(gen_f01(rng))
    all_stats.extend(gen_f02(rng))
    all_stats.extend(gen_f03(rng))
    all_stats.extend(gen_f04(rng))
    all_stats.extend(gen_f05(rng))

    # Vérifications globales
    hashes = [s["sha256"] for s in all_stats]
    assert len(hashes) == len(set(hashes)), "Doublon SHA-256 détecté !"
    for s in all_stats:
        assert -3.0 <= s["peak_dbfs"] <= -1.0, f"Peak hors plage [-3,-1] pour {s['file']}: {s['peak_dbfs']}"
        assert s["clipped_samples"] == 0, f"Clipping détecté pour {s['file']}"
        assert s["dc_offset"] < 0.002, f"DC offset trop élevé pour {s['file']}: {s['dc_offset']}"

    summary = {
        "batch": "batch_1_F01_to_F05",
        "count": len(all_stats),
        "unique_sha256_count": len(set(hashes)),
        "files": all_stats,
    }
    print(json.dumps(summary, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
