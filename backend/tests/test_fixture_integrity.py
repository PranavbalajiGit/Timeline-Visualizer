import importlib.util
import json
from pathlib import Path
from types import ModuleType

import pytest

REPO_ROOT = Path(__file__).resolve().parents[2]
FIXTURES_DIR = REPO_ROOT / "fixtures"
INTENTIONAL_INVALID_JSON = "invalid_json.json"


def _load_generator_module() -> ModuleType:
    script_path = REPO_ROOT / "scripts" / "generate_large_fixture.py"
    spec = importlib.util.spec_from_file_location("generate_large_fixture", script_path)
    assert spec is not None and spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


@pytest.mark.parametrize(
    "fixture_path",
    [p for p in sorted(FIXTURES_DIR.rglob("*.json")) if p.name != INTENTIONAL_INVALID_JSON],
    ids=lambda p: str(p.relative_to(FIXTURES_DIR)),
)
def test_valid_fixture_files_parse_as_json(fixture_path: Path) -> None:
    data = json.loads(fixture_path.read_text(encoding="utf-8"))
    assert isinstance(data, dict)


def test_intentional_invalid_json_fixture_fails_to_parse() -> None:
    raw = (FIXTURES_DIR / "synthetic" / INTENTIONAL_INVALID_JSON).read_text(encoding="utf-8")
    with pytest.raises(json.JSONDecodeError):
        json.loads(raw)


def test_large_fixture_generator_produces_requested_count() -> None:
    module = _load_generator_module()
    payload = module.build_payload(250)
    serialized = json.dumps(payload)

    decoded = json.loads(serialized)
    assert len(decoded["locations"]) == 250
    assert all(item["synthetic"] is True for item in decoded["locations"])
