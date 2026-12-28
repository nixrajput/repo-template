<div align="center">

<!-- Write: the logo, if the project has one. Save it as assets/logo.svg and show it here with <img src="assets/logo.svg" width="96" alt="{{REPO}}">. -->

# {{REPO}}

{{DESCRIPTION}}

<!-- Write: a one-line hook that replaces the description above. Make it memorable, not a description. -->

<!-- Write: in a private repo, delete the badges below, their links at the end of the file and the contributors picture. Those services read only public repos. -->

[![CI](https://github.com/nixrajput/{{REPO}}/actions/workflows/ci.yml/badge.svg)][ci]
[![Stars](https://img.shields.io/github/stars/nixrajput/{{REPO}})][repo]
[![Contributors](https://img.shields.io/github/contributors/nixrajput/{{REPO}})][contributors]
[![License: MIT](https://img.shields.io/github/license/nixrajput/{{REPO}})][license]
[![Last commit](https://img.shields.io/github/last-commit/nixrajput/{{REPO}}?label=last%20commit)][repo]
[![Issues](https://img.shields.io/github/issues/nixrajput/{{REPO}}?label=issues)][issues]
[![PRs](https://img.shields.io/github/issues-pr/nixrajput/{{REPO}}?label=PRs)][pulls]

<!-- Write: the claim row here, as <strong>fact &middot; fact</strong><br> with a <sub> footnote. Only facts that a reader can check. Say what you do not claim. -->

[Getting started](#getting-started) &middot; [The checks](#the-checks-a-pr-must-pass) &middot; [Contributing](#contributing)

<!-- Write: if the project has a site with llms.txt, a <sub> line here that points AI agents to it. -->

</div>

---

## Contents

- [Contents](#contents)
- [Getting started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Install](#install)
- [The checks a PR must pass](#the-checks-a-pr-must-pass)
- [Contributing](#contributing)
- [Contributors](#contributors)
- [License](#license)
- [Support the project](#support-the-project)
- [Connect](#connect)

<!-- Write: "## Before and after", the real code or steps that this project replaces. -->

<!-- Write: "## Overview", what the project is, for whom, and what it does not do yet. -->

## Getting started

### Prerequisites

- [Git](https://git-scm.com/)
- [ShellCheck](https://www.shellcheck.net/), for `./check.sh`

### Install

```bash
git clone https://github.com/nixrajput/{{REPO}}.git
cd {{REPO}}
```

<!-- Write: "## Features" or "## Commands", one line for each. -->

<!-- Write: "## How it works", the path of the data and why it works this way. -->

<!-- Write: "## Project structure", what each folder holds. -->

## The checks a PR must pass

`./check.sh` runs these checks, and CI runs the same script. A PR also runs the version check and the dependency review.

```bash
./check.sh
```

| What | Command | What it protects |
| --- | --- | --- |
| Shell scripts | `shellcheck <file>`, for each `*.sh` file that Git tracks | The scripts against known shell mistakes |
| README | `./.github/check-readme.sh` | The contents list and the link references of this file |

<!-- Write: "## Is this for you", when to use it, with a clear "Skip it if". -->

<!-- Write: "## Compared to", real alternatives and when to choose each one. -->

<!-- Write: "## FAQ", answers to the objections that people raise. -->

## Contributing

Contributions are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) lists the checks that a PR has to pass. Bugs and ideas go to [Issues](https://github.com/nixrajput/{{REPO}}/issues). Vulnerabilities follow the [security policy](https://github.com/nixrajput/.github/blob/main/SECURITY.md).

## Contributors

Thanks to everyone who has contributed to {{REPO}}.

<a href="https://github.com/nixrajput/{{REPO}}/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=nixrajput/{{REPO}}" alt="Contributors" />
</a>

## License

Licensed under the **MIT** license. See [LICENSE](LICENSE).

## Support the project

<div align="center">

{{REPO}} is MIT licensed and free to use. If it helps you, sponsorship is welcome.

<br />

<a href="https://github.com/sponsors/nixrajput">
  <img src="https://img.shields.io/badge/Sponsor_on_GitHub-EA4AAA?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="GitHub Sponsors" />
</a>
<a href="https://ko-fi.com/nixrajput">
  <img src="https://img.shields.io/badge/Ko--fi-FF5E5B?style=for-the-badge&logo=kofi&logoColor=white" alt="Ko-fi" />
</a>
<a href="https://www.buymeacoffee.com/nixrajput">
  <img src="https://img.shields.io/badge/Buy_Me_a_Coffee-FFDD00?style=for-the-badge&logo=buymeacoffee&logoColor=black" alt="Buy Me a Coffee" />
</a>

</div>

## Connect

<div align="center">

**Nikhil Rajput**

<a href="https://github.com/nixrajput"><img src="https://img.shields.io/badge/GitHub-181717?style=for-the-badge&logo=github&logoColor=white" alt="GitHub" /></a>
<a href="https://linkedin.com/in/nixrajput"><img src="https://img.shields.io/badge/LinkedIn-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white" alt="LinkedIn" /></a>
<a href="https://x.com/nixrajput"><img src="https://img.shields.io/badge/X-000000?style=for-the-badge&logo=x&logoColor=white" alt="X" /></a>
<a href="https://instagram.com/nixrajput"><img src="https://img.shields.io/badge/Instagram-E4405F?style=for-the-badge&logo=instagram&logoColor=white" alt="Instagram" /></a>
<a href="https://telegram.me/nixrajput"><img src="https://img.shields.io/badge/Telegram-26A5E4?style=for-the-badge&logo=telegram&logoColor=white" alt="Telegram" /></a>
<a href="mailto:nkr.nikhil.nkr@gmail.com"><img src="https://img.shields.io/badge/Email-EA4335?style=for-the-badge&logo=gmail&logoColor=white" alt="Email" /></a>

</div>

[ci]: https://github.com/nixrajput/{{REPO}}/actions/workflows/ci.yml
[repo]: https://github.com/nixrajput/{{REPO}}
[issues]: https://github.com/nixrajput/{{REPO}}/issues
[pulls]: https://github.com/nixrajput/{{REPO}}/pulls
[contributors]: https://github.com/nixrajput/{{REPO}}/graphs/contributors
[license]: LICENSE
