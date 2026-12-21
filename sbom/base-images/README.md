# Base-image OS-package SBOMs (CycloneDX, syft 1.58.0, linux/amd64)

Each file lists the deb/apk OS packages of the digest-pinned base image used by a Dockerfile in this repo.
Packages installed later by Dockerfile `RUN apt-get`/`apk` layers are captured on the built image by
`.github/workflows/container-os-sbom.yml`. Digests are multi-arch index digests resolved from the registry and
verified by recomputing the SHA-256 of the manifest body.

| Dockerfile | Base image (pinned) | SBOM |
|---|---|---|
| `Dockerfile` | `node-22-alpine` | `sbom/base-images/node-22-alpine.cdx.json` |
