import sys
from pathlib import Path


def detect_os_id():
    try:
        for line in Path("/etc/os-release").read_text(encoding="utf-8").splitlines():
            if line.startswith("ID="):
                return line.partition("=")[2].strip().strip('"').strip("'")
    except OSError:
        return ""
    return ""


if detect_os_id() == "fedora":
    print(
        "Обнаружена Fedora. Этот Builder предназначен только для Arch Linux "
        "и использует Pacman/AUR. Запустите Fedora Edition: "
        "python3 FedoraEdition/builder.py",
        file=sys.stderr,
    )
    raise SystemExit(2)


from logger import Logger
from options import UserInterface


def main():
    try:
        UserInterface.start()
    except Exception:
        Logger.exception("Установка прервана непредвиденной ошибкой")
        Logger.summary()
        sys.exit(1)

    Logger.summary()


if __name__ == "__main__":
    main()
