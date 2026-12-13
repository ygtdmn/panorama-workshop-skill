#!/usr/bin/env bash
# Calls the Panorama admin API with the artist's secret, kept off the command line.
#
#   pano.sh GET  'season4/desk?token=241'
#   pano.sh POST season4/desk '{"token":241,"op":"favorite","picture":"abc","on":true}'
#   pano.sh POST season4/edit/draft @ops.json
#   pano.sh WAIT 'season4/frames?job=<id>' '"state":"done"'   (polls every 10 s, up to 20 min)
#
# Quote a path that holds ? or &. Paths are relative to /api/admin/; a desk URL that starts with /api/admin/ works as it is.
#   pano.sh GET '/api/admin/season4/media/<key>?w=960' > picture
# The answer's body goes to stdout; on a 4xx or 5xx the status goes to stderr and the exit code is 1.
# WAIT is for a job's own answer (frames?job=): it stops when the text shows or the answer says "state":"failed".
# To wait on the desk, GET it and read the one field you wait for.
# Needs PANORAMA_ADMIN_SECRET; PANORAMA_ADMIN_URL defaults to https://admin.panorama.garden.
set -euo pipefail

base="${PANORAMA_ADMIN_URL:-https://admin.panorama.garden}"
secret="${PANORAMA_ADMIN_SECRET:?Set PANORAMA_ADMIN_SECRET to the artist secret}"
method="${1:?GET, POST or WAIT}"
path="${2:?a path under /api/admin/, like season4/desk?token=241}"
path="${path#/}"
path="${path#api/admin/}"
url="${base%/}/api/admin/${path}"

call() {
	# (the header goes to curl as a config file on a pipe, so the secret is never in the process list, and stdin stays
	# free for a body; the body goes through a file so pictures and audio come out whole)
	local tmp status
	tmp="$(mktemp)"
	status="$(curl -sS --config <(printf 'header = "Authorization: Bearer %s"\n' "$secret") -o "$tmp" -w '%{http_code}' "$@")" || { rm -f "$tmp"; return 1; }
	cat "$tmp"
	rm -f "$tmp"
	if [[ "$status" -ge 400 ]]; then
		printf '\nHTTP %s\n' "$status" >&2
		return 1
	fi
}

case "$method" in
	GET)
		call "$url"
		;;
	POST)
		body="${3:-{\}}"
		if [[ "$body" == @* ]]; then
			call -X POST -H "Content-Type: application/json" --data-binary "$body" "$url"
		else
			call -X POST -H "Content-Type: application/json" --data-binary @- "$url" <<<"$body"
		fi
		;;
	WAIT)
		want="${3:?a piece of text the answer holds once it is done}"
		for _ in $(seq 1 120); do
			out="$(call "$url")" || { printf '%s\n' "$out"; exit 1; }
			if [[ "$out" == *"$want"* || "$out" == *'"state":"failed"'* ]]; then
				printf '%s\n' "$out"
				exit 0
			fi
			sleep 10
		done
		echo "Still not done after 20 minutes: $url" >&2
		exit 1
		;;
	*)
		echo "Use GET, POST or WAIT" >&2
		exit 2
		;;
esac
