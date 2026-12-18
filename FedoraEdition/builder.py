#!/usr/bin/env python3
"""Small interactive front-end for the Fedora Edition installer."""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

INSTALLER = Path(__file__).resolve().with_name("install.sh")
DOCTOR = Path(__file__).resolve().with_name("doctor.sh")
RESTORE = Path(__file__).resolve().with_name("restore-backups.sh")


def run_installer(*options: str) -> int:
    if not INSTALLER.is_file():
        print(f"Installer not found: {INSTALLER}", file=sys.stderr)
        return 2
    print("\nStarting Fedora Edition installer...\n")
    return subprocess.run(["bash", str(INSTALLER), *options], check=False).returncode


def main() -> int:
    if not INSTALLER.is_file():
        print(f"Installer not found: {INSTALLER}", file=sys.stderr)
        return 2

    while True:
        print(
            """
ZPROGER BSPWM — FEDORA EDITION
────────────────────────────────────
1. Full base install (packages + dotfiles + X11 session)
2. Install base packages only
3. Install dotfiles only
4. Install base + optional packages only
5. Preview full installation (dry-run)
6. Custom options (skip selected stages)
7. Run read-only diagnostics
8. Restore saved backups
0. Exit
"""
        )
        choice = input("Select an option: ").strip()

        if choice == "1":
            return run_installer()
        if choice == "2":
            return run_installer("--skip-dotfiles", "--skip-session")
        if choice == "3":
            return run_installer("--skip-packages", "--skip-session")
        if choice == "4":
            return run_installer("--extras", "--skip-dotfiles", "--skip-session")
        if choice == "5":
            return run_installer("--dry-run")
        if choice == "8":
            if not RESTORE.is_file():
                print(f"Restore script not found: {RESTORE}", file=sys.stderr)
                return 2
            return subprocess.run(["bash", str(RESTORE)], check=False).returncode
        if choice == "7":
            if not DOCTOR.is_file():
                print(f"Diagnostics script not found: {DOCTOR}", file=sys.stderr)
                return 2
            return subprocess.run(["bash", str(DOCTOR)], check=False).returncode
        if choice == "6":
            args: list[str] = []
            if input("Skip package installation? [y/N] ").strip().lower() == "y":
                args.append("--skip-packages")
            if input("Skip dotfiles? [y/N] ").strip().lower() == "y":
                args.append("--skip-dotfiles")
            if input("Skip X11 session entry? [y/N] ").strip().lower() == "y":
                args.append("--skip-session")
            if input("Install optional package groups? [y/N] ").strip().lower() == "y":
                args.append("--extras")
            if input("Dry-run only? [y/N] ").strip().lower() == "y":
                args.append("--dry-run")
            return run_installer(*args)
        if choice == "0":
            return 0
        print("Unknown option. Please choose 0–8.")


if __name__ == "__main__":
    raise SystemExit(main())
