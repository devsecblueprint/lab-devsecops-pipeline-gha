FROM dhi.io/python:3.12-debian13-dev@sha256:811d7145b422e80ea7c4697dfbf7724c50f3e2e405c4f6d0ef4e5b473e8b47bf AS builder
WORKDIR /build
COPY requirements.txt .
RUN python -m pip install --no-cache-dir --only-binary=:all: --target=/deps -r requirements.txt

FROM dhi.io/python:3.12-debian13@sha256:1d186fc80c97e7b133ff3096ac7b8fd8fa36819546caf428ed1e851f3fc8e9ea
COPY --from=builder /deps /deps
COPY main.py /app/main.py
ENV PYTHONPATH=/app:/deps PYTHONDONTWRITEBYTECODE=1
# The lab writes uploads relative to the working directory.
WORKDIR /tmp
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["python", "-P", "-m", "uvicorn"]
CMD ["main:app", "--host", "0.0.0.0", "--port", "8080"]
