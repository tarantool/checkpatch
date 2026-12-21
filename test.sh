#!/bin/sh

set -u

CHECKPATCH=./checkpatch.pl

suite_status=0

# checkpatch.pl checks a file argument against `git ls-files` and does not
# treat a git-tracked file as a patch. Feed the testing patches via stdin.
#
# @number - expected exit code
# @string - patch file
run_test() {
    expected_exit_code=$1
    patch=$2

    cmd="$CHECKPATCH - < $patch"
    test_output=$($CHECKPATCH - < "$patch" 2>&1 > /dev/null)
    rc=$?
    test_status="NOT OK"
    if [ "$rc" -eq "$expected_exit_code" ]; then
        test_status="OK"
    else
        suite_status=1
    fi
    printf "%8s %s\n" "[$test_status]" "$cmd"
}

run_test 1 "patches/test1.patch"
run_test 0 "patches/test2.patch"
run_test 0 "patches/NO_DEPS_UPDATE-cmake-bump-libiconv-with-dependencies.yaml.patch"
run_test 0 "patches/NO_DEPS_UPDATE-cmake-bump-libiconv-with-tag.patch"
run_test 1 "patches/NO_DEPS_UPDATE-cmake-bump-libiconv-wo-tag.patch"

exit $suite_status
