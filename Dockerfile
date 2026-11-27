# Image built from Dockerfiles/Dockerfile-py3.13-win64 and pushed to Docker Hub
# (see Dockerfiles/README.md). The entrypoint is copied again here so that a
# change to it does not need a new image.
FROM gcandau/pyinstaller-windows-2025:py3.13-pyi6.22.3

COPY entrypoint.sh /entrypoint.sh
RUN chmod 755 /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
