# SPDX-License-Identifier: GPL-3.0-or-later
"""Regression checks for the real staged ISO configuration (no root needed)."""
import json
import os
import re
import shutil
import subprocess
import tempfile
import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

class BuildConfigurationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory(prefix="teranga-test-")
        cls.base = Path(cls.tmp.name)
        cls.build = cls.base / "build with spaces"
        cls.stages = {}
        for edition in ("desktop", "leger", "server"):
            result = subprocess.run(["bash", str(ROOT / "scripts/build-edition.sh"),
                "--edition", edition, "--build-root", str(cls.build), "--prepare-only"],
                cwd=cls.base, capture_output=True, text=True)
            if result.returncode:
                raise AssertionError(result.stdout + result.stderr)
            cls.stages[edition] = next(cls.build.glob(edition + ".*"))

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def packages(self, edition):
        result = set()
        for path in (self.stages[edition] / "config/package-lists").glob("*.chroot"):
            result.update(line.strip() for line in path.read_text().splitlines()
                          if line.strip() and not line.startswith("#"))
        return result

    def test_explicit_live_account_prerequisites(self):
        for edition in self.stages:
            self.assertTrue({"user-setup", "sudo", "live-config", "live-config-systemd", "live-tools"}
                            <= self.packages(edition), edition)

    def test_generated_options_include_real_installer_and_live_account(self):
        mock = self.base / "mock-bin"
        mock.mkdir(exist_ok=True)
        program = mock / "lb"
        program.write_text("#!/usr/bin/env python3\nimport sys,json\nprint(json.dumps(sys.argv[1:]))\n")
        program.chmod(0o755)
        for stage in self.stages.values():
            config = stage / "auto/config"
            subprocess.run(["bash", "-n", str(config)], check=True)
            result = subprocess.run(["bash", str(config)], env=dict(os.environ,
                PATH=str(mock) + os.pathsep + os.environ["PATH"]), check=True,
                capture_output=True, text=True)
            args = json.loads(result.stdout)
            self.assertEqual(args[:2], ["config", "noauto"])
            self.assertEqual(args[args.index("--debian-installer") + 1], "live")
            self.assertEqual(args[args.index("--debian-installer-gui") + 1], "true")
            self.assertEqual(args[args.index("--cache-stages") + 1], "bootstrap")
            self.assertEqual(args[args.index("--firmware-chroot") + 1], "false")
            self.assertEqual(args[args.index("--firmware-binary") + 1], "false")
            self.assertIn("username=user", args[args.index("--bootappend-live") + 1])
            preseed = Path(args[args.index("--debian-installer-preseedfile") + 1])
            if not preseed.is_absolute():
                preseed = next(self.build.glob("*/" + str(preseed)))
            self.assertTrue(preseed.is_file())

    def test_installed_credentials_are_not_preseeded(self):
        forbidden = re.compile(r"^\s*d-i\s+passwd/(?:username|user-fullname|user-password(?:-again|-crypted)?|root-password(?:-again|-crypted)?)\s", re.M)
        for stage in self.stages.values():
            preseed = (stage / "config/includes.installer/preseed.cfg").read_text()
            self.assertIsNone(forbidden.search(preseed))
            self.assertIn("passwd/make-user boolean true", preseed)
            self.assertIn("passwd/root-login boolean false", preseed)
            self.assertIn("allow-password-weak boolean false", preseed)
            self.assertNotRegex(preseed, r"(?m)^d-i partman.*confirm.*true")

    def test_desktop_and_server_stay_separate(self):
        desktop = self.packages("desktop")
        self.assertIn("kde-plasma-desktop", desktop)
        self.assertIn("sddm", desktop)
        self.assertNotIn("lightdm", desktop)
        server_hooks = list((self.stages["server"] / "config/hooks/live").glob("*"))
        self.assertFalse(any("theme" in p.name for p in server_hooks))
        self.assertIn("openssh-server", self.packages("server"))

    def test_desktop_stages_one_first_login_theme(self):
        stage = self.stages["desktop"] / "config"
        tree = stage / "includes.chroot"
        hook = stage / "hooks/live/03-kde-windows-theme.hook.chroot"
        subprocess.run(["bash", "-n", str(hook)], check=True)
        settings = hook.read_text()
        identifier, = re.findall(r"^LookAndFeelPackage=(.+)$", settings, re.M)
        path = Path("usr/share/plasma/look-and-feel") / identifier
        theme = tree / path
        metadata = json.loads((theme / "metadata.json").read_text())
        self.assertEqual(metadata["KPlugin"]["Id"], identifier)
        self.assertIn("Plasma/LookAndFeel", metadata["KPlugin"]["ServiceTypes"])
        self.assertIn("Containment=org.kde.plasma.folder", (theme / "contents/defaults").read_text())
        layout = theme / "contents/layouts/org.kde.plasma.desktop-layout.js"
        self.assertTrue(layout.is_file())
        self.assertNotIn("plugin=org.kde.plasma.desktop\n", settings)
        self.assertNotIn("[Containments]", settings)
        self.assertNotIn("plasma-apply-wallpaperimage", settings)
        self.assertNotIn("plasmashell --replace", settings)
        self.assertFalse(list(tree.rglob("*-appletsrc")))
        self.assertTrue((tree / "usr/share/plasma/desktoptheme/Windows-modern-dark/metadata.desktop").is_file())
        self.assertTrue((tree / "usr/share/icons/windows-modern/index.theme").is_file())
        self.assertTrue((tree / "usr/share/Kvantum/Windows-modern/Windows-modern.kvconfig").is_file())
        self.assertTrue((tree / "usr/share/aurorae/themes/windows-modern-dark-aurorae/decoration.svg").is_file())
        for edition in ("leger", "server"):
            self.assertFalse((self.stages[edition] / "config/includes.chroot" / path).exists())
        for image in ("wallpapers/TerangaDakar/contents/images/1024x1024.jpg",
                      "terangaos/branding/logo-icon.png"):
            self.assertTrue((tree / "usr/share" / image).read_bytes().startswith(b"\xff\xd8\xff"))
        sddm = (stage / "hooks/live/04-sddm-theme.hook.chroot").read_text()
        self.assertIn("background=/usr/share/backgrounds/terangaos/dakar-sunset.png", sddm)
        self.assertIn("logo=/usr/share/terangaos/branding/avatar.png", sddm)
        favorites = tree / "etc/xdg/kicker-extra-favoritesrc"
        self.assertIn("IgnoreDefaults=true", favorites.read_text())
        self.assertIn("Prepend=org.kde.dolphin.desktop;firefox-esr.desktop;libreoffice-writer.desktop;thunderbird.desktop;org.kde.konsole.desktop", favorites.read_text())
        start_menu = (tree / "usr/share/plasma/plasmoids/org.kde.windowsmodern.startmenu/contents/ui/main.qml").read_text()
        self.assertIn("favoritesModel.favorites = Plasmoid.configuration.favoriteApps.map(activityFavoriteId)", start_menu)
        self.assertIn('return id.endsWith(".desktop") ? "applications:" + id : id;', start_menu)
        self.assertTrue({"qml6-module-qt-labs-platform", "qml6-module-qt5compat-graphicaleffects",
                         "qml6-module-org-kde-kirigami", "systemsettings", "plasma-desktop",
                         "dolphin", "firefox-esr", "libreoffice", "thunderbird", "konsole",
                         "qt6-style-kvantum"}
                        <= self.packages("desktop"))
        editions = json.loads((ROOT / "config/editions.json").read_text())
        bases = {item["edition"]: item["codename"] for item in editions}
        self.assertEqual(bases["desktop"], "trixie")
        self.assertEqual(bases["leger"], "bookworm")
        self.assertEqual(bases["server"], "bookworm")
        applet = (self.stages["desktop"] / "config/includes.chroot/usr/share/plasma/plasmoids"
                  / "org.kde.windowsmodern.startmenu")
        self.assertTrue((applet / "contents/ui/Win11MenuRepresentation.qml").is_file())
        self.assertTrue((applet / "LICENSE").is_file())

    @unittest.skipUnless(shutil.which("node"), "Optional JavaScript layout test requires Node.js")
    def test_panel_behavior_on_first_and_repeated_login(self):
        themes = self.stages["desktop"] / "config/includes.chroot/usr/share/plasma/look-and-feel"
        layout, = themes.glob("*/contents/layouts/org.kde.plasma.desktop-layout.js")
        subprocess.run(["node", str(ROOT / "tests/plasma-layout.js"), str(layout)], check=True)

    def test_security_and_branding_hooks_are_actually_staged(self):
        for stage in self.stages.values():
            hooks = stage / "config/hooks/live"
            self.assertTrue((hooks / "01-security-hardening.hook.chroot").is_file())
            self.assertTrue((hooks / "02-branding.hook.chroot").is_file())
            text = (hooks / "01-security-hardening.hook.chroot").read_text()
            self.assertNotIn("ufw allow ssh", text)
            self.assertIn('. /etc/os-release', text)
            self.assertIn('codename=${VERSION_CODENAME}-security', text)
            self.assertNotIn("Unattended-Upgrade::Allowed-Origins", text)
            self.assertIn("20auto-upgrades", text)

    def test_no_empty_keyring_is_injected(self):
        for stage in self.stages.values():
            for hook in (stage / "config/hooks/live").glob("*"):
                text = hook.read_text()
                self.assertNotIn("default.keyring", text)
                self.assertNotIn("GNOME_KEYRING_CONTROL=", text)

    def test_xml_payloads_are_well_formed(self):
        count = 0
        for stage in self.stages.values():
            for hook in (stage / "config/hooks/live").glob("*"):
                lines = hook.read_text().splitlines()
                for i, line in enumerate(lines):
                    match = re.search(r"<<\s*['\"]?([A-Za-z_][A-Za-z_0-9]*)['\"]?\s*$", line)
                    if not match:
                        continue
                    end = next((j for j in range(i + 1, len(lines)) if lines[j] == match[1]), None)
                    if end is None:
                        continue
                    payload = "\n".join(lines[i + 1:end])
                    if payload.lstrip().startswith("<?xml"):
                        ET.fromstring(payload)
                        count += 1
        self.assertGreater(count, 5)

    def test_guide_and_branding_assets_are_included(self):
        for stage in self.stages.values():
            guide = stage / "config/includes.binary/INSTALLATION.md"
            self.assertTrue(guide.is_file())
            self.assertIn("`user` | `live`", guide.read_text())
            self.assertTrue((stage / "config/includes.chroot/usr/share/backgrounds/terangaos/dakar-sunset.png").is_file())

    def test_repeated_builds_share_only_the_verified_package_cache(self):
        first = self.stages["desktop"]
        result = subprocess.run(["bash", str(ROOT / "scripts/build-edition.sh"),
            "--edition", "desktop", "--build-root", str(self.build), "--prepare-only"],
            cwd=self.base, capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        stages = list(self.build.glob("desktop.*"))
        self.assertGreater(len(stages), 1)
        self.assertEqual(len({(p / "cache").resolve() for p in stages}), 1)
        self.assertTrue(all((p / "cache").is_symlink() for p in stages))
        self.assertTrue((first / "config/includes.installer/preseed.cfg").is_file())

    def test_external_output_keeps_linux_build_tree_separate(self):
        build = self.base / "linux-build"
        output = self.base / "shared-output" / "output"
        result = subprocess.run(["bash", str(ROOT / "scripts/build-edition.sh"),
            "--edition", "desktop", "--build-root", str(build), "--output-dir", str(output),
            "--prepare-only"], cwd=self.base, capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue(next(build.glob("desktop.*")).is_dir())
        self.assertTrue(output.is_dir())
        self.assertTrue((output.parent / "logs").is_dir())
        self.assertFalse(any(output.glob("desktop.*")))

    def test_invalid_or_missing_edition_fails_before_build(self):
        for options in (["--edition"], ["--edition", "typo"], ["--edition", "rpi"],
                        ["--all", "--edition", "desktop"], ["--edition", 'desktop" | bad']):
            result = subprocess.run(["bash", str(ROOT / "scripts/build-edition.sh"), *options, "--prepare-only"],
                                    cwd=self.base, capture_output=True, text=True)
            self.assertNotEqual(result.returncode, 0, options)

    def test_counters_do_not_abort_on_the_first_result(self):
        source = (ROOT / "scripts/test.sh").read_text()
        helpers = "\n".join(re.findall(r"^(?:pass|fail|warn)\(\).*$", source, re.M))
        script = "set -eu\nlog_info(){ :; }; log_error(){ :; }; log_warn(){ :; }; PASS=0; FAIL=0; WARN=0\n"
        result = subprocess.run(["bash", "-c", script + helpers +
            '\npass ok; fail expected; warn note; test "$PASS:$FAIL:$WARN" = "1:1:1"'], capture_output=True, text=True)
        self.assertEqual(result.returncode, 0, result.stderr)

class CliSecurityRegressionTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        compiler = shutil.which("cc") or shutil.which("gcc")
        if not compiler:
            raise unittest.SkipTest("C compiler unavailable")
        cls.tmp = tempfile.TemporaryDirectory(prefix="teranga-cli-test-")
        cls.base = Path(cls.tmp.name)
        cls.binary = cls.base / "teranga"
        subprocess.run([compiler, "-Wall", "-Wextra", "-Werror", "-D_FORTIFY_SOURCE=2", "-std=c11", "-O2", "-o", str(cls.binary),
                        str(ROOT / "tools/teranga-cli/src/main.c")], check=True)
        mock = cls.base / "bin"
        mock.mkdir()
        for name, body in {"ufw": 'printf "Status: %s\\n" "${TERANGA_TEST_UFW_STATE:-inactive}"', "aa-status": "exit 1",
                           "systemctl": "exit 3", "lsblk": 'printf "TYPE\\ndisk\\n"'}.items():
            path = mock / name
            path.write_text("#!/bin/sh\n" + body + "\n")
            path.chmod(0o755)
        cls.env = dict(os.environ, PATH=str(mock) + os.pathsep + os.environ["PATH"], LC_ALL="C")

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def test_inactive_firewall_is_not_reported_active(self):
        result = subprocess.run([str(self.binary), "security"], env=self.env, capture_output=True, text=True)
        self.assertIn("Firewall UFW INACTIF", result.stdout)
        self.assertNotIn("Firewall UFW actif", result.stdout)

    def test_active_firewall_is_reported_active(self):
        env = dict(self.env, TERANGA_TEST_UFW_STATE="active")
        result = subprocess.run([str(self.binary), "security"], env=env, capture_output=True, text=True)
        self.assertIn("Firewall UFW actif", result.stdout)
        self.assertNotIn("Firewall UFW INACTIF", result.stdout)

    def test_update_failure_does_not_claim_success(self):
        mock = self.base / "bin" / "apt-get"
        mock.write_text("#!/bin/sh\nexit 42\n")
        mock.chmod(0o755)
        result = subprocess.run([str(self.binary), "update"], env=self.env,
                                capture_output=True, text=True)
        self.assertEqual(result.returncode, 1)
        self.assertNotIn("mis à jour avec succès", result.stdout)

    def test_reboot_cancel_or_refusal_is_safe(self):
        result = subprocess.run([str(self.binary), "reboot"], input="N\n", env=self.env,
                                capture_output=True, text=True)
        self.assertEqual(result.returncode, 0 if os.geteuid() == 0 else 1)
        self.assertNotIn("Redémarrage en cours", result.stdout)

    def test_cli_build_and_version(self):
        result = subprocess.run([str(self.binary), "version"], check=True, capture_output=True, text=True)
        self.assertIn("0.1.1-alpha", result.stdout)

if __name__ == "__main__":
    unittest.main()
