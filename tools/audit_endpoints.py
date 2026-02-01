import os
import re
import json
from collections import defaultdict


ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))


BACKEND_ROUTERS_DIR = os.path.join(ROOT, "backend", "app", "routers")
WEB_DIR = os.path.join(ROOT, "admin-panel", "src")
MOBILE_DIR = os.path.join(ROOT, "lib")


HTTP_METHODS = ("get", "post", "put", "patch", "delete", "options", "head")


def read_text(path: str) -> str:
    with open(path, "r", encoding="utf-8", errors="ignore") as f:
        return f.read()


def norm_path(p: str) -> str:
    # Normalize route patterns to improve matching.
    # - convert FastAPI {id} to {param}
    # - convert dart $id and ts ${id} to {param}
    # - remove duplicate slashes
    p = p.strip()
    # Apply the same high-level normalizations we do in the mobile ApiService
    p = p.replace("/pt-manager", "/pt_manager")
    p = p.replace("/front-desk", "/front_desk")
    p = p.replace("/back-office", "/back_office")
    if p.startswith("/nutritionist/"):
        p = "/nutrition/" + p[len("/nutritionist/") :]

    # Mirror mobile ApiService dash->underscore conversions for these API prefixes
    if p.startswith("/front_desk/") or p.startswith("/back_office/") or p.startswith("/nutrition/"):
        p = p.replace("-", "_")
    p = re.sub(r"\{[^}]+\}", "{param}", p)
    p = re.sub(r"\$\{[^}]+\}", "{param}", p)  # TS template
    p = re.sub(r"\$[A-Za-z_][A-Za-z0-9_]*", "{param}", p)  # Dart interpolation in strings
    p = re.sub(r"//+", "/", p)
    if not p.startswith("/"):
        p = "/" + p
    # strip trailing slash except root
    if len(p) > 1 and p.endswith("/"):
        p = p[:-1]
    return p


def walk_files(base: str, exts: tuple[str, ...]) -> list[str]:
    out = []
    for dirpath, _, filenames in os.walk(base):
        for fn in filenames:
            if fn.endswith(exts):
                out.append(os.path.join(dirpath, fn))
    return out


def extract_backend_routes() -> list[dict]:
    routes = []
    py_files = walk_files(BACKEND_ROUTERS_DIR, (".py",))

    prefix_re = re.compile(r"APIRouter\(\s*prefix\s*=\s*\"([^\"]+)\"")
    decorator_re = re.compile(r"@router\.(get|post|put|patch|delete|options|head)\(\s*\"([^\"]*)\"")

    for fp in py_files:
        text = read_text(fp)
        m = prefix_re.search(text)
        prefix = m.group(1) if m else ""
        prefix = norm_path(prefix) if prefix else ""

        for dm in decorator_re.finditer(text):
            method = dm.group(1).upper()
            path = dm.group(2)
            full = norm_path((prefix or "") + (path or ""))
            routes.append(
                {
                    "method": method,
                    "path": full,
                    "file": os.path.relpath(fp, ROOT).replace("\\", "/"),
                }
            )

    return routes


def extract_web_calls() -> list[dict]:
    calls = []
    ts_files = walk_files(WEB_DIR, (".ts", ".tsx"))
    # capture api.get('/path') and api.get(`/path/${id}`)
    call_re = re.compile(
        r"\bapi\.(get|post|put|patch|delete)\(\s*(?:'([^']+)'|\"([^\"]+)\"|`([^`]+)`)"
    )

    for fp in ts_files:
        text = read_text(fp)
        # Strip comments to avoid counting commented-out calls
        text = re.sub(r"/\*[\s\S]*?\*/", "", text)  # block comments
        text = re.sub(r"//.*", "", text)  # line comments
        for m in call_re.finditer(text):
            method = m.group(1).upper()
            raw = m.group(2) or m.group(3) or m.group(4) or ""
            # keep only the path portion (ignore baseURL etc)
            path = raw.strip()
            if not path.startswith("/"):
                continue
            calls.append(
                {
                    "method": method,
                    "path": norm_path(path),
                    "file": os.path.relpath(fp, ROOT).replace("\\", "/"),
                }
            )
    return calls


def extract_mobile_calls() -> list[dict]:
    calls = []
    dart_files = walk_files(MOBILE_DIR, (".dart",))
    # capture .get('/path') or ApiService().get('/path')
    call_re = re.compile(
        r"\b(?:_apiService|_api|ApiService\(\))\.(get|post|put|patch|delete)\(\s*'([^']+)'"
    )

    for fp in dart_files:
        text = read_text(fp)
        # Strip comments to avoid counting commented-out calls
        text = re.sub(r"/\*[\s\S]*?\*/", "", text)  # block comments
        text = re.sub(r"//.*", "", text)  # line comments
        for m in call_re.finditer(text):
            method = m.group(1).upper()
            path = m.group(2).strip()
            if not path.startswith("/"):
                continue
            calls.append(
                {
                    "method": method,
                    "path": norm_path(path),
                    "file": os.path.relpath(fp, ROOT).replace("\\", "/"),
                }
            )
    return calls


def index_routes(items: list[dict]) -> dict[tuple[str, str], list[dict]]:
    idx: dict[tuple[str, str], list[dict]] = defaultdict(list)
    for it in items:
        idx[(it["method"], it["path"])].append(it)
    return idx


def compare(backend: list[dict], web: list[dict], mobile: list[dict]) -> dict:
    backend_idx = index_routes(backend)

    def missing(calls: list[dict]) -> list[dict]:
        out = []
        for c in calls:
            key = (c["method"], c["path"])
            if key not in backend_idx:
                # Special case: export routes are concrete CSV endpoints.
                if c["method"] == "GET" and c["path"] == "/reports/export/{param}":
                    has_any = any(
                        k[0] == "GET" and k[1].startswith("/reports/export/") for k in backend_idx.keys()
                    )
                    if has_any:
                        continue
                out.append(c)
        return out

    missing_web = missing(web)
    missing_mobile = missing(mobile)

    # Group missing by path+method, show where used
    def summarize(missing_list: list[dict]) -> list[dict]:
        grouped: dict[tuple[str, str], set[str]] = defaultdict(set)
        for c in missing_list:
            grouped[(c["method"], c["path"])].add(c["file"])
        res = []
        for (method, path), files in sorted(grouped.items()):
            res.append({"method": method, "path": path, "files": sorted(files)})
        return res

    return {
        "counts": {
            "backend_routes": len(backend),
            "web_calls": len(web),
            "mobile_calls": len(mobile),
            "missing_web": len(summarize(missing_web)),
            "missing_mobile": len(summarize(missing_mobile)),
        },
        "missing": {
            "web": summarize(missing_web),
            "mobile": summarize(missing_mobile),
        },
    }


def main() -> None:
    backend = extract_backend_routes()
    web = extract_web_calls()
    mobile = extract_mobile_calls()
    result = compare(backend, web, mobile)

    out_json = os.path.join(ROOT, "API_ENDPOINT_AUDIT.json")
    with open(out_json, "w", encoding="utf-8") as f:
        json.dump(result, f, indent=2)

    print("Wrote", os.path.relpath(out_json, ROOT))
    print("Counts:", result["counts"])


if __name__ == "__main__":
    main()

