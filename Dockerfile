FROM dhi.io/python:3.15-debian13-dev@sha256:40b5194d765b7b66a1cd67ba4e5cae5809fe93f79a0f20a7af30a0d3e6bf377c AS builder
WORKDIR /build
COPY requirements.txt .
RUN python -m pip install --no-cache-dir --only-binary=:all: --target=/deps -r requirements.txt

FROM dhi.io/python:3.15-debian13@sha256:cc989e300600ba9c13b0f218b7caf0df422fff887fbc050071f392abfed90dbb
COPY --from=builder /deps /deps
COPY main.py /app/main.py
ENV PYTHONPATH=/app:/deps PYTHONDONTWRITEBYTECODE=1
# The lab writes uploads relative to the working directory.
WORKDIR /tmp
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["python", "-P", "-m", "uvicorn"]
CMD ["main:app", "--host", "0.0.0.0", "--port", "8080"]
