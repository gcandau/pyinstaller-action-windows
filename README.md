# PyInstaller-Action-Windows

Github Action for building Windows executables with PyInstaller, from a Linux runner.

This branch, `python3-13-pyinstaller-6-22`, ships:

| Tool | Version |
|---|---|
| Python (Windows, 64-bit) | 3.13.17 |
| PyInstaller | 6.22.3 |
| pip / setuptools / wheel | 26.3 / 80.10.2 / 0.48.0 |
| Wine (WineHQ) | 11.0 |
| Visual C++ runtime | 14.52 |

To build your application, you need to specify where your source code is via the `path` argument, this defaults to `src`.

The source code directory should have your `.spec` file that PyInstaller generates. If you don't have one, you'll need to run PyInstaller once locally to generate it.
If the directory holds several `.spec` files, each one is built; to build only one, set `spec: <YOUR_SPEC_FILE_NAME>`.

If the `src` folder has a `requirements.txt` file, the packages will be installed into the environment before PyInstaller runs. This can also be specified via the `requirements` argument.
The image's pip, setuptools and wheel are not upgraded at each run; pin them in your requirements if you need other versions.

To use a package mirror, set `pypi_index_url` (default `https://pypi.org/simple`); its host is trusted by pip. `pypi_url` is kept for compatibility and no longer used.

The executables are written to `<path>/dist/windows`, which is also the action's `output`. The `.exe` files at the top of that directory are zipped into `<path>/dist/archive.zip`.

> If you are using the default Python `gitignore` file, ensure to remove `.spec`.

> This action uses [Wine](https://www.winehq.org) to emulate windows inside Docker for packaging POSIX executables.

## Example usage

Include this in your `.github/workflows/main.yaml`:

```yaml
- name: PyInstaller Windows
  uses: gcandau/pyinstaller-action-windows@python3-13-pyinstaller-6-22
  with:
    path: src
```

## Full Example

Here is an entire workflow for:

- Packaging an application with PyInstaller
- Uploading the packaged executable as an artifact

```yaml
name: Package Application with Pyinstaller

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  build:

    runs-on: ubuntu-24.04

    steps:
    - uses: actions/checkout@v7

    - name: Package Application
      id: pyinstaller
      uses: gcandau/pyinstaller-action-windows@python3-13-pyinstaller-6-22
      with:
        path: src

    - uses: actions/upload-artifact@v7
      with:
        name: name-of-artifact
        path: ${{ steps.pyinstaller.outputs.output }}
```

## Runners

The action is tested on `ubuntu-24.04`. The images of the previous branches (wine 9.0) do not start on Ubuntu 26.04 (`ubuntu-latest` since autumn 2026): `wine: socket : Function not implemented`. This branch's wine 11 starts with a 64-bit loader, which should avoid it; run the *Test action* workflow of this repository on both runners before moving to `ubuntu-latest`.

## Docker image

The image is built from [`Dockerfiles/Dockerfile-py3.13-win64`](Dockerfiles/Dockerfile-py3.13-win64) and pushed to Docker Hub by the manual *Build image* workflow, which then tests the action; see [`Dockerfiles/README.md`](Dockerfiles/README.md).

## FAQ

If you get this error: `OSError: [WinError 123] Invalid name: '/tmp\\*'`, ensure your path is correctly configured, the default is `src`.

## Sources

A big thank you to all the contributors over at <https://github.com/cdrx/docker-pyinstaller>, this action is just a modified version of their docker container, thank you!
