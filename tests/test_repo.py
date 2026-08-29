"""Repo-level smoke tests: manifest equality, SKILL.md sanity, references."""

import re
import tomllib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANIFESTS = [
    ROOT / "marketplace.json",
    ROOT / ".claude-plugin" / "marketplace.json",
    ROOT / ".cursor-plugin" / "marketplace.json",
]


def _load(path):
    import json

    return json.loads(path.read_text(encoding="utf-8"))


def test_manifests_parse_and_match():
    docs = [_load(p) for p in MANIFESTS]
    names = [sorted(pl["name"] for pl in d["plugins"]) for d in docs]
    assert all(n == names[0] for n in names), f"manifest plugin lists differ: {names}"
    # The marketplace ships exactly two skills: deploy-agent + dispatch
    # (dispatch is deliberately standalone; decision 2026-08).
    assert names[0] == ["deploy-agent", "dispatch"], (
        f"expected [deploy-agent, dispatch], got {names[0]}"
    )
    versions = [pl["version"] for d in docs for pl in d["plugins"]]
    assert set(versions) == {"0.1.0"}, versions


def test_manifest_version_matches_pyproject():
    pyproject = tomllib.loads((ROOT / "pyproject.toml").read_text(encoding="utf-8"))
    version = pyproject["project"]["version"]
    for p in MANIFESTS:
        for pl in _load(p)["plugins"]:
            assert pl["version"] == version


def _skill_dirs():
    return sorted(p for p in (ROOT / "skills").iterdir() if p.is_dir())


def test_skill_frontmatter_parses():
    for skill in _skill_dirs():
        text = (skill / "SKILL.md").read_text(encoding="utf-8")
        m = re.match(r"^---\n(.*?)\n---\n", text, re.DOTALL)
        assert m, f"{skill.name}/SKILL.md has no frontmatter"
        fm = m.group(1)
        for key in ("name", "license", "version", "description"):
            assert re.search(rf"^{key}:", fm, re.MULTILINE), (
                f"{skill.name}/SKILL.md frontmatter missing {key}"
            )
        assert re.search(r"^version: 0\.1\.0", fm, re.MULTILINE), (
            f"{skill.name}/SKILL.md version != 0.1.0"
        )


def test_skill_md_reference_paths_exist():
    for skill in _skill_dirs():
        text = (skill / "SKILL.md").read_text(encoding="utf-8")
        for ref in re.findall(r"`(references/[A-Za-z0-9_./-]+|scripts/[A-Za-z0-9_./-]+)`", text):
            target = skill / ref
            assert target.exists(), f"{skill.name}/SKILL.md references missing {ref}"
