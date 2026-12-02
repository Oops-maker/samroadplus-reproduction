#!/usr/bin/env bash
set -euo pipefail

if [[ $# != 1 || $1 == --help || $1 == -h ]]; then
    echo "Usage: $0 <City-scale inference output directory>"
    [[ $# == 1 && ( $1 == --help || $1 == -h ) ]] && exit 0
    exit 2
fi

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
run=$(cd "$1" && pwd)
metrics="$repo/cityscale_metric"
truth="$repo/cityscale/20cities/20cities"
require_file() {
    [[ -s "$1" ]] || { echo "Missing or empty: $1" >&2; exit 1; }
}

require_file "$run/inference_time.txt"
for id in 8 9 19 28 29 39 48 49 59 68 69 79 88 89 99 108 109 119 128 129 139 148 149 159 168 169 179; do
    require_file "$run/graph/$id.p"
    require_file "$truth/region_${id}_graph_gt.pickle"
done
require_file "$metrics/apls.bash"
require_file "$metrics/topo.bash"

work=$(mktemp -d "$run/eval.XXXXXX")
mkdir "$work/metrics"
ln -s "$metrics"/{apls,apls.bash,apls.py,topo,topo.bash,topo.py} "$work/metrics/"
mkdir "$work/cityscale"
ln -s "$truth" "$work/cityscale/20cities"
ln -s "$run" "$work/pred"
cd "$work/metrics"

# This version of main.go implements Bounds() rtreego.Rect (v1.2 API).
go mod init cityscale-eval
go mod edit -require=github.com/dhconnelly/rtreego@v1.2.0
go mod download github.com/dhconnelly/rtreego
bash -e apls.bash pred
bash -e topo.bash pred

python - "$run/score" <<'PY'
import json
import sys
from pathlib import Path

score = Path(sys.argv[1])
for filename, key in [("apls.json", "apls"), ("topo.json", "f1")]:
    path = score / filename
    count = len(json.loads(path.read_text())[key])
    if count != 27:
        sys.exit(f"{path}: expected 27 scores, found {count}")
    print(path)
PY
