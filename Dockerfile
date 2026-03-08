FROM python:3.13-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends curl jq && \
    rm -rf /var/lib/apt/lists/*

RUN pip install --no-cache-dir universal-silabs-flasher

COPY flash.sh /usr/local/bin/flash.sh

ENTRYPOINT ["/usr/local/bin/flash.sh"]
