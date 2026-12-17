"""Fail if the built deck references a missing or remote asset."""

import pathlib
import re
import sys
from html.parser import HTMLParser


class RefCollector(HTMLParser):
    def __init__(self):
        super().__init__()
        self.refs = []

    def handle_starttag(self, tag, attrs):
        for name, value in attrs:
            if name in ("src", "href") and value:
                self.refs.append((tag, value))


def is_local(ref):
    return not (ref.startswith("#") or ref.startswith("data:") or ref.startswith("mailto:"))


def main(site):
    root = pathlib.Path(site)
    errors = []

    parser = RefCollector()
    parser.feed((root / "index.html").read_text())
    for tag, ref in parser.refs:
        if re.match(r"^https?://", ref):
            # Plain links in slide text are fine; loaded resources are not.
            if tag in ("script", "link", "img"):
                errors.append(f"index.html: remote {tag} {ref}")
            continue
        if is_local(ref) and not (root / ref.split("#")[0]).exists():
            errors.append(f"index.html: missing {ref}")

    for css in sorted((root / "css").glob("*.css")):
        for ref in re.findall(r"url\(\s*['\"]?([^'\")]+)", css.read_text()):
            if re.match(r"^https?://", ref):
                errors.append(f"{css.name}: remote url({ref})")
            elif is_local(ref) and not (css.parent / ref).resolve().exists():
                errors.append(f"{css.name}: missing url({ref})")

    for err in errors:
        print(err, file=sys.stderr)
    if errors:
        sys.exit(1)


if __name__ == "__main__":
    main(sys.argv[1])
