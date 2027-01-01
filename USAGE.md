# AtlasPackages

AtlasPackages is an original, lightweight repository of Arch Linux packages maintained with reproducible build scripts.

## Repository layout

- `packages/` contains package recipes and package-specific sources.
- `scripts/` builds packages and generates repository databases.
- `repo/` is generated and should not be edited by hand.
- `.github/workflows/` runs validation and builds packages in Arch Linux containers.

## Adding a package

1. Create `packages/<package-name>/PKGBUILD`.
2. Run `./scripts/check-pkgbuild.sh packages/<package-name>/PKGBUILD`.
3. Build with `./scripts/build-packages.sh packages/<package-name>/PKGBUILD`.
4. Update repository metadata with `./scripts/update-repo.sh`.

## Local build requirements

Arch Linux with `base-devel`, `pacman-contrib`, `namcap`, and `archlinux-keyring`:

```bash
sudo pacman -S --needed base-devel pacman-contrib namcap
./scripts/build-packages.sh
./scripts/update-repo.sh
```

## Signed packages

Set `GPGKEY` to the ID of your signing key for both steps, and every package and the database get a
signature:

```bash
GPGKEY=0123ABCD ./scripts/build-packages.sh
GPGKEY=0123ABCD ./scripts/update-repo.sh
```

Machines that use the repository import the public key once (`sudo pacman-key --add key.asc`, then
`sudo pacman-key --lsign-key 0123ABCD`) and can then use `SigLevel = Required` instead of the line below.

## Use this repository

Publish the files in `repo/` (they sit in one folder, for all architectures), then add this to
`/etc/pacman.conf`:

```ini
[atlaspackages]
SigLevel = Optional TrustAll
Server = https://USERNAME.github.io/atlaspackages
```

Replace `USERNAME` with the GitHub owner that hosts the repository pages.

## Status

The repository starts with a simple `hello-atlas` package and a set of automation scripts. The generated package database is intentionally excluded from source control.

## Package index

Run `./scripts/list-packages.sh` to inspect available package recipes.

## Maintainer checklist

- [ ] Run `./scripts/check-pkgbuild.sh`
- [ ] Review package metadata and license
- [ ] Build the package on a clean Arch Linux environment
- [ ] Update repository metadata with `./scripts/update-repo.sh`
- [ ] Publish packages and database files
