# Docker Files

`Dockerfile-py3.13-win64` builds the image used by this branch: wine 11, Windows Python 3.13 and PyInstaller 6.22. Every version is pinned in its `ARG`s, and every download is checked against a sha256.

## Build and push

From the **repository root** (the image copies `entrypoint.sh` and `Dockerfiles/winpython` from there):

1. `docker login`
2. `docker build -f Dockerfiles/Dockerfile-py3.13-win64 --platform=linux/amd64 -t gcandau/pyinstaller-windows-2025:py3.13-pyi6.22.3 . && docker push gcandau/pyinstaller-windows-2025:py3.13-pyi6.22.3`

Do not tag or push `latest`: older branches of the action are pinned by digest, but keep every image under its own versioned tag.

The root `Dockerfile` of the action starts `FROM` this tag. After pushing, pin it by digest there (`FROM gcandau/pyinstaller-windows-2025:py3.13-pyi6.22.3@sha256:…`), so that a later push of the same tag cannot change the action.

## Updating a version

Change the matching `ARG` and its checksum:

- Python: the `PYTHON_MSI_SHA256` list holds the sha256 of each `https://www.python.org/ftp/python/<version>/amd64/<name>.msi`. A new minor version also changes `C:\Python313` in the Dockerfile and in `winpython`.
- Visual C++ runtime: `https://aka.ms/vs/18/release/vc_redist.x64.exe` redirects to the current versioned URL, which contains its sha256.
- Python packages: pin the new version; the build runs `pip check`.

Then use a new image tag, and name the action branch after the versions (`python3-13-pyinstaller-6-22`).
