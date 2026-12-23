# Stakeholder Collaboration Pack

Editable workshop and review materials for inspectors, analysts, engineering reviewers, and product stakeholders.

## Current application baseline

The current Flutter app (version `v1.0.1`) provides Flaw Acceptance, UT, PAUT, TOFD, and Validation Block Designer modules. Phone navigation uses bottom navigation with TOFD and Validation Block Designer available from **More**; focused workflow sections reduce page-level scrolling. The app-bar info icon opens the engineering-status disclosure. The app is based on the HTML reference and its calculations are not independently approved engineering criteria. The Flutter Validation Block view is interactive but does not currently export SVG, PNG, or PDF.

Product Owned By: Jigar Mehta; Authored By: Nebulus Softwares

## Review deployment

The Flutter web app can be reviewed using the repository's GitHub Pages deployment. After enabling **Settings → Pages → Build and deployment → GitHub Actions** and merging/pushing to `main`, find the published URL in **Settings → Pages** or the Pages workflow's deployment summary. Pull requests run checks but do not publish a deployment. The published site is public when the repository is public and remains a prototype for behavior review, not engineering approval.

## Files

- [Stakeholder workshop guide](./stakeholder_workshop_guide.docx) — roles, workflows, input/output discussion, diagram review, and feedback prompts.
- [Engineering review workbook](./engineering_review_workbook.xlsx) — separate sheets for module inventory, input/output catalog, formula review, worked examples, diagram feedback, feedback log, and decisions.

## How to collaborate

1. Make a working copy of the workbook for each review cycle, or coordinate edits to one shared copy.
2. Use stable feature and case IDs when adding comments or examples.
3. Record units, code edition, clause/table, and source for engineering claims.
4. Mark prototype observations separately from approved requirements and independently verified calculations. A passing software test does not verify the engineering basis.
5. Add decisions and owners to the decision log; do not silently overwrite unresolved feedback.
6. Return reviewed copies to the project maintainers for reconciliation into the canonical project documents.

The Word guide and Excel workbook are editable in Microsoft Office and compatible office suites. Share copies through the team's approved document-sharing location; avoid editing independent copies without recording their review cycle or version.

## Engineering review boundary

The HTML reference is a UI and behavior prototype, not an approved source of acceptance criteria. The Formula Catalog and Domain Knowledge documents describe prototype-derived behavior and its review status; consult them before changing engineering behavior. All formula candidates, thresholds, examples, and standards interpretations require traceable source references and competent engineering review before use.

## Canonical sources

- [Project vision](../PROJECT_VISION.md)
- [Domain knowledge](../DOMAIN_KNOWLEDGE.md)
- [Formula catalog](../FORMULA_CATALOG.md)
- [System architecture](../SYSTEM_ARCHITECTURE.md)
- [HTML reference prototype](../reference/ndt_flaw_acceptance_suite.html)
