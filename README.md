# openmediavault-build-tools

Shared build, format and lint tools for all openmediavault packages, no matter whether they are
located in `deb/` of the [openmediavault](https://github.com/openmediavault/openmediavault)
repository or in a dedicated repository.

## Installation

```shell
make install_deps    # Debian/Ubuntu packages and Python tools
sudo make install    # Install to /usr/local/share/openmediavault-build-tools
```

To update, run `git pull && sudo make install`. To remove the tools, run `sudo make uninstall`.

## Use in a package

Add this line to `debian/rules`:

```make
include $(wildcard /usr/local/share/openmediavault-build-tools/openmediavault.mk)
```

The package can still be built if the tools are not installed; only the `omv_*` targets are missing then.

```shell
fakeroot debian/rules omv_lint_php
```

| Target | Description |
|---|---|
| `omv_fix_php`, `omv_lint_php` | Format or check PHP code with php-cs-fixer |
| `omv_fix_py` | Format Python code with autopep8 and isort |
| `omv_lint_pep8` | Check the Python code format with autopep8 |
| `omv_lint_py` | Check Python code with pylint |
| `omv_fix_go`, `omv_lint_go` | Format or check all Go modules with gofmt, `go vet` (check only) and `go mod tidy` |
| `omv_lint_i18n` | Check the syntax and placeholders of PO files |
| `omv_lint_salt` | Check the Jinja2 syntax of SLS and J2 files |
| `omv_build_pot` | Build the PO template file |
| `omv_tx_status`, `omv_tx_pull_po`, `omv_tx_push_pot` | Synchronize translations with Transifex |
| `omv_build_doc` | Build the Doxygen documentation |
| `omv_clean_scm` | Remove SCM directories from the package build directory |
| `source` | Build the source package |

The Transifex targets use `.tx/config` of the package, or that of the parent directory if there is none.

The lint and format targets also work in a directory without `debian/rules`, e.g. `deb/`:

```shell
make -f /usr/local/share/openmediavault-build-tools/openmediavault.mk omv_lint_php
```

## Use in GitHub workflows

```yaml
jobs:
  package-checks:
    uses: openmediavault/openmediavault-build-tools/.github/workflows/package-checks.yaml@v1
    with:
      path: .    # `deb` in the openmediavault repository
```

The tag `v1` is moved for compatible changes. Incompatible changes get a new major tag.

## Test

```shell
make test
```
