# Security vulnerability record

## Documented vulnerability: hard-coded credential committed to Git

- **Category:** CWE-798 (use of hard-coded credentials)
- **Severity:** High when the credential is valid or grants access to production data; assess scope and privileges during response.
- **Status:** Documented risk scenario for this starter repository. No actual credential was intentionally added or detected as part of this setup.

### Impact

A password, API token, or private key committed to source control can be copied from the current tree, branches, forks, caches, or Git history. An attacker who obtains a still-valid credential may impersonate its owner, access protected systems or data, or incur usage charges.

### Detection with Trivy

The GitHub Actions workflow scans the checked-out filesystem for vulnerabilities and secrets on pushes and pull requests, then scans the built container image for high and critical vulnerabilities before publishing or deploying it. To scan the current filesystem locally, install Trivy and run:

```sh
trivy fs --scanners vuln,secret --severity HIGH,CRITICAL --ignore-unfixed .
```

A high or critical finding causes the corresponding CI scan to fail. The filesystem scan examines the checked-out tree, not all Git history; rotate exposed credentials and assess repository history separately. Do not put a real secret in a test fixture to demonstrate detection.

### Response and prevention

1. Revoke and rotate the exposed credential immediately; deleting the text from the latest commit is not sufficient.
2. Review provider audit logs and access permissions for possible misuse; reduce the credential's scope where possible.
3. Remove the credential from tracked files and, if required, coordinate a history rewrite. Treat existing clones and forks as potentially containing the secret.
4. Store runtime credentials in GitHub Actions environment/repository secrets or a dedicated secret manager, and inject them at runtime.
5. Keep Trivy scans enabled in CI and locally, and review any ignore exceptions carefully.
