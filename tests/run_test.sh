#!/usr/bin/env bash
# Tests for tests/run.sh and tests/helpers.sh.

root=${root:?set by tests/run.sh}

test_runner_aggregates_files_in_order_and_fails_when_any_file_fails() {
    [ "${JOHNS_WAY_IN_RUN_TEST:-0}" = 0 ] || return 1
    mkdir suite
    cat > suite/a_test.sh <<'EOF'
test_alpha() {
    make_repo
    [ -f README.md ]
}
EOF
    cat > suite/b_test.sh <<'EOF'
test_beta_fail() {
    return 1
}
test_beta_pass() {
    make_repo
    git rev-parse --verify HEAD >/dev/null
}
EOF

    local code=0 out
    out=$(JOHNS_WAY_IN_RUN_TEST=1 "$root/tests/run.sh" "$PWD/suite") || code=$?
    assert_eq 1 "$code"
    assert_eq "ok   test_alpha
FAIL test_beta_fail
ok   test_beta_pass
3 tests, 1 failures" "$out"
}

test_runner_reports_failure_when_a_test_file_fails_to_load() {
    [ "${JOHNS_WAY_IN_RUN_TEST:-0}" = 0 ] || return 1
    mkdir suite
    printf 'false || return 1\n' > suite/broken_test.sh

    local code=0 out
    out=$(JOHNS_WAY_IN_RUN_TEST=1 "$root/tests/run.sh" "$PWD/suite") || code=$?
    assert_eq 1 "$code"
    assert_contains "$out" "FAIL $PWD/suite/broken_test.sh"
    assert_contains "$out" "0 tests, 1 failures"
}
