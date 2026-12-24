#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

action="${1:-}"
case "$action" in
  install|clear) ;;
  *)
    echo "usage: $0 install|clear" >&2
    exit 1
    ;;
esac

ansible-playbook -i hosts "${action}.yml" --ask-become-pass

if [ "$action" = "install" ]; then
  echo "kubeconfig saved to $(pwd)/config.yaml"
fi
