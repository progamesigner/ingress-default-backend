# Ingress Default Backend


## Overview

A default backend implemented in Rust for [Nginx Ingress Controller](https://github.com/kubernetes/ingress-nginx).

## Get started

```sh
docker run -d -p 8080:8080 ghcr.io/progamesigner/ingress-default-backend:latest
```

After checks pass, each push to `main` publishes an image with a single tag,
`sha-<short>`, where `<short>` is the first six characters of the commit SHA.

The workflow uses `v<version>` tags that match `Cargo.toml`. It publishes the image without the
`v` prefix, then creates a GitHub Release. Only the newest stable version updates
`latest`. A tag such as `v1.2.3-rc.1` creates a prerelease.

## License

The ingress-default-backend is licensed under the MIT license. Check the [LICENSE](LICENSE) file for details.
