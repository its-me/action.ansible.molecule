FROM ghcr.io/its-me/ansible:molecule

# The image's /entrypoint.sh picks the engine for the containers driver, so
# the action's script goes elsewhere and hands over to it.
COPY entrypoint.sh /action.sh

ENTRYPOINT ["/action.sh"]
