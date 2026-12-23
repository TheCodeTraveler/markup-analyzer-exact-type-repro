#!/usr/bin/env bash
# Exits with 0 only when the analyzer misses the gap and still reports the same mistake in the control
set -uo pipefail

cd "$(dirname "$0")" || exit 1
root=$(pwd -P)

# The checks read the English build output
export DOTNET_CLI_UI_LANGUAGE=en

expected_control_errors=1

fail() {
	echo
	echo "FAILED: $1"
	exit 1
}

# Prints each compiler or MSBuild error once, without the repository's path
list_errors() {
	grep -E '(^|[ :])error [A-Z]+[0-9]+' "$1" | sed -e "s|$root/||g" -e 's| \[[^][]*\]$||' -e 's|^ *||' | sort -u
}

[ -f Maui.Markup/src/CommunityToolkit.Maui.Markup/CommunityToolkit.Maui.Markup.csproj ] ||
	fail "the Maui.Markup submodule is missing. Run: git submodule update --init"

echo "1. Gap: the mistake the analyzer misses. It has to build clean, then throw."
if ! dotnet build Gap/Gap.csproj -c Release -tl:off >gap-build.log 2>&1; then
	list_errors gap-build.log
	fail "Gap did not build (see gap-build.log). If the errors are MCTM001 or MCTM002, the gap is closed."
fi

grep -E '^ +[0-9]+ (Warning|Error)\(s\)' gap-build.log
grep -qE '^ +0 Warning\(s\)' gap-build.log || fail "Gap built with warnings (see gap-build.log)"
grep -qE '^ +0 Error\(s\)' gap-build.log || fail "Gap built with errors (see gap-build.log)"

echo
dotnet run --project Gap/Gap.csproj -c Release --no-build || fail "Gap did not throw"

echo
echo "2. Control: the same page with a sealed PersonViewModel. The build has to fail."
if dotnet build Control/Control.csproj -c Release -tl:off >control-build.log 2>&1; then
	fail "Control built, so the analyzer is off or no longer reports this mistake"
fi

errors=$(list_errors control-build.log)
echo "$errors"

analyzer_error_count=$(echo "$errors" | grep -cE 'error MCTM00[12]:')
other_error_count=$(echo "$errors" | grep -vcE 'error MCTM00[12]:')
[ "$analyzer_error_count" -eq "$expected_control_errors" ] && [ "$other_error_count" -eq 0 ] ||
	fail "Control should fail with $expected_control_errors MCTM001 or MCTM002 errors and nothing else (see control-build.log)"

echo
echo "PASSED: Gap builds with 0 warnings and throws. Control fails to build. Analyzer errors in Control: $analyzer_error_count."
