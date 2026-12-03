#!/usr/bin/env python3
"""Confere os arquivos do pacote Humanizar sem dependências externas."""

from __future__ import annotations

import json
import re
from pathlib import Path


ROOT = Path(__file__).resolve().parent.parent


def read_package_file(path: Path) -> str:
    try:
        return path.read_text(encoding="utf-8")
    except OSError as error:
        raise SystemExit(f"Não foi possível ler {path.relative_to(ROOT)}: {error}")


SKILL_PATH = ROOT / "SKILL.md"
SKILL = read_package_file(SKILL_PATH)
README = read_package_file(ROOT / "README.md")
try:
    PLUGIN = json.loads(read_package_file(ROOT / ".claude-plugin" / "plugin.json"))
except json.JSONDecodeError as error:
    raise SystemExit(f"Corrija o JSON em .claude-plugin/plugin.json: {error}")


def require_match(match: re.Match[str] | None, message: str) -> re.Match[str]:
    if match is None:
        raise SystemExit(message)
    return match


yaml_metadata = require_match(
    re.match(r"\A---\n(.*?)\n---\n", SKILL, re.DOTALL),
    "O SKILL.md precisa começar com metadados YAML",
).group(1)

for unsupported_field in ("version:", "compatibility:", "allowed-tools:"):
    if re.search(rf"(?m)^{re.escape(unsupported_field)}", yaml_metadata):
        raise SystemExit(f"Remova o campo YAML não suportado: {unsupported_field[:-1]}")

skill_version = require_match(
    re.search(r'(?m)^\s+version:\s*["\']?([0-9]+\.[0-9]+\.[0-9]+)["\']?\s*$', yaml_metadata),
    "Acrescente metadata.version ao SKILL.md como uma versão de três partes",
).group(1)
readme_version = require_match(
    re.search(r"(?m)^- \*\*([0-9]+\.[0-9]+\.[0-9]+)\*\*", README),
    "Acrescente uma entrada de versão ao README.md",
).group(1)

package_versions = {skill_version, readme_version, str(PLUGIN.get("version", ""))}
if len(package_versions) != 1:
    raise SystemExit(
        f"Use uma única versão do pacote em todos os arquivos: {sorted(package_versions)}"
    )

skill_files = {path.relative_to(ROOT) for path in ROOT.rglob("SKILL.md")}
if SKILL_PATH.is_symlink() or skill_files != {Path("SKILL.md")}:
    raise SystemExit("Mantenha um único SKILL.md comum na raiz do repositório")
if PLUGIN.get("skills") != ["./"]:
    raise SystemExit("Aponte o carregador de skills do plugin do Claude para a raiz do repositório")

pattern_numbers = [
    int(number)
    for number in re.findall(r"(?m)^### ([0-9]+)\. ", SKILL)
]
pattern_count = len(pattern_numbers)
if pattern_count == 0 or pattern_numbers != list(range(1, pattern_count + 1)):
    raise SystemExit(f"Numere os padrões do SKILL.md a partir de 1, sem buracos: {pattern_numbers}")

readme_numbers = [
    int(number) for number in re.findall(r"(?m)^\| ([0-9]+) \|", README)
]
if sorted(readme_numbers) != pattern_numbers:
    raise SystemExit(
        f"Liste os padrões de 1 a {pattern_count}, uma vez cada, nas tabelas do README: {sorted(readme_numbers)}"
    )
if f"## Os {pattern_count} padrões" not in README:
    raise SystemExit(f"Dê à seção de padrões do README o título 'Os {pattern_count} padrões'")

if len(SKILL.splitlines()) > 400:
    raise SystemExit("Mantenha o SKILL.md com 400 linhas ou menos")

print(f"Pacote Humanizar v{skill_version} é válido")
