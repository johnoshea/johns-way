#!/usr/bin/env bash
# Tests for tests/run.sh and tests/helpers.sh.

root=${root:?set by tests/run.sh}

# Prevent recursive fork-bombing if run.sh ever ignores its suite_dir argument.
run_suite() {
    [ "${JOHNS_WAY_IN_RUN_TEST:-0}" = 0 ] || return 1
    JOHNS_WAY_IN_RUN_TEST=1 "$root/tests/run.sh" "$1"
}

test_runner_aggregates_files_in_order_and_isolates_template_repos() {
    mkdir suite
    cat > suite/a_test.sh <<'EOF'
test_alpha_1_mutates_and_finishes_slowly() {
    make_repo
    echo dirty > README.md
    git commit -qam "Dirty"
    sleep 0.1
}
test_alpha_2_gets_a_clean_copy() {
    make_repo
    assert_eq "# readme" "$(cat README.md)"
    assert_eq 1 "$(git rev-list --count HEAD | tr -d ' ')"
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
    out=$(run_suite "$PWD/suite") || code=$?
    assert_eq 1 "$code"
    assert_eq "ok   test_alpha_1_mutates_and_finishes_slowly
ok   test_alpha_2_gets_a_clean_copy
FAIL test_beta_fail
ok   test_beta_pass
4 tests, 1 failures" "$out"
}

test_runner_reports_failure_when_a_test_file_fails_to_load() {
    mkdir suite
    printf 'false || return 1\n' > suite/broken_test.sh

    local code=0 out
    out=$(run_suite "$PWD/suite") || code=$?
    assert_eq 1 "$code"
    assert_contains "$out" "FAIL $PWD/suite/broken_test.sh"
    assert_contains "$out" "0 tests, 1 failures"
}
