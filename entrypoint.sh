#!/bin/bash
set -e

mkdir -p /run/whisper-temp /config

exec python3 -m wyoming_faster_whisper \
    --uri "tcp://0.0.0.0:10300" \
    --device "${WHISPER_DEVICE:-cuda}" \
    --model "${WHISPER_MODEL:-tiny}" \
    --beam-size "${WHISPER_BEAM:-1}" \
    --language "${WHISPER_LANG:-en}" \
    --data-dir /config \
    --download-dir /config
