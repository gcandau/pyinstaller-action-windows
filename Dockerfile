# Pinned by digest (same image as the 3.12 / latest tags on 2024-05-05) so that
# pushing a new image to Docker Hub never changes this branch.
FROM gcandau/pyinstaller-windows@sha256:1bd1667f003eb8ec747bf7fa8622db40c3c6e147d922e17e17cc21f47e458b33

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
