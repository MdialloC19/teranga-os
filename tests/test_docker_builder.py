# SPDX-License-Identifier: GPL-3.0-or-later
"""Exercise the Docker orchestration without a daemon or network transfers."""
import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class DockerBuilderTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="teranga-docker-test-")
        self.addCleanup(self.tmp.cleanup)
        self.base = Path(self.tmp.name)
        self.log = self.base / "calls.jsonl"
        docker = self.base / "docker"
        docker.write_text('''#!/usr/bin/env python3
import json, os, sys
with open(os.environ["TERANGA_TEST_DOCKER_LOG"], "a") as log:
    log.write(json.dumps(sys.argv[1:]) + "\\n")
args = sys.argv[1:]
if args == ["info"]:
    sys.exit(int(os.environ.get("TERANGA_TEST_DAEMON_EXIT", "0")))
if args[:2] == ["image", "inspect"]:
    sys.exit(int(os.environ.get("TERANGA_TEST_IMAGE_MISSING", "0")))
if args[0] == "build":
    sys.exit(int(os.environ.get("TERANGA_TEST_BUILD_EXIT", "0")))
if args[0] == "run":
    sys.exit(int(os.environ.get("TERANGA_TEST_RUN_EXIT", "0")))
''')
        docker.chmod(0o755)
        self.env = dict(os.environ, PATH=str(self.base) + os.pathsep + os.environ["PATH"],
                        TERANGA_TEST_DOCKER_LOG=str(self.log))

    def run_builder(self, *args, **env):
        return subprocess.run(["bash", str(ROOT / "scripts/build-in-docker.sh"), *args],
                              cwd=self.base, env=dict(self.env, **env),
                              capture_output=True, text=True)

    def calls(self):
        return [json.loads(line) for line in self.log.read_text().splitlines()] if self.log.exists() else []

    def test_existing_tools_and_persistent_cache_are_reused(self):
        result = self.run_builder("--edition", "leger", "--version", "0.1.1-alpha")
        self.assertEqual(result.returncode, 0, result.stderr)
        calls = self.calls()
        self.assertFalse(any(c[0] == "build" for c in calls))
        self.assertIn(["volume", "create", "terangaos-build-bookworm-amd64"], calls)
        run = next(c for c in calls if c[0] == "run")
        self.assertIn(f"type=bind,src={ROOT},dst=/work,readonly", run)
        self.assertIn(f"type=bind,src={ROOT}/build,dst=/output", run)
        self.assertIn("type=volume,src=terangaos-build-bookworm-amd64,dst=/var/tmp/teranga-build", run)
        self.assertEqual(run[run.index("--platform") + 1], "linux/amd64")
        self.assertEqual(run[run.index("--edition") + 1], "leger")
        self.assertEqual(run[run.index("--output-dir") + 1], "/output/output")
        self.assertFalse(any(c[:2] == ["volume", "rm"] for c in calls))

    def test_first_build_sends_only_tool_definition_as_context(self):
        result = self.run_builder(TERANGA_TEST_IMAGE_MISSING="1")
        self.assertEqual(result.returncode, 0, result.stderr)
        build = next(c for c in self.calls() if c[0] == "build")
        self.assertEqual(build[-1], str(ROOT / "build-env"))
        self.assertIn("--pull", build)
        self.assertNotIn("--no-cache", build)

    def test_explicit_refresh_updates_tool_image(self):
        result = self.run_builder("--refresh-builder")
        self.assertEqual(result.returncode, 0, result.stderr)
        build = next(c for c in self.calls() if c[0] == "build")
        self.assertIn("--pull", build)
        self.assertIn("--no-cache", build)

    def test_stopped_daemon_does_not_start_a_build(self):
        result = self.run_builder(TERANGA_TEST_DAEMON_EXIT="1")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Docker is unavailable", result.stderr)
        self.assertEqual(self.calls(), [["info"]])

    def test_invalid_options_do_not_contact_docker(self):
        for args in (("--edition", "rpi"), ("--edition",), ("--version", "bad version"), ("--unknown",)):
            with self.subTest(args=args):
                result = self.run_builder(*args)
                self.assertNotEqual(result.returncode, 0)
        self.assertEqual(self.calls(), [])

    def test_tool_download_failure_prevents_container_start(self):
        result = self.run_builder(TERANGA_TEST_IMAGE_MISSING="1", TERANGA_TEST_BUILD_EXIT="41")
        self.assertEqual(result.returncode, 41)
        self.assertFalse(any(c[0] in ("volume", "run") for c in self.calls()))

    def test_iso_build_failure_is_returned_to_the_caller(self):
        result = self.run_builder(TERANGA_TEST_RUN_EXIT="37")
        self.assertEqual(result.returncode, 37)


if __name__ == "__main__":
    unittest.main()
