FROM ghcr.io/matco/connectiq-tester:v2.11.0

# The Connect IQ simulator needs an X server for headless unit tests.
RUN apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        xvfb \
        xauth \
    && rm -rf /var/lib/apt/lists/*
