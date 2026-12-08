import importlib.machinery
import importlib.util
import subprocess
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch


script = Path(__file__).resolve().parents[1] / "bin" / "tmux-open-path"
loader = importlib.machinery.SourceFileLoader("tmux_open_path", str(script))
module = importlib.util.module_from_spec(importlib.util.spec_from_loader(loader.name, loader))
loader.exec_module(module)


class OpenPathTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name).resolve()
        for name in ("a/notes.md", "b/notes.md", "a/hello world.pdf", "a/README",
                     "a/draft (old)/file.md", "a/notes.md.bak"):
            path = self.root / name
            path.parent.mkdir(parents=True, exist_ok=True)
            path.touch()

    def test_paths_from_text(self):
        cwd = self.root / "a"
        cases = {
            "Read [notes](notes.md:12:3).": ["notes.md"],
            "Open ./hello world.pdf please": ["hello world.pdf"],
            r"Open ./hello\ world.pdf": ["hello world.pdf"],
            'Open "hello world.pdf"': ["hello world.pdf"],
            "Open `draft (old)/file.md`": ["draft (old)/file.md"],
            "Read README and notes.md.bak": ["README", "notes.md.bak"],
            "Open ../b/notes.md": ["../b/notes.md"],
            f"Open {cwd}/hello world.pdf": ["hello world.pdf"],
            "Open ../b/": ["../b"],
            "Open https://example.com/notes.md ... : nonexistent.md": [],
        }
        for line, expected in cases.items():
            with self.subTest(line=line):
                self.assertEqual(list(module.line_paths(line, str(cwd))),
                                 [str((cwd / name).resolve()) for name in expected])

    def test_home_path(self):
        with patch.dict("os.environ", {"HOME": str(self.root)}):
            self.assertEqual(list(module.line_paths("~/a/notes.md", str(self.root))),
                             [str(self.root / "a/notes.md")])

    def test_pane_order_and_deduplication(self):
        for zoomed in ("0", "1"):
            with self.subTest(zoomed=zoomed):
                panes = f"%1\t0\t{zoomed}\t{self.root}/a\n%2\t1\t{zoomed}\t{self.root}/b\n"
                captures = [panes, "notes.md\nnotes.md\n"]
                expected = [str(self.root / "b/notes.md")]
                if zoomed == "0":
                    captures.append("notes.md\nREADME\n")
                    expected.extend([str(self.root / "a/README"), str(self.root / "a/notes.md")])
                with patch.object(module, "tmux", side_effect=captures) as tmux:
                    self.assertEqual(module.visible_paths("@1"), expected)
                    self.assertEqual(tmux.call_args_list[1].args,
                                     ("capture-pane", "-pJ", "-t", "%2"))

    def test_open_and_picker(self):
        first, second = str(self.root / "a/notes.md"), str(self.root / "b/notes.md")
        with patch.object(module.sys, "argv", [str(script), "@1", "client"]):
            with patch.object(module, "visible_paths", return_value=[first]):
                with patch.object(module.subprocess, "run") as run:
                    module.main()
                    run.assert_called_once_with(["/usr/bin/open", first], check=True)
            with patch.object(module, "visible_paths", return_value=[first, second]):
                with patch.object(module.subprocess, "run", side_effect=[
                    subprocess.CompletedProcess([], 0, stdout=second + "\n"),
                    subprocess.CompletedProcess([], 0),
                ]) as run:
                    module.main()
                    self.assertEqual(run.call_args_list[0].kwargs["input"], first + "\n" + second)
                    run.assert_called_with(["/usr/bin/open", second], check=True)
                with patch.object(module.subprocess, "run", return_value=subprocess.CompletedProcess([], 130)) as run:
                    module.main()
                    self.assertEqual(run.call_count, 1)
            with patch.object(module, "visible_paths", return_value=[]):
                with patch.object(module, "tmux") as tmux, patch.object(module.subprocess, "run") as run:
                    module.main()
                    tmux.assert_called_once_with("display-message", "-c", "client", "No local paths visible in this window")
                    run.assert_not_called()


if __name__ == "__main__":
    unittest.main()
