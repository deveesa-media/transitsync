import math
import struct
import wave
from pathlib import Path


SAMPLE_RATE = 22_050
AMPLITUDE = 0.18
PATTERN = ((660, 0.32), (0, 0.12), (880, 0.32), (0, 0.8))
OUTPUT = Path(__file__).resolve().parents[1] / "assets" / "audio" / "fake_call_ringtone.wav"


def create_samples():
    samples = []
    fade_samples = int(SAMPLE_RATE * 0.012)
    for frequency, duration in PATTERN:
        count = round(SAMPLE_RATE * duration)
        for index in range(count):
            if frequency == 0:
                samples.append(0)
                continue
            envelope = min(
                1.0,
                index / fade_samples,
                (count - index - 1) / fade_samples,
            )
            sample = AMPLITUDE * envelope * math.sin(
                2 * math.pi * frequency * index / SAMPLE_RATE
            )
            samples.append(round(sample * 32767))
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
