# Docker Files

To push new images up to Docker hub

1. `docker login`
2. `docker build -f Dockerfile-py3.12-win64 . --platform=linux/amd64 -t gcandau/pyinstaller-windows-2025:3.12 -t gcandau/pyinstaller-windows-2025:latest && docker push gcandau/pyinstaller-windows-2025:3.12 && docker push gcandau/pyinstaller-windows-2025:latest`