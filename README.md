# Ingress Default Backend


## Overview

A default backend implemented in Rust for [Nginx Ingress Controller](https://github.com/kubernetes/ingress-nginx).

## Get started

```sh
docker run -d -p 8080:8080 ghcr.io/progamesigner/ingress-default-backend:latest
```

After checks pass, each push to `main` publishes an image with a single tag,
`sha-<short>`, where `<short>` is the first seven characters of the commit SHA.

Push a `v<version>` tag that exactly matches `Cargo.toml` after the same commit's
`main` publish workflow succeeds. The release workflow verifies the image's full
commit SHA and promotes its existing digest without rebuilding. Stable releases
publish full, minor, major (except `0`), and `latest` tags without the `v` prefix.
Prereleases such as `v1.2.3-rc.1` publish only the full version tag. The workflow
then creates the GitHub Release automatically.

## License

The ingress-default-backend is licensed under the MIT license. Check the [LICENSE](LICENSE) file for details.

The image includes this project’s license and bundled third-party notices in `/licenses`.
