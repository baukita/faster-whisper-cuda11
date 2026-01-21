# syntax=docker/dockerfile:1

#───────────────────────────────────────────────────────────────────────────────
# Stage 1: Build CTranslate2 and Python packages
#───────────────────────────────────────────────────────────────────────────────
FROM nvidia/cuda:11.8.0-cudnn8-devel-ubuntu20.04 AS builder

ENV DEBIAN_FRONTEND="noninteractive" \
    PATH="/lsiopy/bin:$PATH"

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        build-essential \
        cmake \
        git \
        libopenblas-dev \
        python3-dev \
        python3-venv && \
    rm -rf /var/lib/apt/lists/*

# Build CTranslate2 C++ library
RUN git clone --depth 1 --branch v3.24.0 --recursive https://github.com/OpenNMT/CTranslate2.git /tmp/ctranslate2 && \
    cd /tmp/ctranslate2 && \
    mkdir build && cd build && \
    cmake -DWITH_CUDA=ON \
          -DWITH_CUDNN=ON \
          -DCUDA_ARCH_LIST="5.2" \
          -DWITH_MKL=OFF \
          -DOPENMP_RUNTIME=NONE \
          -DCMAKE_INSTALL_PREFIX=/usr/local \
          .. && \
    make -j$(nproc) && \
    make install

# Install Python packages
RUN python3 -m venv /lsiopy && \
    pip install -U --no-cache-dir pip wheel pybind11 && \
    cd /tmp/ctranslate2/python && \
    pip install --no-cache-dir . && \
    pip install --no-cache-dir git+https://github.com/rhasspy/wyoming-faster-whisper@v1.0.2

#───────────────────────────────────────────────────────────────────────────────
# Stage 2: Runtime image (much smaller)
#───────────────────────────────────────────────────────────────────────────────
FROM nvidia/cuda:11.8.0-cudnn8-runtime-ubuntu20.04

ENV HOME=/config \
    DEBIAN_FRONTEND="noninteractive" \
    PATH="/lsiopy/bin:$PATH" \
    TMPDIR="/run/whisper-temp"

# Install runtime dependencies only
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        libopenblas-base \
        python3 && \
    rm -rf /var/lib/apt/lists/*

# Copy CTranslate2 libraries from builder
COPY --from=builder /usr/local/lib/libctranslate2* /usr/local/lib/
COPY --from=builder /usr/local/include/ctranslate2 /usr/local/include/ctranslate2

# Copy Python virtual environment from builder
COPY --from=builder /lsiopy /lsiopy

# Update library cache
RUN ldconfig

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

VOLUME /config
EXPOSE 10300

ENTRYPOINT ["/entrypoint.sh"]
