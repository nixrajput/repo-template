# Contributing to {{REPO}}

Thanks for your interest in {{REPO}}. Please follow the [Code of Conduct](https://github.com/nixrajput/.github/blob/main/CODE_OF_CONDUCT.md).

## Set up

```bash
git clone https://github.com/nixrajput/{{REPO}}.git
cd {{REPO}}
git config commit.template .gitmessage
```

## The checks

```bash
./check.sh
```

CI runs the same script. It must pass before a PR can merge. It checks the shell scripts and the README.

## Workflow

1. Create a branch from `main` with a descriptive name, such as `feat/csv-export` or `fix/empty-input`.
2. Write a test that fails without your change.
3. Change only what the PR is about.
4. If users receive the change, add an entry to `CHANGELOG.md`. After the first release, also raise `VERSION`. Use a patch version for a fix, a minor version for a feature and a major version for a breaking change.
5. If users see the change, update the README in the same PR.
6. Open the PR. Its title becomes the commit message, so write it as a Conventional Commit: `feat: add CSV export`.

## Releases

A merge into `main` that raises `VERSION` creates the tag `vX.Y.Z` and a GitHub release. The version `0.0.0` means that the project has no release yet. Until the first release, a PR can keep the version that `main` has.

## Report a problem

Bugs and ideas go to [Issues](https://github.com/nixrajput/{{REPO}}/issues). Never report a vulnerability in a public issue. Follow the [security policy](https://github.com/nixrajput/.github/blob/main/SECURITY.md) instead.
