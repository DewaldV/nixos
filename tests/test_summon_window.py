"""Exercise the Sway window picker without a compositor or a display."""

import json
import os
from pathlib import Path
import subprocess
from tempfile import TemporaryDirectory
import unittest


SCRIPT = Path(__file__).resolve().parents[1] / "profiles/sway/summon-window.sh"


class SummonWindowTests(unittest.TestCase):
    def setUp(self):
        directory = TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.path = Path(directory.name)
        self.workspace = {"type": "workspace", "name": "1:web", "nodes": []}
        self.tree = {"nodes": [{"type": "output", "nodes": [self.workspace]}]}
        self.menu = self.path / "menu"
        self.command = self.path / "command"

    def summon(self, selection):
        # Shell functions intercept IPC and the picker. Run the real jq filters.
        script = """
            swaymsg() {
                case "$*" in
                    "-r -t get_tree") cat tree ;;
                    *) echo "$*" >> command ;;
                esac
            }
            fuzzel() {
                cat > menu
                [[ " $* " == *" --index "* && -n "$SELECTION" ]] || return 1
                echo "$SELECTION"
            }
            source "$1"
        """
        (self.path / "tree").write_text(json.dumps(self.tree))
        subprocess.run(
            ["bash", "-euo", "pipefail", "-c", script, "test", SCRIPT],
            cwd=self.path,
            env={**os.environ, "SELECTION": selection},
            check=True,
        )

    def test_hidden_window_and_duplicate_titles(self):
        window = {"shell": "xdg_shell", "app_id": "foot", "name": "Terminal"}
        self.workspace["nodes"] = [
            {"shell": "xdg_shell", "id": 7, "app_id": "wow.exe", "fullscreen_mode": 1},
            {"nodes": [dict(window, id=8), dict(window, id=9, visible=False)]},
        ]
        self.summon("2")
        self.assertEqual(self.menu.read_text().splitlines()[2], "[1:web] foot — Terminal")
        self.assertEqual(
            self.command.read_text().strip(),
            "-q [con_id=9] move --no-auto-back-and-forth container to workspace current, focus",
        )

    def test_floating_xwayland_window_and_multiline_title(self):
        self.workspace["floating_nodes"] = [
            {
                "shell": "xwayland",
                "id": 11,
                "window_properties": {"class": "Chat"},
                "name": "hello\nworld; exit",
            }
        ]
        self.summon("0")
        self.assertEqual(self.menu.read_text(), "[1:web] Chat — hello world; exit\n")
        self.assertIn("[con_id=11]", self.command.read_text())

    def test_cancel_and_invalid_selections(self):
        self.workspace["nodes"] = [{"shell": "xdg_shell", "id": 7}]
        for selection in ("", "-1", "99", "0] kill"):
            with self.subTest(selection=selection):
                self.summon(selection)
                self.assertFalse(self.command.exists())

    def test_skip_hidden_scratchpad(self):
        self.workspace.update(name="__i3_scratch", nodes=[{"shell": "xdg_shell", "id": 8}])
        self.summon("0")
        self.assertFalse(self.menu.exists())
        self.assertFalse(self.command.exists())
