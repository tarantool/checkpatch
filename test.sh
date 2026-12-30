#!/bin/sh

set -u

TOP="$(pwd)"
CHECKPATCH="$TOP/checkpatch.pl"
PATCHES="$TOP/patches"

suite_status=0

# checkpatch.pl checks a file argument against `git ls-files` and does not
# treat a git-tracked file as a patch. Feed the testing patches via stdin.
#
# @number - expected exit code
# @string - working directory
# @string - patch file
# @string... - expected error types
run_test() {
    expected_exit_code=$1
    workdir=$2
    patch=$3
    shift 3

    cmd="$CHECKPATCH --show-types - < $patch (in $workdir)"
    test_output=$(cd "$workdir" && $CHECKPATCH --show-types - < "$patch" 2>&1)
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

PATCH_DEPS="$PATCHES/NO_DEPS_UPDATE-cmake-bump-libiconv-with-dependencies.yaml.patch"
PATCH_TAG="$PATCHES/NO_DEPS_UPDATE-cmake-bump-libiconv-with-tag.patch"
PATCH_NO_TAG="$PATCHES/NO_DEPS_UPDATE-cmake-bump-libiconv-wo-tag.patch"
PATCH_FUNC="$PATCHES/UNCOMMENTED_DEFINITION-func-returning-struct.patch"
PATCH_STRUCT="$PATCHES/UNCOMMENTED_DEFINITION-struct-without-comment.patch"
PATCH_STRUCT_BRACE="$PATCHES/UNCOMMENTED_DEFINITION-struct-next-line.patch"
PATCH_STRUCT_BASE="$PATCHES/UNCOMMENTED_DEFINITION-struct-inheritance.patch"

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
mkdir -p "$tmpdir/extra"
: > "$tmpdir/extra/dependencies.yaml"

run_test 1 "$TOP" "$PATCHES/test1.patch" FUNCTION_WITHOUT_ARGS TEST_RESULT_FILE
run_test 0 "$TOP" "$PATCHES/test2.patch"
run_test 0 "$tmpdir" "$PATCH_DEPS"
run_test 0 "$tmpdir" "$PATCH_TAG"
run_test 1 "$tmpdir" "$PATCH_NO_TAG" NO_DEPS_UPDATE
rm "$tmpdir/extra/dependencies.yaml"
run_test 0 "$tmpdir" "$PATCH_NO_TAG"
run_test 0 "$TOP" "$PATCH_FUNC"
run_test 1 "$TOP" "$PATCH_STRUCT" UNCOMMENTED_DEFINITION
run_test 1 "$TOP" "$PATCH_STRUCT_BRACE" UNCOMMENTED_DEFINITION
run_test 1 "$TOP" "$PATCH_STRUCT_BASE" UNCOMMENTED_DEFINITION

exit $suite_status
