#!/bin/bash
# Open a new letter on the picture of an existing letter, in a describer's name, with the words in a file.
# For comparing two wordings of one picture. Run from the porch box:
#   deploy/same-picture-letter.sh <letter whose picture> <describer's callsign> <file with the words>
# While any letter on a picture is open, the picture and boards of the closed ones stay covered.
set -euo pipefail
[ $# -eq 3 ] || { sed -n 2,5p "$0"; exit 2; }
body=$(python3 -c 'import json,sys; print(json.dumps({"of": sys.argv[1], "describer": sys.argv[2], "text": open(sys.argv[3]).read().strip()}))' "$1" "$2" "$3")
printf '%s' "$body" | ssh -i ~/.ssh/porch_two_rooms root@62.238.51.121 'set -a; . /etc/tworooms/env; set +a;
  curl -s -X POST -H "Authorization: Bearer $TWOROOMS_ADMIN_KEY" -H "Content-Type: application/json" \
    --data-binary @- http://127.0.0.1:8380/api/admin/letters' | python3 -c '
import json,sys
d=json.load(sys.stdin)
print(d.get("error") or "opened %s (%s words, by %s): %s" % (d["letter"], d["words"], d["describer"], d.get("url")))'
