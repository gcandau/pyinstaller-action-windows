# Image built from Dockerfiles/Dockerfile-py3.13-win64 and pushed to Docker Hub
# (see Dockerfiles/README.md). The entrypoint is copied again here so that a
# change to it does not need a new image. Pinned by digest: pushing the tag
# again does not change this branch.
FROM gcandau/pyinstaller-windows-2025:py3.13-pyi6.22.3@sha256:54308ea6426821ac10f74a5ec980bc02036469408e3ee0dda30c651486a9d691

COPY entrypoint.sh /entrypoint.sh
RUN chmod 755 /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
