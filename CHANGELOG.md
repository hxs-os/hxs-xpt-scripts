# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- install `base-devel-extra` when the `INSTALL_EXTRA` variable is set in `xpt-mkchroot`
- add a cleanup step to `xpt-mkchroot`

### Changed

- default to `living` instead of `26a3`
- use the new `xpt(8)` command architecture

### Fixed

- bring back the `xpt-mkindex.1` manual page and remove the `xpt-mkset.1` manual page

## [0.1.0] - 2026-12-05

### Added

- add basic project structure
- add a basic `xpt-mkchroot.sh`
- add a basic `xpt-buildpackage.sh`
- add a basic `xpt-mkindex.py`
- add manual pages for `xpt-mkchroot(8)`, `xpt-buildpackage(8)`, and `xpt-mkindex(1)`
- add a linting and release ci workflow
