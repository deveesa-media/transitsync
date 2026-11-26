import math
import struct
import wave
from pathlib import Path


SAMPLE_RATE = 22_050
AMPLITUDE = 0.11
FREQUENCIES = (440, 480)
PULSE_SECONDS = 0.28
PULSE_GAP_SECONDS = 0.18
RING_PAUSE_SECONDS = 1.5
FADE_SECONDS = 0.03
OUTPUT = Path(__file__).resolve().parents[1] / "assets" / "audio" / "fake_call_ringtone.wav"


def create_samples():
    samples = []
    pulse_samples = round(SAMPLE_RATE * PULSE_SECONDS)
    fade_samples = round(SAMPLE_RATE * FADE_SECONDS)
    gap_samples = round(SAMPLE_RATE * PULSE_GAP_SECONDS)
    pause_samples = round(SAMPLE_RATE * RING_PAUSE_SECONDS)

    for pulse in range(2):
        for index in range(pulse_samples):
            fade_in = 0.5 - 0.5 * math.cos(math.pi * index / fade_samples)
            fade_out = 0.5 - 0.5 * math.cos(
                math.pi * (pulse_samples - index - 1) / fade_samples
            )
            envelope = min(1.0, fade_in, fade_out)
            sample = AMPLITUDE * envelope * sum(
                math.sin(2 * math.pi * frequency * index / SAMPLE_RATE)
                for frequency in FREQUENCIES
            )
            samples.append(round(sample * 32767))

        if pulse == 0:
            samples.extend([0] * gap_samples)

    samples.extend([0] * pause_samples)
    return samples


def main():
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    samples = create_samples()
    packed = struct.pack(f"<{len(samples)}h", *samples)
    with wave.open(str(OUTPUT), "wb") as audio_file:
        audio_file.setnchannels(1)
        audio_file.setsampwidth(2)
        audio_file.setframerate(SAMPLE_RATE)
        audio_file.writeframes(packed)
    print(f"Generated original ringtone: {OUTPUT}")


if __name__ == "__main__":
    main()
