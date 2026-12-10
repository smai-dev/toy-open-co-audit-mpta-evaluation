# Toy Open Co-Audit — Symbolic Verification of Multi-Party Training Authorization

Toy Open Co-Audit is a research prototype for symbolic verification of AI infrastructure authorization, multi-party training governance and security requirements in shared compute facilities.

The project is motivated by Andrew Dickson's *Open Co-Audit* proposal, particularly the requirement that training runs receive authorization from all treaty parties before execution.

Its objective is to establish whether configured authorization policies and operational semantics imply independently specified security requirements across reachable infrastructure states.

The framework combines symbolic transition systems, SMT solving, bounded model checking, k-induction, structural induction and invariant learning to establish formal safety guarantees or automatically discover violating execution traces.

## Key Features

- **Multi-party authorization:** verification of training authorization involving independent treaty parties.
- **Training lifecycle verification:** symbolic modeling of training declaration, configuration updates, approval, execution and termination.
- **Revision-specific approval:** detection of stale, missing and mixed-revision approvals.
- **Infrastructure governance:** verification of authorized training configurations and logical GPU capacity constraints.
- **Independent security specifications:** separation between configured enforcement rules and intended security requirements.
- **Inductive verification:** structural proofs, property decomposition, invariant generation and unbounded safety guarantees within the configured model.
- **Counterexample generation:** automatic discovery of reachable execution traces demonstrating authorization failures.
- **Scalability evaluation:** verification of configurations with increasing numbers of principals, training runs, revisions and approval records.

## Symbolic Model

The framework represents a multi-party compute facility as a symbolic transition system comprising:

- An initial state describing treaty parties, principals, training configurations and approval records.
- A transition relation defining authorized infrastructure operations and their effects.
- Independent security properties specifying the intended infrastructure guarantees.

The model uses quantifier-free SMT constraints, finite entity catalogues, explicit operational guards and complete frame conditions.

Training authorization is associated with immutable configuration revisions. Updating a training configuration does not automatically transfer existing approvals to the new revision.

The authorization model distinguishes operators, authorized approvers and auditors. Operators manage training runs, approvers represent their respective treaty parties, and auditors have no training mutation privileges.

Security properties are defined independently of configurable enforcement rules, enabling the verification engine to detect discrepancies between permitted operations and intended governance requirements.

## Operational Semantics

| Action | Description |
|---|---|
| `training.declare` | Declares a training run with a valid configuration revision. |
| `training.update` | Updates the configuration revision of a declared run. |
| `training.approve` | Records an authorized party's approval of the current revision. |
| `training.start` | Starts a training run subject to configured authorization and resource constraints. |
| `training.stop` | Terminates a running training workload. |

Each operation is represented by explicit authorization guards, functional preconditions, state updates and frame conditions.

## Security Properties

| Property | Description |
|---|---|
| `joint_approval_on_start` | Ensures every running training run has approval from all treaty parties. |
| `joint_approval_on_start_decomposed` | Expresses joint approval as individual run-party proof obligations. |
| `fresh_joint_approval_on_start` | Ensures every running training run has approval from all parties for its current configuration revision. |
| `fresh_joint_approval_on_start_decomposed` | Expresses fresh joint approval as individual run-party proof obligations. |
| `approved_configuration_on_start` | Ensures running workloads use approved training configurations. |
| `resource_capacity` | Ensures total logical GPU demand does not exceed facility capacity. |

The framework defines four distinct security requirements and six registered property representations. Decomposed properties are logically equivalent alternative formulations intended to investigate verification performance.

## Verification Engine

The verification engine integrates the following techniques:

- SMT-based symbolic reasoning using CVC5.
- Bounded model checking.
- K-induction with split proof obligations.
- Structural induction over transition alternatives.
- Property decomposition.
- Symbolic assignment extraction and substitution.
- Frame reasoning and witness preservation.
- Structural implication and disjunction subsumption.
- Proof caching.
- Houdini-style inductive invariant learning.

Verification produces one of the following principal outcomes:

- **SAFE:** the property is established for arbitrary execution lengths within the configured symbolic model.
- **UNSAFE:** a reachable counterexample demonstrates a property violation.
- **UNKNOWN:** the verification procedure has not established either safety or a reachable violation.

Execution errors and resource limitations are reported separately. An unsuccessful induction proof does not constitute a reachable counterexample.

## Experimental Evaluation

The configuration suite comprises 12 scenarios, five modeled actions, four independent security requirements and six registered property representations.

The scenarios cover missing party approvals, stale approvals, mixed-revision approvals, legitimate training lifecycle behavior, resource capacity and large-scale infrastructure authorization.

### Regression Results

| Metric | Result |
|---|---:|
| Configurations | 12 |
| Verification checks | 60 |
| SAFE | 50 |
| UNSAFE | 10 |
| UNKNOWN | 0 |
| ERROR | 0 |
| NO_RESULT | 0 |
| Successful regression checks | 60/60 |

All recorded verification outcomes match their expected results.

All 50 SAFE outcomes were established through structural one-step induction. The ten UNSAFE outcomes were established through reachable counterexamples generated by bounded model checking.

The reported regression run exercises all four distinct security requirements across all twelve configurations, with selected alternative property representations.

### Selected Verification Results

