#!/usr/bin/env bash
# Tests for hooks/release-date.sh and bin/johns-way-release-date, with curl
# and gh stubbed on PATH.

root=${root:?set by tests/run.sh}

release_date() {
    PATH="$PWD/fake-bin:$PATH" "$root/bin/johns-way-release-date" "$@"
}

stub_curl() {
    mkdir -p fake-bin
    cat > fake-bin/curl <<'EOF'
#!/usr/bin/env bash
url=${*: -1}
case "$url" in
    "https://pypi.org/pypi/ruff/0.12.0/json")
        cat <<'JSON'
{"urls": [
  {"upload_time_iso_8601": "2025-06-17T15:18:45Z"},
  {"upload_time_iso_8601": "2025-06-17T15:10:00Z"}
]}
JSON
        ;;
    "https://pypi.org/pypi/yanked/1.0.0/json")
        printf '{"urls": []}\n'
        ;;
    *)
        exit 22
        ;;
esac
EOF
    chmod +x fake-bin/curl
}

stub_gh() {
    mkdir -p fake-bin
    cat > fake-bin/gh <<'EOF'
#!/usr/bin/env bash
[ "$1" = api ] || exit 1
case "$2" in
    "repos/astral-sh/setup-uv/commits/F0EC1FC3B5B9BB3C5B4D67F0E1E8F5F1A1B2C3D4")
        printf '{"commit": {"committer": {"date": "2025-04-01T10:00:00Z"}}}\n'
        ;;
    "repos/actions/checkout/git/ref/tags/v5-light")
        printf '{"object": {"type": "commit", "sha": "1111111111111111111111111111111111111111"}}\n'
        ;;
    "repos/actions/checkout/commits/1111111111111111111111111111111111111111")
        printf '{"commit": {"committer": {"date": "2025-05-02T12:00:00Z"}}}\n'
        ;;
    "repos/actions/checkout/git/ref/tags/v5-annotated")
        printf '{"object": {"type": "tag", "sha": "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"}}\n'
        ;;
    "repos/actions/checkout/git/tags/aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa")
        printf '{"object": {"type": "commit", "sha": "2222222222222222222222222222222222222222"}}\n'
        ;;
    "repos/actions/checkout/commits/2222222222222222222222222222222222222222")
        printf '{"commit": {"committer": {"date": "2025-05-03T12:00:00Z"}}}\n'
        ;;
    "repos/actions/checkout/git/ref/heads/main")
        printf '{"object": {"type": "commit", "sha": "3333333333333333333333333333333333333333"}}\n'
        ;;
    "repos/actions/checkout/commits/3333333333333333333333333333333333333333")
        printf '{"commit": {"committer": {"date": "2025-05-04T12:00:00Z"}}}\n'
        ;;
    *)
        exit 1
        ;;
esac
EOF
    chmod +x fake-bin/gh
}

test_pypi_prints_the_earliest_upload_time_across_files() {
    stub_curl
    assert_eq "2025-06-17T15:10:00Z" "$(release_date pypi ruff 0.12.0)"
}

test_pypi_version_with_no_uploaded_files_fails_without_printing_null() {
    stub_curl
    local code=0 out
    out=$(release_date pypi yanked 1.0.0) || code=$?
    [ "$code" -ne 0 ]
    assert_eq "" "$out"
}

test_action_commit_sha_queries_the_commit_directly_case_insensitively() {
    stub_gh
    assert_eq "2025-04-01T10:00:00Z" \
        "$(release_date action astral-sh/setup-uv F0EC1FC3B5B9BB3C5B4D67F0E1E8F5F1A1B2C3D4)"
}

test_action_lightweight_tag_resolves_to_its_commit_date() {
    stub_gh
    assert_eq "2025-05-02T12:00:00Z" "$(release_date action actions/checkout v5-light)"
}

test_action_annotated_tag_dereferences_the_tag_object_to_its_commit() {
    stub_gh
    assert_eq "2025-05-03T12:00:00Z" "$(release_date action actions/checkout v5-annotated)"
}

test_action_branch_ref_falls_back_to_heads_when_tag_is_absent() {
    stub_gh
    assert_eq "2025-05-04T12:00:00Z" "$(release_date action actions/checkout main)"
}

test_unknown_kind_and_missing_action_ref_fail() {
    stub_gh
    local code=0
    release_date npm left-pad 1.0.0 2>/dev/null || code=$?
    [ "$code" -ne 0 ]

    code=0
    release_date action actions/checkout nonexistent 2>/dev/null || code=$?
    [ "$code" -ne 0 ]
}
