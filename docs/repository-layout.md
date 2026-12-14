# Repository layout

Each package is isolated in `packages/<package-name>/`.

The build scripts deliberately separate recipe validation, package compilation, repository metadata generation, and publishing. This keeps source definitions reviewable while allowing `repo/` to be generated from the package list.

Generated package files and repository databases are deployment artifacts, not source files.
