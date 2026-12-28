"""Zero-dependency offline verifier for Folded Depot (#14979) when Godot is not installed."""
from pathlib import Path

def shoot(switch_tick: int, budget: int, walls: set, aim=(1, 0)):
    x, y = 0, 1
    dx, dy = aim
    ch_b = False
    portal = -1
    for tick in range(1, budget + 1):
        if tick == switch_tick:
            ch_b = True
        x += dx
        y += dy
        if (x, y) in walls:
            return ["wall", tick, portal]
        if (x, y) == (2, 1):
            portal = int(ch_b)
            if ch_b:
                x, y, dx, dy = 3, 4, 1, 0
            else:
                x, y, dx, dy = 5, 0, 0, 1
            if (x, y) in walls:
                return ["blocked_exit", tick, portal]
        if (x, y) == (5, 2):
            return ["north", tick, portal]
        if (x, y) == (7, 4):
            return ["south", tick, portal]
    return ["expired", budget, portal]

root = Path(__file__).resolve().parent.parent
required = [
    "README.md", "LICENSE", "brief/README.md", "brief/AGENT_PLAYTEST.md",
    "brief/DESIGN_LOG.md", "brief/SOURCES_AND_LICENSES.md",
    "starter/project.godot", "starter/scenes/Main.tscn", "starter/scripts/sim_core.gd",
    "reference/project.godot", "reference/scenes/Main.tscn", "reference/scripts/sim_core.gd",
    "reference/scripts/main.gd", "reference/tests/run.gd",
]
for rel in required:
    assert (root / rel).is_file(), f"Missing {rel}"

base = {(3, 1)}
assert shoot(2, 6, base) == ["south", 6, 1]
assert shoot(3, 6, base) == ["north", 4, 0]
assert shoot(2, 5, base) == ["expired", 5, 1]
assert shoot(3, 6, base | {(5, 1)}) == ["wall", 3, 0]
assert shoot(1, 6, base | {(3, 4)}) == ["blocked_exit", 2, 1]
assert shoot(2, 6, base | {(1, 1)}) == ["wall", 1, -1]
assert shoot(0, 6, base, (0, 1)) == ["expired", 6, -1]
for t in range(1, 13):
    for b in range(1, 13):
        r = shoot(t, b, base)
        first = 6 if t <= 2 else 4
        dest = "south" if t <= 2 else "north"
        assert r[0] == (dest if b >= first else "expired") and r[1] == min(first, b)

print("OFFLINE VERIFIER PASSED: 14/14 required files + 7/7 routing cases + 144/144 (tick, budget) combinations")

# Package integrity is checked separately from the simulation reference cases.
import json
import hashlib
if not __debug__:
    raise SystemExit("Run without -O to enable assertions")
assets = root / "reference/assets"
models = json.loads((assets / "models.json").read_text())
sources = json.loads((assets / "credits.json").read_text())
expected = {item for source in sources for item in source["items"]}
assert all(source["license"] == "CC0-1.0" for source in sources)
sounds = {p.stem for p in assets.glob("*.ogg")}
assert expected == set(models) | sounds and len(sounds) == 5
for name, model in models.items():
    assert model["p"] and len(model["p"]) % 3 == 0
    assert model["f"] and len(model["f"]) % 4 == 0
    for i, val in enumerate(model["f"]):
        assert 0 <= val < (len(model["c"]) if i%4 == 3 else len(model["p"])//3), name
manifest = json.loads((root / "tests/files.json").read_text())
for rel, digest in manifest.items():
    assert hashlib.sha256((root / rel).read_bytes()).hexdigest() == digest, rel
print(f"ASSETS PASSED: {len(models)} meshes, {len(sounds)} clips, {len(manifest)} verified files")
