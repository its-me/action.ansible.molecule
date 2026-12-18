# Molecule GitHub Action

A GitHub Action that runs [Molecule](https://github.com/ansible/molecule)
to test Ansible roles and collections.

It's a Docker container action based on the
[`ghcr.io/its-me/ansible:molecule`](https://github.com/its-me?tab=packages)
image with molecule and its plugins, so there's no Python setup or package
install on the runner. Test instances are created through the runner's
Docker socket, which GitHub mounts into container actions, so scenarios
using the `docker` driver work as is. Scenarios using the `containers`
driver work too: the image picks the engine whose socket is mounted, which
is Docker on GitHub runners, so the same scenario also runs under Podman
locally.

## Usage

### Test a role

Runs `molecule test` for the default scenario of the role in the
repository root:

```yaml
name: molecule

on:
  push:
    branches: ['**']
  pull_request:
  workflow_dispatch:

permissions:
  contents: read

jobs:
  molecule:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v7
      - uses: its-me/action.ansible.molecule@v0
```

### Test all scenarios of a role in a subdirectory

```yaml
      - uses: actions/checkout@v7
        with:
          submodules: true
      - uses: its-me/action.ansible.molecule@v0
        with:
          args: --all
          working-directory: roles/base
```

### Run molecule steps separately

Molecule's state and the collections it installs stay available to later
steps of the same job that use this action, so the steps can run one by one:

```yaml
      - uses: its-me/action.ansible.molecule@v0
        with:
          command: converge
      - uses: its-me/action.ansible.molecule@v0
        with:
          command: verify
      - if: always()
        uses: its-me/action.ansible.molecule@v0
        with:
          command: destroy
```

## Inputs

| Name                | Description                                                                                         | Default   |
| ------------------- | --------------------------------------------------------------------------------------------------- | --------- |
| `command`           | Molecule command to run, e.g. `test`, `converge`, `verify`, `lint` or `destroy`.                    | `test`    |
| `args`              | Whitespace-separated arguments passed to the molecule command, e.g. `--all` or `--scenario-name <name>`. | _(unset)_ |
| `working-directory` | Directory of the role or collection to test, relative to the workspace.                             | `.`       |

`args` is split on whitespace without shell quoting or glob expansion.
Environment variables set in the step's `env` are available to molecule.

Docker container actions run as root and need a Linux runner.

## License

[MIT](LICENSE)
