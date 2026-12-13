FROM ghcr.io/its-me/ansible:molecule

COPY entrypoint.sh /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