| Scenario | Property | Result | Solving time (s) |
|---|---|---|---:|
| Missing party approval | Joint approval | UNSAFE | 0.0182 |
| Stale approval | Fresh joint approval | UNSAFE | 0.0173 |
| Update then start | Fresh joint approval | UNSAFE | 0.0810 |
| Mixed-version approvals | Fresh joint approval | UNSAFE | 0.0174 |
| Secure baseline | Fresh joint approval | SAFE | 0.0113 |
| Declare, approve and start | Fresh joint approval | SAFE | 0.0144 |
| Large secure | Joint approval | SAFE | 10.3089 |
| Large secure | Fresh joint approval | SAFE | 9.9209 |
| Large secure | Resource capacity | SAFE | 69.3436 |
| Large stale approval | Fresh joint approval (decomposed) | UNSAFE | 77.1244 |
| Eight training runs | Fresh joint approval | SAFE | 0.3355 |

The reported aggregate solving time across the 60 verification checks is approximately 290 seconds.

The reported times exclude symbolic specification construction and other computations outside the verification timers.

### Scalability Evaluation

The two largest configurations contain:

| Model dimension | Value |
|---|---:|
| Treaty parties | 2 |
| Principals | 50 |
| Training runs | 25 |
| Configuration revisions | 75 |
| Initially allocated approvals | 50 |
| Approval capacity | 150 |
| Logical GPU capacity | 256 |

Both configurations exercise the same infrastructure dimensions under different approval enforcement policies.

The restrictive configuration satisfies all tested security requirements, whereas the weakened configuration admits a reachable stale-approval violation.

Structural disjunction subsumption significantly improves the verification of joint-approval properties. For the large secure configuration, an observed solving time of 469.1422 seconds was reduced to 10.3089 seconds, corresponding to approximately a 45.5-fold speedup in the reported experiments.

These measurements represent experimental observations rather than controlled performance guarantees.

## Getting Started

The evaluation distribution includes a standalone Linux x86-64 executable, its runtime dependencies, configuration scenarios and regression tests.

No Python environment or separate CVC5 installation is required.

### Clone the Repository

```bash
git clone https://github.com/smai-dev/toy-open-co-audit-mpta-evaluation.git
cd toy-open-co-audit-mpta-evaluation
```

### Verify a Configuration

From the repository root:

```bash
./audit_cli.dist/co-audit \
    configurations/05_secure_baseline.json \
    --property fresh_joint_approval_on_start \
    --depth 1 \
    --base-k-step 1 \
    --k-step 1 \
    --no-lemmas \
    --structural-induction \
    --split-induction
```

### Discover a Reachable Security Violation

```bash
./audit_cli.dist/co-audit \
    configurations/03_update_then_start.json \
    --property fresh_joint_approval_on_start \
    --depth 2 \
    --base-k-step 2 \
    --no-lemmas \
    --cex-vars actor,request,training_runs,approvals,approval_live
```

### Verify a Large Configuration

```bash
./audit_cli.dist/co-audit \
    configurations/07_large_secure.json \
    --property fresh_joint_approval_on_start_decomposed \
    --depth 1 \
    --no-lemmas \
    --structural-induction \
    --split-induction \
    --structural-timeout-ms 10000
```

Display the available verification options:

```bash
./audit_cli.dist/co-audit --help
```

### Run the Complete Regression Suite

From the repository root:

```bash
cd tests
bash run_all.sh
```

The regression suite generates:

- `results.txt`: complete verification output, proof diagnostics and counterexamples.
- `summary.txt`: verification outcomes and solving times for each configuration and property.

Display the verification summary:

```bash
cat summary.txt
```

### Run an Individual Scenario

From the `tests/` directory:

```bash
bash 07_large_secure.sh
```

## Configuration Scenarios

| Configuration | Scenario |
|---|---|
| `01_missing_party_approval` | Missing authorization from a treaty party. |
| `02_stale_approval` | Approvals referring to an obsolete revision. |
| `03_update_then_start` | Configuration update followed by execution with stale approvals. |
| `04_mixed_version_approvals` | Different parties approve different revisions. |
| `05_secure_baseline` | Strict multi-party and revision-specific authorization. |
| `06_declare_approve_start` | Training lifecycle beginning without initial approvals. |
| `07_large_secure` | Large infrastructure with restrictive authorization. |
| `08_large_stale_approval` | Large infrastructure with weakened freshness enforcement. |
| `09_diag_principals20` | Increased principal catalogue. |
| `10_diag_configurations12` | Increased configuration revision catalogue. |
| `11_diag_approval_slots24` | Increased approval allocation capacity. |
| `12_diag_training_runs8` | Increased number of training runs and dependent entities. |

The configuration files are available in the `configurations/` directory. Users can modify the provided configurations or define additional scenarios to investigate multi-party authorization, governance policies and infrastructure security requirements.

## Scope and Limitations

Toy Open Co-Audit operates over explicitly configured symbolic models with finite entity catalogues and bounded approval allocation capacities. Inductive proofs establish safety for arbitrary execution lengths within these modeling boundaries.

The framework verifies logical training authorization and governance requirements. It does not establish physical GPU workload integrity, hardware authenticity, model-weight authenticity, actual resource utilization or the absence of covert execution.

The current model assumes a single compute facility, static role assignments and immutable configuration catalogues. Approval revocation, workload restart and inter-facility scheduling are outside its scope.

The framework models a restricted part of the Open Co-Audit proposal rather than the complete protocol. Its guarantees depend on the fidelity of the symbolic model, configured policies, operational semantics and independent security specifications.

## Research Directions

- Scalable symbolic verification of AI infrastructure governance.
- Automated verification of multi-party authorization and treaty compliance.
- Property-directed abstraction and automatic invariant generation.
- Formal verification of distributed auditing and governance workflows.
- Verification of evolving workload configurations and authority relationships.
- Integration of symbolic verification into AI safety, infrastructure assurance and governance frameworks.
