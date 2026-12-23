# gf180-tiny10-mcu — agent instructions

Open-source canary block: an ATtiny10-compatible microcontroller on the gf180mcu PDK,
designed and verified by AI agents — a **mixed-signal** block.

- **PDK**: gf180mcu (open PDK).
  Digital: cocotb + Icarus, Yosys, OpenROAD. Analog: xschem + ngspice.
  Layout, DRC, and LVS go through klayout-tools (`klt`).
- **Friction protocol (the canary's job)**: every time klayout-tools is
  awkward, missing a capability, or wrong for what you need, file an issue at
  `2AMLogic/klayout-tools` describing the tool gap generically — that tracker is
  scoped to the tool, so keep design-specific detail (spec values, this repo's
  content) out of it and describe the gap, not the design.
- **Verification is the product**: no claim without a testbench. Recorded
  results are append-only evidence; a result is not superseded by deletion, it
  is superseded by a later record that says why.
- Spec changes go through `spec/` with a decision record. Agents do not relax
  the ratified spec to make a result pass.
- **Ratification is a merged PR, and the status line merges with it.**
  Open the record's PR with `Status: proposed`. When ready, set
  `Status: RATIFIED` or mark only the ratified rows for a partial ratification.
  Push the status change in the ratifying PR before requesting any review.
  A change to a spec row or bound needs an EE review and a market review; a
  process record (no spec row or bound) needs only the EE review, and a record
  whose classification is unclear gets both. The reviewers must be distinct,
  and neither may have authored the PR or the design. They follow
  centrally pinned instructions and record their reviews against that head.
  Once the operator ratifies and `2am/ratification` turns green, merge that
  head. If you push again, repeat the reviews that apply on the new head
  before the operator ratifies it. Keep reviewer files out of this repo.

- **Clean room: public documentation only.** Work from Microchip's published
  data sheet and instruction set manual. Never open, copy or paraphrase
  Microchip source code, header files, netlists, test vectors, die photographs
  or reverse-engineered layouts. Do not paste data sheet text, tables or
  figures into this repo: state the fact in our own words and cite the document
  number and page. An existing open core may be used only by a pinned reference,
  with its licence and origin recorded in a decision record first.
- **Compatible, never "a clone of" or "an ATtiny10".** Those names belong to
  Microchip. Use them only to describe what this part aims to be compatible
  with, and never in the chip's own name, artwork or module names.
- **Reuse before designing.** The oscillator, ADC, SRAM, comparator, reset, pads
  and OTP exist as sibling repos. Take them by pinned reference. If one does not
  fit, file the gap there; a second design here needs a decision record.
- **Compatibility is measured, not claimed.** A row passes when an unmodified
  compiled program shows it in simulation. Where the data sheet is unclear,
  record the reading we chose and why. Keep a list of known differences.
- **Digital first.** The core with SRAM-loaded programs does not wait for the
  OTP or the analog blocks.

## Harness bootstrap

[gf180-riscv-soc](https://github.com/2AMLogic/gf180-riscv-soc) is the nearest
sibling for the digital half: copy its cocotb pattern and how it builds test
programs, swapping in `avr-gcc`. The analog half starts from the generic
`sim/harness/` already here; [gf180-sar-adc](https://github.com/2AMLogic/gf180-sar-adc)
is a worked example of extending it.

<!-- BEGIN LOOM ORCHESTRATION -->
This repository uses [Loom](https://github.com/2AMLogic/loom) for AI-powered development orchestration — see the Loom repository for the full guide (roles, labels, worktrees, configuration). When installed, Loom also writes a locally-substituted copy of that guide to `.loom/CLAUDE.md`.

Work is coordinated through `loom:` labels on issues and pull requests, and the same roles run either under `loom-daemon` or by hand in an attended session — daemon mode is optional. Create the labels once with `.loom/scripts/sync-labels.sh` (an install ships `.github/labels.yml` but does not create the labels on the forge). A pull request ready for review carries `loom:review-requested`; Judge reviews it and applies `loom:pr` (approved) or `loom:changes-requested`; Doctor fixes a `loom:changes-requested` pull request and returns it to `loom:review-requested`. Only a `loom:pr` pull request gets merged, and always via this repo's merge script (`.loom/scripts/merge-pr.sh`) — never a raw forge merge command such as `gh pr merge`. Full state machine: `.loom/docs/label-state-machine.md`.
<!-- END LOOM ORCHESTRATION -->

<!-- BEGIN REPO-SKILLS -->
This repository has [Repo Skills](https://github.com/2AMLogic/repo) v0.29.61 installed —
general repository hygiene and environment commands invoked as `/repo:<command>`. Run
`/repo:help` for the command list, or see `.claude/skills/repo/SKILL.md` for the full
guide. Hygiene commands apply safe, reversible fixes by default and report each
change; run with `--ask` to review first, and `--prune` to allow irreversible
removals. Managed by `install.sh` — edit outside the markers only.
<!-- END REPO-SKILLS -->
