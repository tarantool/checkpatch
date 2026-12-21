#!/bin/sh

set -u

CHECKPATCH=./checkpatch.pl

suite_status=0

# checkpatch.pl checks a file argument against `git ls-files` and does not
# treat a git-tracked file as a patch. Feed the testing patches via stdin.
#
# @number - expected exit code
# @string - patch file
# @string... - expected error types
run_test() {
    expected_exit_code=$1
    patch=$2
    shift 2

    cmd="$CHECKPATCH --show-types - < $patch"
    test_output=$($CHECKPATCH --show-types - < "$patch" 2>&1)
    rc=$?
    test_status="OK"
    if [ "$rc" -ne "$expected_exit_code" ]; then
        test_status="NOT OK"
        suite_status=1
    fi
    for expected in "$@"; do
        if ! printf '%s\n' "$test_output" | grep -q "ERROR:$expected:"; then
            test_status="NOT OK"
            suite_status=1
        fi
    done
    printf "%8s %s\n" "[$test_status]" "$cmd"
}

run_test 1 "patches/test1.patch" FUNCTION_WITHOUT_ARGS TEST_RESULT_FILE
run_test 0 "patches/test2.patch"
run_test 0 "patches/NO_DEPS_UPDATE-cmake-bump-libiconv-with-dependencies.yaml.patch"
run_test 0 "patches/NO_DEPS_UPDATE-cmake-bump-libiconv-with-tag.patch"
run_test 1 "patches/NO_DEPS_UPDATE-cmake-bump-libiconv-wo-tag.patch" NO_DEPS_UPDATE

exit $suite_status
