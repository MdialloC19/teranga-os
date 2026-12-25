# Building TérangaOS editions

The ISO builder uses a Debian 13 (Trixie) amd64 tool container. Desktop targets Trixie; the lightweight and server images remain on Bookworm:

| Edition | Desktop | Installer |
| --- | --- | --- |
| desktop | KDE Plasma 6 | Debian 13 (Trixie) Live Installer |
| leger | Xfce | Debian 12 (Bookworm) Live Installer |
| server | No desktop | Debian 12 (Bookworm) Live Installer from boot menu |

RPi ISO generation is not supported by this pipeline. A board-specific kernel, firmware and boot image pipeline must be validated separately.

All entry points use `scripts/build-edition.sh`: `make desktop`, `make docker-build`, the compatibility wrapper `scripts/build.sh`, and `.github/workflows/build-iso.yml`.

```bash
make test
sudo bash scripts/build-edition.sh --edition desktop
bash scripts/build-edition.sh --edition desktop --prepare-only
```

Live demo credentials are **user / live**. The installed system asks for a personal username and password. No default installed password or automatic disk-erasure confirmation is supplied.

See the complete [installation, VM testing and build guide](INSTALLATION.md) for dependencies, Docker usage, security choices, output paths and release checks.
