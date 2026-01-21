# Wyoming Faster Whisper (CUDA 11 / Maxwell)

Docker image for [Wyoming Faster Whisper](https://github.com/rhasspy/wyoming-faster-whisper) with CUDA 11.8 support for older NVIDIA GPUs (Maxwell, compute capability 5.2).

Built with:
- CUDA 11.8 + cuDNN 8
- CTranslate2 v3.24.0 (last version with Maxwell support)
- wyoming-faster-whisper v1.0.2

## Usage

```bash
docker run -d --gpus all \
  -p 10300:10300 \
  -v whisper-data:/config \
  -e WHISPER_MODEL=tiny \
  your-image-name
```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `WHISPER_MODEL` | `tiny` | Model: `tiny`, `base`, `small`, `medium`, `large` |
| `WHISPER_LANG` | `en` | Language code (e.g., `en`, `es`, `fr`) |
| `WHISPER_BEAM` | `1` | Beam size for decoding |
| `WHISPER_DEVICE` | `cuda` | `cuda` or `cpu` |

## Build

```bash
docker buildx build --platform linux/amd64 -t whisper-maxwell .
```

## Supported GPUs

This image targets Maxwell GPUs (compute capability 5.2):
- GTX 900 series (GTX 950, 960, 970, 980, Titan X)
- Quadro M series

For newer GPUs, use the official [linuxserver/faster-whisper](https://github.com/linuxserver/docker-faster-whisper) image instead.
