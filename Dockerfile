# Build stage
FROM alpine:latest AS builder

# Install build dependencies
RUN apk add --no-cache \
    build-base \
    python3 \
    py3-pip \
    linux-headers \
    git \
    bash \
    curl

# Set working directory
WORKDIR /src

# Copy source code
COPY . .

# Configure and build Node.js
RUN ./configure && \
    make -j$(nproc) && \
    make install DESTDIR=/tmp/node-install

# Runtime stage
FROM alpine:latest AS runtime

# Install runtime dependencies only
RUN apk add --no-cache \
    libstdc++ \
    libgcc

# Copy Node.js binaries from build stage
COPY --from=builder /tmp/node-install/usr/local /usr/local

# Set PATH to include Node.js binaries
ENV PATH="/usr/local/bin:${PATH}"

# Verify installation
RUN node --version && npm --version

# Default command
CMD ["node"]