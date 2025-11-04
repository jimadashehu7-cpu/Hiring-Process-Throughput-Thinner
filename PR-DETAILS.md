# Pull Request Details

## Summary
Introduce two Clarity smart contracts for a transparent hiring pipeline:
- resume-ocr-overfitter: keyword-weighted screening with k-NN-style scoring and pass/fail thresholds.
- panelist-availability-solver: multi-panelist availability capture and deterministic slot booking.

## Motivation
Provide an auditable, deterministic path from resume submission to interview scheduling, reducing bias and improving throughput.

## Changes
- Add `contracts/resume-ocr-overfitter.clar` implementing keyword registry, candidate submissions, scoring, and stats.
- Add `contracts/panelist-availability-solver.clar` implementing panelist registry, availability slots, interview requests, bookings, and stats.
- Ensure no cross-contract calls or trait usage.
- Project configured via `Clarinet.toml` and `package.json`.

## Testing
- Run `clarinet check` to validate syntax and invariants.
- Future tests can be added in `tests/` for functional scenarios (screening, booking, cancellation).

## Security Notes
- Admin-only mutations for registry and booking actions.
- Basic input validations and status transitions.
- Avoids reentrancy and uses immutable maps for auditability.

## Screenshots
N/A

## Checklist
- [x] Contracts compile with `clarinet check`
- [x] README explains the system
- [x] No cross-contract calls or trait usage
- [x] PR body avoids repeating the title
