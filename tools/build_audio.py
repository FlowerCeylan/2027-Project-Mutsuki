#!/usr/bin/env python3
"""
Minimalist lo-fi ambient audio & soft foley synthesizer for Project Mutsuki (《睦月》).
Generates warm, hushed, seamless WAV loops and gentle UI/footstep cues with zero
harsh chiptune artifacts.
"""
import math
import os
import random
import struct
import wave

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AUDIO_DIR = os.path.join(ROOT, "assets", "audio")
os.makedirs(AUDIO_DIR, exist_ok=True)

SR = 22050


def save_wav(filename, samples):
    path = os.path.join(AUDIO_DIR, filename)
    with wave.open(path, "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        clamped = [max(-0.95, min(0.95, s)) for s in samples]
        data = struct.pack("<" + "h" * len(clamped), *[int(s * 32767) for s in clamped])
        wf.writeframes(data)
    return path


def lowpass(samples, alpha=0.18):
    out = [0.0] * len(samples)
    y = 0.0
    for i, x in enumerate(samples):
        y = y + alpha * (x - y)
        out[i] = y
    return out


def simple_reverb(samples, delay_ms=145, decay=0.36):
    d = int(SR * delay_ms / 1000.0)
    d2 = int(SR * (delay_ms * 1.63) / 1000.0)
    out = list(samples)
    n = len(out)
    for i in range(n):
        if i >= d:
            out[i] += out[i - d] * decay
        if i >= d2:
            out[i] += out[i - d2] * (decay * 0.65)
    return out


def crossfade_loop(samples, fade_sec=0.45):
    fade_n = min(int(SR * fade_sec), len(samples) // 4)
    n = len(samples)
    # Blend the tail back into the head so loops click-free
    out = list(samples[: n - fade_n])
    for i in range(fade_n):
        t = i / float(fade_n)
        out[i] = out[i] * t + samples[n - fade_n + i] * (1.0 - t)
    return out


def add_felt_note(buf, start_s, freq, dur_s, amp=0.22, brightness=0.16):
    i0 = int(start_s * SR)
    length = int(dur_s * SR)
    n = len(buf)
    attack = max(1, int(0.025 * SR))
    for k in range(length):
        idx = i0 + k
        if idx >= n:
            break
        t = k / float(SR)
        env = min(1.0, k / float(attack)) * math.exp(-t * (2.6 / max(0.4, dur_s)))
        # Warm felt piano / dusty music-box timbre (fundamental + gentle 2nd & 3rd)
        s = (
            math.sin(2.0 * math.pi * freq * t)
            + brightness * math.sin(2.0 * math.pi * freq * 2.0 * t) * math.exp(-t * 2.5)
            + (brightness * 0.35) * math.sin(2.0 * math.pi * freq * 3.0 * t) * math.exp(-t * 4.0)
        )
        buf[idx] += s * env * amp


def add_pad(buf, freq, amp=0.05):
    n = len(buf)
    for i in range(n):
        t = i / float(SR)
        lfo = 0.85 + 0.15 * math.sin(2.0 * math.pi * 0.18 * t)
        buf[i] += math.sin(2.0 * math.pi * freq * t) * amp * lfo


def build_bgm_apartment():
    # Quiet 1K winter night: mostly hush, faint warm room pad, sparse slow intervals
    dur = 12.5
    buf = [0.0] * int(dur * SR)
    rng = random.Random(101)
    for i in range(len(buf)):
        buf[i] = (rng.random() * 2.0 - 1.0) * 0.008
    buf = lowpass(buf, 0.05)
    add_pad(buf, 130.81, 0.028)  # C3
    add_pad(buf, 196.00, 0.018)  # G3
    # Very sparse felt notes (leaving generous silence)
    notes = [
        (0.8, 329.63, 3.6, 0.14),  # E4
        (3.4, 293.66, 3.2, 0.12),  # D4
        (6.8, 246.94, 4.0, 0.13),  # B3
        (9.6, 261.63, 2.8, 0.11),  # C4
    ]
    for st, f, d, a in notes:
        add_felt_note(buf, st, f, d, a, brightness=0.10)
    buf = simple_reverb(buf, 165, 0.38)
    save_wav("bgm_apartment.wav", crossfade_loop(buf, 0.5))


def build_bgm_childhood():
    # Warm, slightly dusty D-major pentatonic music-box / Rhodes loop
    dur = 14.6
    buf = [0.0] * int(dur * SR)
    add_pad(buf, 146.83, 0.032)  # D3
    add_pad(buf, 220.00, 0.020)  # A3
    melody = [
        (0.4, 587.33, 2.4, 0.16),  # D5
        (1.6, 659.25, 2.0, 0.14),  # E5
        (2.8, 739.99, 2.8, 0.15),  # F#5
        (4.8, 587.33, 2.4, 0.13),  # D5
        (6.4, 493.88, 2.8, 0.14),  # B4
        (8.4, 440.00, 3.0, 0.15),  # A4
        (10.6, 493.88, 2.2, 0.12), # B4
        (12.2, 587.33, 2.2, 0.13), # D5
    ]
    for st, f, d, a in melody:
        add_felt_note(buf, st, f, d, a, brightness=0.22)
    buf = simple_reverb(buf, 150, 0.40)
    save_wav("bgm_childhood.wav", crossfade_loop(buf, 0.6))


def build_bgm_door():
    # Spacious resonant threshold drone at the First Door
    dur = 10.5
    buf = [0.0] * int(dur * SR)
    add_pad(buf, 110.00, 0.050)  # A2
    add_pad(buf, 164.81, 0.034)  # E3
    add_pad(buf, 220.00, 0.022)  # A3
    add_felt_note(buf, 2.0, 329.63, 5.0, 0.12, brightness=0.08)
    add_felt_note(buf, 6.5, 293.66, 4.0, 0.10, brightness=0.08)
    buf = simple_reverb(buf, 210, 0.45)
    save_wav("bgm_door.wav", crossfade_loop(buf, 0.5))


def build_bgm_adolescence():
    # Cooler, spare A-minor-9th stillness
    dur = 14.5
    buf = [0.0] * int(dur * SR)
    add_pad(buf, 110.00, 0.028)  # A2
    add_pad(buf, 196.00, 0.018)  # G3
    notes = [
        (0.6, 440.00, 2.8, 0.13),  # A4
        (2.6, 493.88, 2.6, 0.12),  # B4
        (4.6, 523.25, 3.2, 0.14),  # C5
        (7.4, 392.00, 3.0, 0.12),  # G4
        (10.0, 329.63, 3.6, 0.13), # E4
    ]
    for st, f, d, a in notes:
        add_felt_note(buf, st, f, d, a, brightness=0.12)
    buf = simple_reverb(buf, 175, 0.42)
    save_wav("bgm_adolescence.wav", crossfade_loop(buf, 0.5))


def build_bgm_ruin():
    # Hollowed, distant wind + slowed echo of childhood interval
    dur = 12.5
    rng = random.Random(303)
    buf = [(rng.random() * 2.0 - 1.0) * 0.045 for _ in range(int(dur * SR))]
    buf = lowpass(buf, 0.035)
    add_pad(buf, 146.83, 0.022)
    add_felt_note(buf, 1.5, 493.88, 4.2, 0.11, brightness=0.06)
    add_felt_note(buf, 6.8, 440.00, 4.5, 0.10, brightness=0.05)
    buf = simple_reverb(buf, 220, 0.48)
    save_wav("bgm_ruin.wav", crossfade_loop(buf, 0.5))


def build_amb_rain():
    dur = 6.5
    rng = random.Random(404)
    raw = [(rng.random() * 2.0 - 1.0) * 0.14 for _ in range(int(dur * SR))]
    soft = lowpass(raw, 0.12)
    save_wav("amb_rain.wav", crossfade_loop(soft, 0.5))


def build_amb_tape_hum():
    # Muffled nostalgic lullaby phrase heard when holding Mother's Old Tape
    dur = 8.4
    buf = [0.0] * int(dur * SR)
    notes = [
        (0.5, 392.00, 1.6, 0.14),  # G4
        (2.0, 440.00, 1.4, 0.13),  # A4
        (3.4, 392.00, 1.8, 0.13),  # G4
        (5.4, 329.63, 2.2, 0.12),  # E4
    ]
    for st, f, d, a in notes:
        add_felt_note(buf, st, f, d, a, brightness=0.05)
    buf = lowpass(buf, 0.14)
    buf = simple_reverb(buf, 140, 0.35)
    save_wav("amb_tape_hum.wav", crossfade_loop(buf, 0.4))


def build_sfx():
    rng = random.Random(505)

    # Soft wooden footstep
    n = int(0.08 * SR)
    step = [((rng.random() * 2.0 - 1.0) * math.exp(-i / (0.018 * SR)) * 0.18) for i in range(n)]
    save_wav("sfx_step.wav", lowpass(step, 0.22))

    # Gentle UI cursor tick
    n = int(0.06 * SR)
    ui_m = [math.sin(2 * math.pi * 520 * (i / SR)) * math.exp(-i / (0.015 * SR)) * 0.14 for i in range(n)]
    save_wav("sfx_ui_move.wav", ui_m)

    # Soft UI confirm chime
    buf = [0.0] * int(0.24 * SR)
    add_felt_note(buf, 0.0, 587.33, 0.18, 0.18, brightness=0.12)
    add_felt_note(buf, 0.05, 739.99, 0.18, 0.15, brightness=0.10)
    save_wav("sfx_ui_confirm.wav", buf)

    # Pickup keepsake chime
    buf = [0.0] * int(0.45 * SR)
    add_felt_note(buf, 0.0, 523.25, 0.30, 0.18, brightness=0.15)
    add_felt_note(buf, 0.09, 659.25, 0.32, 0.18, brightness=0.15)
    save_wav("sfx_pickup.wav", buf)

    # Door slide / open
    n = int(0.28 * SR)
    door = [((rng.random() * 2.0 - 1.0) * math.sin(math.pi * i / n) * 0.18) for i in range(n)]
    save_wav("sfx_door_open.wav", lowpass(door, 0.09))

    # Locked door soft thud
    n = int(0.16 * SR)
    locked = [math.sin(2 * math.pi * 115 * (i / SR)) * math.exp(-i / (0.04 * SR)) * 0.28 for i in range(n)]
    save_wav("sfx_door_locked.wav", locked)

    # Quiet cloth sit-down sigh
    n = int(0.22 * SR)
    sit = [((rng.random() * 2.0 - 1.0) * math.sin(math.pi * i / n) * 0.10) for i in range(n)]
    save_wav("sfx_sit.wav", lowpass(sit, 0.07))

    # Heavy paper thrust (report card hand squeeze)
    buf = [0.0] * int(0.38 * SR)
    add_felt_note(buf, 0.0, 146.83, 0.35, 0.24, brightness=0.06)
    add_felt_note(buf, 0.02, 155.56, 0.30, 0.18, brightness=0.04)
    save_wav("sfx_squeeze.wav", buf)

    # Deep resonant Japanese New Year's Eve temple bell (除夜の鐘)
    n = int(3.2 * SR)
    bell = [0.0] * n
    for i in range(n):
        t = i / float(SR)
        env = min(1.0, t / 0.04) * math.exp(-t * 0.95)
        s = (
            0.55 * math.sin(2 * math.pi * 110.0 * t)
            + 0.28 * math.sin(2 * math.pi * 218.5 * t) * math.exp(-t * 0.5)
            + 0.16 * math.sin(2 * math.pi * 329.0 * t) * math.exp(-t * 1.1)
        )
        bell[i] = s * env * 0.32
    save_wav("sfx_bell.wav", simple_reverb(bell, 220, 0.42))

    # Simultaneous exam sheets flipping blank
    n = int(0.42 * SR)
    flip = [((rng.random() * 2.0 - 1.0) * math.sin(math.pi * i / n) * 0.26) for i in range(n)]
    save_wav("sfx_paper_flip.wav", lowpass(flip, 0.26))

    # Quiet muted phone buzz
    n = int(0.28 * SR)
    vibe = [math.sin(2 * math.pi * 135.0 * (i / SR)) * math.sin(math.pi * i / n) * 0.16 for i in range(n)]
    save_wav("sfx_phone_vibe.wav", vibe)

    # Soft feline chirp
    n = int(0.22 * SR)
    cat = []
    for i in range(n):
        t = i / float(SR)
        f = 580.0 + 180.0 * math.sin(math.pi * t / 0.22)
        cat.append(math.sin(2 * math.pi * f * t) * math.sin(math.pi * i / n) * 0.12)
    save_wav("sfx_cat.wav", lowpass(cat, 0.20))


def build_bgm_adulthood():
    # Polite, slightly hollow evening commuter pulse with spare chords
    dur = 14.5
    buf = [0.0] * int(dur * SR)
    add_pad(buf, 116.54, 0.024)  # Bb2
    add_pad(buf, 174.61, 0.018)  # F3
    notes = [
        (0.5, 349.23, 3.2, 0.12),  # F4
        (3.2, 329.63, 2.8, 0.11),  # E4
        (6.4, 293.66, 3.4, 0.12),  # D4
        (9.8, 261.63, 3.2, 0.11),  # C4
        (12.2, 329.63, 2.0, 0.09), # E4
    ]
    for st, f, d, a in notes:
        add_felt_note(buf, st, f, d, a, brightness=0.09)
    buf = simple_reverb(buf, 185, 0.42)
    save_wav("bgm_adulthood.wav", crossfade_loop(buf, 0.5))


def build_bgm_final_night():
    # Snow hush + distant Joya no Kane bell resonance on Omisoka (Dec 31)
    dur = 14.5
    rng = random.Random(707)
    buf = [(rng.random() * 2.0 - 1.0) * 0.025 for _ in range(int(dur * SR))]
    buf = lowpass(buf, 0.03)
    add_pad(buf, 110.00, 0.022)
    # Distant gentle bell pulse at 1.2s and 8.2s
    for start_s in (1.2, 8.2):
        i0 = int(start_s * SR)
        for k in range(int(4.5 * SR)):
            idx = i0 + k
            if idx >= len(buf):
                break
            t = k / float(SR)
            env = min(1.0, t / 0.06) * math.exp(-t * 0.72)
            buf[idx] += (
                0.15 * math.sin(2 * math.pi * 110.0 * t)
                + 0.06 * math.sin(2 * math.pi * 219.0 * t) * math.exp(-t * 0.4)
            ) * env
    add_felt_note(buf, 4.8, 329.63, 3.4, 0.09, brightness=0.06)
    buf = simple_reverb(buf, 220, 0.46)
    save_wav("bgm_final_night.wav", crossfade_loop(buf, 0.6))


def build_bgm_morning():
    # Clear, cool Jan 1 (Mutsuki) winter morning chords — calm, unresolved, ordinary light
    dur = 14.6
    buf = [0.0] * int(dur * SR)
    add_pad(buf, 130.81, 0.026)  # C3
    add_pad(buf, 196.00, 0.022)  # G3
    add_pad(buf, 246.94, 0.014)  # B3
    notes = [
        (0.6, 523.25, 3.0, 0.14),  # C5
        (2.4, 587.33, 2.8, 0.13),  # D5
        (4.6, 659.25, 3.4, 0.14),  # E5
        (7.8, 493.88, 3.2, 0.12),  # B4
        (10.6, 523.25, 3.4, 0.13), # C5
    ]
    for st, f, d, a in notes:
        add_felt_note(buf, st, f, d, a, brightness=0.18)
    buf = simple_reverb(buf, 165, 0.40)
    save_wav("bgm_morning.wav", crossfade_loop(buf, 0.6))


def build_amb_subway():
    # Soft rhythmic commuter rail murmur
    dur = 6.5
    rng = random.Random(808)
    buf = []
    for i in range(int(dur * SR)):
        t = i / float(SR)
        rhythm = 0.65 + 0.35 * (0.5 + 0.5 * math.sin(2 * math.pi * 1.4 * t))
        buf.append((rng.random() * 2.0 - 1.0) * 0.11 * rhythm)
    buf = lowpass(buf, 0.05)
    save_wav("amb_subway.wav", crossfade_loop(buf, 0.5))


def build_all():
    build_bgm_apartment()
    build_bgm_childhood()
    build_bgm_door()
    build_bgm_adolescence()
    build_bgm_adulthood()
    build_bgm_final_night()
    build_bgm_morning()
    build_bgm_ruin()
    build_amb_rain()
    build_amb_tape_hum()
    build_amb_subway()
    build_sfx()
    files = sorted(os.listdir(AUDIO_DIR))
    total_kb = sum(os.path.getsize(os.path.join(AUDIO_DIR, f)) for f in files) / 1024.0
    print(f"Synthesized {len(files)} WAV audio assets ({total_kb:.1f} KB total).")


if __name__ == "__main__":
    build_all()
