# shellcheck shell=bash
# Sourced by the other scripts. WOW_DIR comes from the environment, or from .env.
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
if [[ -z ${WOW_DIR:-} && -f $ROOT/.env ]]; then
	# shellcheck source=/dev/null
	source "$ROOT/.env"
fi

require_wow_dir() {
	if [[ ! -d ${WOW_DIR:-} ]]; then
		echo "Can't find the game. Copy .env.example to .env and set WOW_DIR to your _forever_ folder." >&2
		exit 1
	fi
}
