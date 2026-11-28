# Docker Files

`Dockerfile-py3.13-win64` builds the image used by this branch: wine 11, Windows Python 3.13 and PyInstaller 6.22. Every version is pinned in its `ARG`s, and every download is checked against a sha256.

The image is pushed to Docker Hub under the tag named in the root `Dockerfile` (`gcandau/pyinstaller-windows-2025:py3.13-pyi6.22.3`). Do not tag or push `latest`.

## Build and push with GitHub Actions

The [*Build image*](../.github/workflows/build-image.yml) workflow builds the image on an amd64 runner, pushes it, then runs the [*Test action*](../.github/workflows/test.yml) workflow on `ubuntu-24.04` and `ubuntu-latest`.

Once per repository:

1. Make sure the workflow is on the repository's default branch: GitHub only shows *Run workflow* for a manual workflow found there. On this fork, the default branch is `python3-13-pyinstaller-6-22` (Settings > General > Default branch).
2. Enable Actions (Actions tab of the repository).
3. On Docker Hub, create a personal access token with *Read & Write* access.
4. In the repository, Settings > Secrets and variables > Actions, add the secrets `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN`.

Then: Actions > *Build image* > *Run workflow*, on the branch to build. The pushed digest is shown in the run's summary. Pin it in the root `Dockerfile` (`FROM gcandau/pyinstaller-windows-2025:py3.13-pyi6.22.3@sha256:…`), so that a later push of the same tag cannot change the action.

## Build by hand

Only on an **amd64** host. Under emulation (Docker Desktop on an Apple Silicon Mac uses QEMU), wine 11 aborts on `anon_mmap_fixed: Assertion ... host_page_mask` during the build.

From the repository root (the image copies `entrypoint.sh` and `Dockerfiles/winpython` from there):

1. `docker login`
2. `docker build -f Dockerfiles/Dockerfile-py3.13-win64 --platform=linux/amd64 -t gcandau/pyinstaller-windows-2025:py3.13-pyi6.22.3 . && docker push gcandau/pyinstaller-windows-2025:py3.13-pyi6.22.3`

## Updating a version

Change the matching `ARG` and its checksum:

- Python: the `PYTHON_MSI_SHA256` list holds the sha256 of each `https://www.python.org/ftp/python/<version>/amd64/<name>.msi`. A new minor version also changes `C:\Python313` in the Dockerfile and in `winpython`.
- Visual C++ runtime: `https://aka.ms/vs/18/release/vc_redist.x64.exe` redirects to the current versioned URL, which contains its sha256.
- Python packages: pin the new version; the build runs `pip check`.

Then use a new image tag in the root `Dockerfile`, and name the action branch after the versions (`python3-13-pyinstaller-6-22`).
