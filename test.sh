#!/bin/sh
#
# Baseline is a configuration, so the test is a project linted under it.
# fixtures/project/ holds one of each kind of file Baseline reads, and each
# must get every style its section names; the alerts are compared to
# testdata/project.txt. fixtures/clean/ is the same project rewritten, and
# must produce nothing: that is what proves the rules fire.
#
# Sync fetches the packages Baseline pins. Set MARKUP to a checkout's
# Markup/Markup directory to use it in place of the release.
#
# `./test.sh -u` rewrites the golden file instead of comparing.
set -eu

update=0
[ "${1:-}" = "-u" ] && update=1
status=0

root=$(cd "$(dirname "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
vale=${VALE:-vale}

mkdir -p "$work/pkg"
cp -R "$root/Baseline" "$work/pkg/Baseline"
if [ -n "${MARKUP:-}" ]; then
	sed -i.bak "s|https://github.com/vale-cli/Markup/[^,]*Markup.zip|$MARKUP|" "$work/pkg/Baseline/.vale.ini"
fi
printf 'StylesPath = %s/styles\nPackages = %s/pkg/Baseline\n' "$work" "$work" > "$work/.vale.ini"

# Vale 3.31 and earlier read a package's sections for grammars only on the next
# sync, so sync twice.
"$vale" --config "$work/.vale.ini" --no-global sync > /dev/null
"$vale" --config "$work/.vale.ini" --no-global sync > /dev/null

# Alerts that share a line and column come back in whatever order the checks
# ran; sorting compares the set.
run() { # <project dir> -> alerts on stdout, sorted
	(
		cd "$1"
		files=$(find . -type f ! -name commit.txt | sed 's|^\./||' | sort)
		# shellcheck disable=SC2086
		"$vale" --config "$work/.vale.ini" --no-global --output=line $files 2>&1 || true
		"$vale" --config "$work/.vale.ini" --no-global --output=line \
			--path=COMMIT_EDITMSG < commit.txt 2>&1 || true
	) | sort -t: -k1,1 -k2,2n -k3,3n -k4,4
}

golden=$root/testdata/project.txt
got=$(run "$root/fixtures/project")
if [ "$update" -eq 1 ]; then
	mkdir -p "$root/testdata"
	printf '%s\n' "$got" > "$golden"
	echo "golden file rewritten"
elif [ "$got" != "$(cat "$golden")" ]; then
	echo "FAIL project"
	printf '%s\n' "$got" | diff -u "$golden" - || true
	status=1
else
	echo "ok   project ($(printf '%s' "$got" | grep -c . || true) alerts)"
fi

clean=$(run "$root/fixtures/clean")
if [ -n "$clean" ]; then
	echo "FAIL clean: the rewrite still raises alerts"
	printf '%s\n' "$clean"
	status=1
else
	echo "ok   clean"
fi

exit $status
