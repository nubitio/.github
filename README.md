# nubitio/.github

Organization defaults for [Nubit](https://github.com/nubitio). GitHub copies these into any repository that does not define its own file of the same name.

| Path | Role |
| --- | --- |
| `profile/README.md` | Public org profile at [github.com/nubitio](https://github.com/nubitio) |
| `CONTRIBUTING.md` | Default contributing guide |
| `CODE_OF_CONDUCT.md` | Conduct |
| `SECURITY.md` | How to report vulnerabilities |
| `SUPPORT.md` | Where to ask for help |
| `PULL_REQUEST_TEMPLATE.md` | Default PR body |
| `ISSUE_TEMPLATE/` | Bug / feature forms + contact links |
| `CODEOWNERS` | Default review owner |
| `.github/workflows/reusable-*.yml` | Reusable Actions (`workflow_call`): CI, security, conventional commits, release, Portainer deploy |
| `workflow-templates/` | Starter workflows in the Actions “new workflow” UI |

## Use a reusable workflow

```yaml
jobs:
  php:
    uses: nubitio/.github/.github/workflows/reusable-ci-php.yml@main
    with:
      php-version: "8.4"
```

### Runners

Every job runs on GitHub's `ubuntu-latest` unless the caller asks for another runner. The security, commit and version-tag workflows run on the label in `runner_provider` when it starts with `codebuild-` or `blacksmith-`; any other value, such as `github`, means GitHub's runners. The other workflows still accept the input and ignore it.

### Release and deploy (Conventional Commits → SemVer → GHCR → Portainer)

| Workflow | Does |
| --- | --- |
| `reusable-conventional-commits.yml` | Checks the PR title (the squash subject) and every commit subject |
| `reusable-release.yml` | Picks the next SemVer from the commits since the last tag, builds and pushes the image to GHCR, scans it with Trivy, creates the tag and the GitHub release |
| `reusable-deploy-portainer.yml` | Sets the version variable of a Portainer stack, redeploys with a fresh pull keeping the compose file, and waits for the page to show the version |
| `reusable-deploy-hostingctl.yml` | Blue/green deploy of a released image with hostingctl over a per-app SSH key (no downtime; a failed health check keeps the old version), then waits for the page to show the version |
| `reusable-deploy-hostingctl-oidc.yml` | The same deploy without any key in GitHub: the job hands its OIDC token to nubit-control (`deploy.nubit.io`), which queues it for the server's hostingctl agent; the agent checks the token again (repo and repo id, branch, environment and this workflow). Input `server` (org variable `HOSTINGCTL_SERVER`); the caller job needs `id-token: write`. Replaces the SSH one |

Version rules: `feat` → minor, `fix`/`perf`/`revert` → patch, `!` or `BREAKING CHANGE:` → major (minor while 0.x); anything else releases nothing. The first release after a pre-release tag drops the suffix. Each file's header has a caller example; [nubitio/vinka](https://github.com/nubitio/vinka/blob/main/.github/workflows/release.yml) and [nubitio/illari](https://github.com/nubitio/illari/blob/main/.github/workflows/release.yaml) use all three: CI calls the repo's release workflow as its last job on a push to `main` (not `workflow_run`, which zizmor flags as a dangerous trigger).

Deploy needs, on the caller repo: secret `PORTAINER_API_KEY` and variables `PORTAINER_URL`, `PORTAINER_ENDPOINT_ID`, `PORTAINER_STACK_ID`. The job runs in the `production` environment, where reviewers can be required.

A repository that needs different CI should keep its own `.github/workflows` and ignore these templates.

## What this repo cannot do

Files here are defaults, not policy. Branch protection, rulesets and secret scanning are configured in each repository's or the organization's settings.

Do not store secrets here.
