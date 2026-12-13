# Molecule GitHub Action

A GitHub Action that runs [Molecule](https://github.com/ansible/molecule)
to test Ansible roles and collections.

It runs the [`ghcr.io/its-me/ansible`](https://github.com/its-me?tab=packages)
container image with molecule and its plugins, so there's no Python setup or
package install on the runner. Test instances are created through the
runner's Docker socket, so scenarios using the `docker` driver work as is.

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
steps of the same job, so the steps can run one by one:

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

| Name                | Description                                                                                         | Default                           |
| ------------------- | --------------------------------------------------------------------------------------------------- | --------------------------------- |
| `command`           | Molecule command to run, e.g. `test`, `converge`, `verify`, `lint` or `destroy`.                    | `test`                            |
| `args`              | Whitespace-separated arguments passed to the molecule command, e.g. `--all` or `--scenario-name <name>`. | _(unset)_                         |
| `working-directory` | Directory of the role or collection to test, relative to the workspace.                             | `.`                               |
| `env`               | Whitespace-separated names of environment variables to pass into the container, e.g. secrets set in the step's `env`. | _(unset)_                         |
| `image`             | Container image with molecule as its entrypoint.                                                    | `ghcr.io/its-me/ansible:molecule` |

The workspace and the runner temp directory are mounted at the same paths
as on the runner, so paths in output match the repository layout. Molecule
runs as the runner user, so files it creates stay writable for later steps.

`args` is split on whitespace without shell quoting or glob expansion.

The action uses Docker, so it needs a Linux runner.

## License

[MIT](LICENSE)
