"""Capture the built Studio in headless Edge and write the README animation."""

import io
from pathlib import Path
import subprocess
import tempfile

from PIL import Image, ImageDraw, ImageFont


ROOT = Path(__file__).resolve().parents[1]
OUTPUT = ROOT / "docs/demo.gif"
MAX_BYTES = 500_000
FRAME_MS = 2100
STEPS = (
    ("01-groth", "BN254 Groth16", "Cubic proof verified. The pairing equation and R1CS appear in the result."),
    ("02-plonk", "BN254 Universal PLONK", "Cubic and factor both verify using the same local Powers of Tau."),
    ("03-exports", "Solidity and calldata", "Download the verifier contract, calldata and both SVG diagrams."),
    ("04-tamper", "BN254 PLONK tamper check", "The verifier rejects a modified Wxi opening."),
    ("05-bls-groth", "BLS12-381 Groth16", "The cubic proof verifies. The check rejects a modified point A."),
    ("06-bls-plonk", "BLS12-381 shared SRS", "Both circuits verify with one SRS and reject modified Wxi openings."),
    ("07-recover", "PeerDAS recovery", "Keep 65 blue cells and recover 63 green cells. All 128 match byte for byte."),
    ("08-threshold", "PeerDAS threshold", "The recovery routine rejects 63 cells. At least 64 are required."),
)


def caption(image, index, heading, description):
    width, height = image.size
    strip = 76
    result = Image.new("RGB", (width, height + strip), "#0f172a")
    result.paste(image, (0, 0))
    draw = ImageDraw.Draw(result)
    draw.line((0, height, width, height), fill="#38bdf8", width=2)
    for line, y, size, color in (
        (f"{index:02}/{len(STEPS):02}   {heading}", height + 12, 23, "#7dd3fc"),
        (description, height + 43, 18, "#f1f5f9"),
    ):
        font = ImageFont.load_default(size=size)
        box = draw.textbbox((26, y), line, font=font)
        if box[2] > width - 26 or box[3] > height + strip:
            raise ValueError(f"Caption does not fit: {line}")
        draw.text((26, y), line, font=font, fill=color)
    return result


def assemble(directory):
    originals = []
    for index, (name, heading, description) in enumerate(STEPS, 1):
        with Image.open(directory / f"{name}.png") as image:
            if image.size != (1280, 800):
                raise ValueError(f"Unexpected screenshot dimensions: {image.size}")
            originals.append(caption(image, index, heading, description))

    # Train one palette on all frames to preserve the UI colors and compress shared pixels.
    for width in (1280, 1152, 1024):
        height = round(originals[0].height * width / originals[0].width)
        frames = [image.resize((width, height), Image.Resampling.LANCZOS) for image in originals]
        palette_samples = Image.new("RGB", (width, 120 * len(frames)))
        for i, frame in enumerate(frames):
            palette_samples.paste(frame.resize((width, 120), Image.Resampling.NEAREST), (0, i * 120))
        for colors in (96, 64, 48, 32):
            palette = palette_samples.quantize(colors=colors)
            encoded = [frame.quantize(palette=palette, dither=Image.Dither.NONE) for frame in frames]
            stream = io.BytesIO()
            encoded[0].save(stream, format="GIF", save_all=True, append_images=encoded[1:],
                            duration=FRAME_MS, loop=0, optimize=True)
            if stream.tell() <= MAX_BYTES:
                stream.seek(0)
                with Image.open(stream) as gif:
                    if gif.n_frames != len(STEPS):
                        raise ValueError("The GIF must retain all eight steps")
                    for i in range(gif.n_frames):
                        gif.seek(i)
                        if gif.info["duration"] != FRAME_MS:
                            raise ValueError("Unexpected GIF frame duration")
                return stream.getvalue(), width, height
    raise ValueError(f"Could not fit the animation within {MAX_BYTES} bytes")


def main():
    scratch = ROOT / "demo/out"
    scratch.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="studio-gif-", dir=scratch) as temp:
        subprocess.run(["node", "demo/capture_studio.cjs", temp], cwd=ROOT, check=True)
        data, width, height = assemble(Path(temp))
    OUTPUT.write_bytes(data)
    print(f"STUDIO_GIF docs/demo.gif bytes={len(data)} frames={len(STEPS)} "
          f"size={width}x{height} frame_ms={FRAME_MS}")


if __name__ == "__main__":
    main()
