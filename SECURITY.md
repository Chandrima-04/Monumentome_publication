# Security and data protection

This repository contains analysis code and study data, not a deployed service.

## Reporting

If you find credentials, personal data that should not be public, or a problem in
the code that could cause data loss on a cluster, please do **not** open a public
issue. Use GitHub's private vulnerability reporting ("Report a vulnerability" under
the Security tab) or contact the maintainer directly.

## Practices

* No credentials are needed or stored. Never commit tokens, cluster passwords or
  `.Renviron`/`.env` files.
* The SLURM scripts run only on the cluster. They take every path from
  environment variables with fixed defaults and never delete anything outside the
  per-sample working directory.
* CI workflows use a read-only token, do not persist checkout credentials, and pin
  third-party actions to commit SHAs.
