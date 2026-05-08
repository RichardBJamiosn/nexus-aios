#!/usr/bin/env python3
"""
dual_consider.py — run a working project prompt through both Reeve (Claude) and Codex (OpenAI)
Uses existing auth for both — no separate API billing required.

Usage:
  python3 dual_consider.py <slug>               # get both responses
  python3 dual_consider.py <slug> --synthesize  # get both + auto-synthesize
  python3 dual_consider.py <slug> --only reeve  # one side only
  python3 dual_consider.py <slug> --only codex
"""

import argparse
import os
import subprocess
import sys
import tempfile
import threading
import time
from datetime import datetime
from pathlib import Path

WORKING_ROOT = Path.home() / "Me-Nexus" / "working"
CODEX_BIN = Path("/Applications/Codex.app/Contents/Resources/codex")

CODEX_SYSTEM = (
    "You are a helpful expert assistant participating in a dual-AI reasoning process. "
    "Answer the question thoroughly. Explicitly flag any uncertainty, gaps in your knowledge, "
    "or potential bias in your reasoning. Be direct and concrete."
)


def read_prompt(slug: str) -> str:
    prompt_file = WORKING_ROOT / slug / "prompt.md"
    if not prompt_file.exists():
        raise FileNotFoundError(f"No prompt.md at {prompt_file}")
    return prompt_file.read_text()


def call_reeve(prompt: str) -> tuple[str, float]:
    """Claude via claude -p (uses existing Claude Code OAuth)."""
    start = time.time()
    result = subprocess.run(
        ["claude", "-p", prompt],
        capture_output=True,
        text=True,
        timeout=240,
    )
    elapsed = time.time() - start
    if result.returncode != 0:
        raise RuntimeError(f"claude -p failed:\n{result.stderr.strip()}")
    return result.stdout.strip(), elapsed


def call_codex(prompt: str) -> tuple[str, float]:
    """Codex via codex exec (uses existing ChatGPT subscription)."""
    if not CODEX_BIN.exists():
        raise RuntimeError(f"Codex binary not found: {CODEX_BIN}")

    start = time.time()
    full_prompt = f"{CODEX_SYSTEM}\n\n{prompt}"

    with tempfile.NamedTemporaryFile(mode="w", suffix=".txt", delete=False) as tmp:
        tmp_path = tmp.name

    try:
        result = subprocess.run(
            [
                str(CODEX_BIN), "exec",
                "--skip-git-repo-check",
                "--ephemeral",
                "-s", "read-only",
                "-o", tmp_path,
                full_prompt,
            ],
            capture_output=True,
            text=True,
            timeout=300,
            cwd=str(WORKING_ROOT),
        )
        elapsed = time.time() - start

        if result.returncode != 0:
            raise RuntimeError(f"codex exec failed (rc={result.returncode}):\n{result.stderr.strip()[:500]}")

        content = Path(tmp_path).read_text().strip()
        if not content:
            content = result.stdout.strip() or "(no response captured)"
        return content, elapsed
    finally:
        try:
            os.unlink(tmp_path)
        except OSError:
            pass


def write_response(slug: str, filename: str, header: str, content: str, elapsed: float):
    ts = datetime.now().strftime("%Y-%m-%d %H:%M")
    out = WORKING_ROOT / slug / filename
    original = out.read_text() if out.exists() else ""

    marker = "## Response"
    if marker in original:
        pre = original[: original.index(marker) + len(marker)]
    else:
        pre = f"# {header}\n*Updated: {ts}*\n\n## Response"

    body = f"\n\n{content}\n\n## Elapsed\n{elapsed:.1f}s\n\n## Flags for synthesis\n"
    out.write_text(pre + body)
    print(f"  [{filename}] written ({elapsed:.1f}s)")


def update_meta(slug: str, status: str):
    meta = WORKING_ROOT / slug / ".meta"
    lines = meta.read_text().splitlines() if meta.exists() else []
    updated = [f"status={status}" if l.startswith("status=") else l for l in lines]
    if not any(l.startswith("status=") for l in lines):
        updated.append(f"status={status}")
    meta.write_text("\n".join(updated) + "\n")


