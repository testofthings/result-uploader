# result-uploader

Uploads tool results from a given directory to the Test of Things web app.

## Install

Download the linux/amd64 binary of a pinned version from the [releases](https://github.com/testofthings/result-uploader/releases):

```sh
curl -fsSL -o result-uploader https://github.com/testofthings/result-uploader/releases/download/<version>/result-uploader
chmod +x result-uploader
```

To build it yourself:

```sh
make build   # -> bin/result-uploader
```

### Container image

Each release is also published as a linux/amd64 container image, tagged with the release version. Mount the folder to upload as the working folder `/work`; `-dir` is relative to it.

```sh
docker run --rm -v "$PWD:/work" \
  ghcr.io/testofthings/result-uploader:<version> \
  -dir batch_1 -statement <statement_id> -api-url <url> -api-key <key>
```

Each image has a build provenance attestation. Check that an image was built by the release workflow on `main`:

```sh
gh attestation verify oci://ghcr.io/testofthings/result-uploader:<version> --repo testofthings/result-uploader \
  --signer-workflow testofthings/result-uploader/.github/workflows/release.yml --source-ref refs/heads/main
```

## Usage

```sh
result-uploader -dir <path> -statement <statement_id> -api-url <url> -api-key <key> [-workers 4]
```

- Files are uploaded from every directory that has a `00meta.json`. Files in other directories are skipped.
- Trivy reports are uploaded from any directory and need no `00meta.json`. Name them `<software>@<host>.trivy.json`, e.g. `Ruuvi_App_SW@Ruuvi_App.trivy.json`:
  - `<software>` and `<host>` are the software and host system addresses in the security statement.
  - The suffix `.trivy.json` must be lowercase.
- Files that fail to upload (e.g. too large) are logged and skipped. The rest are still processed, and the tool exits with code 1.

## Releases

Every push to `main` releases the next patch version of the `version=<major>.<minor>.x` line in `VERSION`. Edit `VERSION` to start a new minor or major version. The `## Release notes` section of each merged pull request becomes the release notes.
