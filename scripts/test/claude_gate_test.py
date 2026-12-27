"""Tests for scripts/claude-gate: each command goes through the hook, then runs in a
throwaway repo with a fake Makefile and its own HOME and state directory.

Usage: python3 scripts/test/claude_gate_test.py   (CLAUDE_GATE=FILE tests another version)
"""

import json
import os
import subprocess
import tempfile
import unittest

GATE = os.path.abspath(
    os.environ.get("CLAUDE_GATE") or os.path.join(os.path.dirname(__file__), "..", "claude-gate")
)
MAKEFILE = """ready:
\t@test ! -e red
\t@if [ -e edits ]; then echo changed > file; fi
ready-build ready-test:
\t@true
"""
# stands in for mise: runs what follows `--`
MISE = '#!/bin/sh\nwhile [ "$1" != "--" ]; do shift; done\nshift\nexec "$@"\n'


class ClaudeGateTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = os.path.realpath(tmp.name)
        self.repo = os.path.join(self.root, "repo")
        self.state = os.path.join(self.root, "state")
        os.makedirs(os.path.join(self.root, ".scripts"))
        os.makedirs(os.path.join(self.root, "bin"))
        os.symlink(GATE, os.path.join(self.root, ".scripts", "claude-gate"))
        self.write("../bin/mise", MISE)
        os.chmod(os.path.join(self.root, "bin", "mise"), 0o755)
        self.env = dict(
            os.environ,
            HOME=self.root,
            CLAUDE_GATE_STATE=self.state,
            PATH=os.path.join(self.root, "bin") + os.pathsep + os.environ["PATH"],
        )
        self.write("Makefile", MAKEFILE)
        self.write("sub/Makefile", "ready:\n\t@true\n")
        self.write("file", "start\n")
        self.write(".gitignore", "red\nedits\nLOG\n*.sh\n")
        self.sh("git init -q -b main . && git add -A && git -c user.name=t -c user.email=t@t commit -qm t")
        self.tree = self.sh("git rev-parse 'HEAD^{tree}'").stdout.strip()

    def write(self, path, text):
        path = os.path.join(self.repo, path)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write(text)

    def sh(self, command):
        return subprocess.run(
            ["bash", "-c", command], cwd=self.repo, env=self.env, capture_output=True, text=True
        )

    def hook(self, command):
        """The hook's decision and the command it lets run."""
        data = {
            "tool_name": "Bash",
            "hook_event_name": "PreToolUse",
            "cwd": self.repo,
            "tool_input": {"command": command},
        }
        out = subprocess.run(
            [GATE], input=json.dumps(data), env=self.env, capture_output=True, text=True, check=True
        ).stdout
        spec = json.loads(out)["hookSpecificOutput"] if out.strip() else {}
        return spec.get("permissionDecision"), spec.get("updatedInput", {}).get("command", command)

    def recorded(self, command):
        """Trees recorded after COMMAND ran through the hook, from an empty state."""
        subprocess.run(["rm", "-rf", self.state], check=True)
        decision, rewritten = self.hook(command)
        self.assertIsNone(decision, command)
        self.sh(rewritten)
        trees = os.path.join(self.state, "trees")
        return os.listdir(trees) if os.path.isdir(trees) else []

    FULL = ("make ready", "mise exec -- make ready", "mise x ruby@4 -- make ready")
    SHAPES = (
        "{}",
        "{} > LOG 2>&1 && tail LOG",
        "{} 2>&1 | tail -1",
        "{}; true",
        "cd . && {}",
        'eval "$(echo true)" && {}',
        "until [ -e Makefile ]; do sleep 1; done; {}",
        "{} > LOG 2>&1 & wait",
    )

    def test_green_full_run_records_the_tree(self):
        for run in self.FULL:
            for shape in self.SHAPES:
                with self.subTest(command=shape.format(run)):
                    self.assertEqual(self.recorded(shape.format(run)), [self.tree])

    def test_red_full_run_records_nothing(self):
        self.write("red", "")
        for run in self.FULL:
            for shape in self.SHAPES:
                with self.subTest(command=shape.format(run)):
                    self.assertEqual(self.recorded(shape.format(run)), [])

    def test_wrapping_keeps_the_exit_code(self):
        self.write("red", "")
        for run in self.FULL:
            with self.subTest(command=run):
                self.assertNotEqual(self.sh(self.hook(run)[1]).returncode, 0)

    def test_other_targets_record_nothing(self):
        for command in (
            "make ready-build",
            "make ready-test > LOG",
            "make ready-build ready-test",
            "mise exec -- make ready-build",
            "mise exec -C sub -- make ready",
            "mise exec --cd=sub -- make ready",
            "mise exec -- echo -- make ready",
        ):
            with self.subTest(command=command):
                self.assertEqual(self.recorded(command), [])

    def test_push_needs_the_tested_tree(self):
        for run in self.FULL:
            with self.subTest(command=run):
                self.recorded(run)
                self.assertIsNone(self.hook("git push")[0])
                self.write("file", "dirty\n")
                self.recorded(run)
                self.assertEqual(self.hook("git push")[0], "deny")
                self.write("file", "start\n")

    def test_same_size_edit_right_after_staging_is_seen(self):
        for i in range(5):
            self.write("file", f"text{i}\n")
            self.sh("git add -A")
            before = self.recorded("make ready")
            self.write("file", f"edit{i}\n")
            self.assertNotEqual(self.recorded("make ready"), before)

    def test_tree_changed_during_the_run_cannot_be_pushed(self):
        self.write("edits", "")
        for run in self.FULL:
            with self.subTest(command=run):
                self.write("file", "start\n")
                self.recorded(run)
                self.sh("git add -A && git -c user.name=t -c user.email=t@t commit -qm changed")
                self.assertEqual(self.hook("git push")[0], "deny")
                self.sh("git reset -q --hard HEAD^")

    def test_script_file_with_a_full_run_is_refused(self):
        for run in self.FULL:
            self.write("run.sh", f"#!/bin/bash\ncd . && {run} > LOG\n")
            for call in ("bash run.sh", "./run.sh", "source run.sh", "cd . && sh run.sh"):
                with self.subTest(command=call, script=run):
                    self.assertEqual(self.hook(call)[0], "deny")

    def test_script_file_without_a_full_run_passes(self):
        self.write("run.sh", "#!/bin/bash\n# make ready\nmise exec -- make ready-build\n")
        self.assertIsNone(self.hook("bash run.sh")[0])


if __name__ == "__main__":
    unittest.main()
