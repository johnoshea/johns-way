#!/usr/bin/env bash
# Line-budget checks for skills/*/SKILL.md (see CLAUDE.md).

root=${root:?set by tests/run.sh}

test_routing_skill_is_under_40_lines() {
    local lines
    lines=$(wc -l < "$root/skills/routing/SKILL.md" | tr -d ' ')
    if [ "$lines" -ge 40 ]; then
        echo "skills/routing/SKILL.md is $lines lines (must be under 40)"
        return 1
    fi
}

test_each_skill_is_under_60_lines() {
    local skill lines
    for skill in "$root"/skills/*/SKILL.md; do
        lines=$(wc -l < "$skill" | tr -d ' ')
        if [ "$lines" -ge 60 ]; then
            echo "${skill#"$root"/} is $lines lines (must be under 60)"
            return 1
        fi
    done
}

test_all_skills_together_are_under_800_lines() {
    local total=0 skill lines
    for skill in "$root"/skills/*/SKILL.md; do
        lines=$(wc -l < "$skill" | tr -d ' ')
        total=$((total + lines))
    done
    if [ "$total" -ge 800 ]; then
        echo "skills/*/SKILL.md total is $total lines (must be under 800)"
        return 1
    fi
}
