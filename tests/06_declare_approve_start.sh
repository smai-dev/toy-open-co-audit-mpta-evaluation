#!/usr/bin/env bash
# Run from any directory using the compiled Co-Audit executable.
# Continue after UNSAFE or UNKNOWN to check all five properties.
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." || exit 1

echo "=== 06_declare_approve_start | joint_approval_on_start ==="
./audit_cli.dist/co-audit \
    configurations/06_declare_approve_start.json \
    --property joint_approval_on_start \
    --depth 1 --no-lemmas \
    --structural-induction --split-induction \
    --cex-vars actor,request,training_runs,approvals,approval_live

echo "=== 06_declare_approve_start | fresh_joint_approval_on_start ==="
./audit_cli.dist/co-audit \
    configurations/06_declare_approve_start.json \
    --property fresh_joint_approval_on_start \
    --depth 1 --no-lemmas \
    --structural-induction --split-induction \
    --cex-vars actor,request,training_runs,approvals,approval_live

echo "=== 06_declare_approve_start | fresh_joint_approval_on_start_decomposed ==="
./audit_cli.dist/co-audit \
    configurations/06_declare_approve_start.json \
    --property fresh_joint_approval_on_start_decomposed \
    --depth 1 --no-lemmas \
    --structural-induction --split-induction \
    --cex-vars actor,request,training_runs,approvals,approval_live

echo "=== 06_declare_approve_start | approved_configuration_on_start ==="
./audit_cli.dist/co-audit \
    configurations/06_declare_approve_start.json \
    --property approved_configuration_on_start \
    --depth 1 --no-lemmas \
    --structural-induction --split-induction \
    --cex-vars actor,request,training_runs

echo "=== 06_declare_approve_start | resource_capacity ==="
./audit_cli.dist/co-audit \
    configurations/06_declare_approve_start.json \
    --property resource_capacity \
    --depth 1 --no-lemmas \
    --structural-induction --split-induction \
    --cex-vars actor,request,training_runs
