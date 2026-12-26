"""Each synthesis request of flow/ has a source that defines every rtl/ module its sources use.

CI has no PDK and runs none of these requests, so a missing file would show only when a
flow is run by hand. request-synth-par.json is left out: it names the sources of the
committed layout and changes with a new layout run (flow/README.md).
"""
import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
FLOW = ROOT / "flow"
PINNED = "request-synth-par.json"


def code(path):
    return re.sub(r"//[^\n]*|/\*.*?\*/", "", path.read_text(), flags=re.S)


def defined(path):
    return re.findall(r"^\s*module\s+(\w+)", code(path), re.M)


class FlowRequests(unittest.TestCase):
    def test_every_used_rtl_module_is_defined(self):
        modules = {name for path in (ROOT / "rtl").glob("*.v") for name in defined(path)}
        requests = [p for p in sorted(FLOW.glob("request-synth*.json")) if p.name != PINNED]
        self.assertTrue(requests)
        for request in requests:
            sources = [FLOW / s for s in json.loads(request.read_text())["sources"]]
            # a flow/ file may supply a module, as gate_latch_latrnq.v does for gate_latch
            supplied = {name for source in sources for name in defined(source)}
            for source in sources:
                text = code(source)
                for name in modules - supplied:
                    with self.subTest(request=request.name, source=source.name, module=name):
                        # an instantiation: the module's name, parameters or not, an instance name
                        self.assertNotRegex(text, rf"(?m)^\s*{name}\s*(#\s*\(|\w+\s*\()")


if __name__ == "__main__":
    unittest.main()