def synthesize(slug: str, reeve_text: str, codex_text: str):
    """Third Claude pass: compare responses and produce a structured synthesis."""
    print("\n  [synthesis] generating...")
    synth_prompt = f"""You are a neutral synthesis engine. Two AI systems (Reeve/Claude and Codex/OpenAI) answered the same prompt independently. Compare their responses and produce a structured synthesis to reduce bias and improve the final answer.

=== REEVE (Claude) RESPONSE ===
{reeve_text}

=== CODEX (OpenAI) RESPONSE ===
{codex_text}

Produce a synthesis with exactly these sections:
## Where Reeve and Codex agreed
## Where they diverged
## Bias / gap analysis
(Which system may be overconfident? What context might each be missing? What does the divergence reveal about the question itself?)
## Final answer
(The best synthesized answer, incorporating what both got right)
## Action items"""

    result = subprocess.run(
        ["claude", "-p", synth_prompt],
        capture_output=True,
        text=True,
        timeout=300,
    )
    if result.returncode != 0:
        print(f"  [synthesis] failed: {result.stderr.strip()}")
        return

    ts = datetime.now().strftime("%Y-%m-%d %H:%M")
    synth_file = WORKING_ROOT / slug / "synthesis.md"
    original = synth_file.read_text() if synth_file.exists() else ""
    title_line = original.split("\n")[0].replace("# ", "").replace(" — Synthesis", "").strip() or slug

    synth_file.write_text(
        f"# {title_line} — Synthesis\n*Auto-generated: {ts} | Status: DRAFT*\n\n{result.stdout.strip()}\n"
    )
    print("  [synthesis] written → synthesis.md")


def main():
    parser = argparse.ArgumentParser(description="Dual Consideration Engine")
    parser.add_argument("slug", help="Project slug (folder under Me-Nexus/working/)")
    parser.add_argument("--synthesize", action="store_true", help="Auto-generate synthesis")
    parser.add_argument("--only", choices=["reeve", "codex"], help="Run only one side")
    args = parser.parse_args()

    slug = args.slug
    project_dir = WORKING_ROOT / slug
    if not project_dir.exists():
        print(f"Error: no working project at {project_dir}")
        print(f"Create it first: ~/Me-Nexus/scripts/new_project.sh {slug} \"<title>\"")
        sys.exit(1)

    print(f"\nDual Consideration — {slug}")
    print("=" * 50)

    prompt = read_prompt(slug)
    update_meta(slug, "running")

    reeve_content = codex_content = None
    errors = []

    if args.only == "codex":
        try:
            c, e = call_codex(prompt)
            write_response(slug, "codex.md", "Codex (OpenAI) Response", c, e)
            codex_content = c
        except Exception as ex:
            errors.append(f"[codex] {ex}")
    elif args.only == "reeve":
        try:
            c, e = call_reeve(prompt)
            write_response(slug, "reeve.md", "Reeve (Claude) Response", c, e)
            reeve_content = c
        except Exception as ex:
            errors.append(f"[reeve] {ex}")
    else:
        results = {}

        def run(name, fn, *a):
            try:
                results[name] = fn(*a)
            except Exception as ex:
                results[name] = ex

        print("Calling Reeve and Codex in parallel...")
        threads = [
            threading.Thread(target=run, args=("reeve", call_reeve, prompt)),
            threading.Thread(target=run, args=("codex", call_codex, prompt)),
        ]
        for t in threads:
            t.start()
        for t in threads:
            t.join()

        for name, res in results.items():
            if isinstance(res, Exception):
                errors.append(f"[{name}] {res}")
            else:
                content, elapsed = res
                if name == "reeve":
                    write_response(slug, "reeve.md", "Reeve (Claude) Response", content, elapsed)
                    reeve_content = content
                else:
                    write_response(slug, "codex.md", "Codex (OpenAI) Response", content, elapsed)
                    codex_content = content

    for err in errors:
        print(f"  ERROR: {err}")

    if args.synthesize and reeve_content and codex_content:
        synthesize(slug, reeve_content, codex_content)
        update_meta(slug, "synthesized")
    elif errors:
        update_meta(slug, "error")
    else:
        update_meta(slug, "responded")

    print(f"\nDone → {project_dir}/")


if __name__ == "__main__":
    main()
