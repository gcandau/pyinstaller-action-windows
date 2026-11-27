# Pinned by digest (same image as the 3.12 / latest tags on 2025-03-14) so that
# pushing a new image to Docker Hub never changes this branch.
FROM gcandau/pyinstaller-windows-2025@sha256:41ee48b82d035342c6a2dc272d719a9c233779ae0120ebcc2995242de39a7bd8

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
