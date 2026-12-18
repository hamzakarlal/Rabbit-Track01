from functools import partial
import argparse
import hashlib
import shutil
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path


class PreviewHandler(SimpleHTTPRequestHandler):
    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--port", type=int, default=8082)
    port = parser.parse_args().port
    build = Path(__file__).resolve().parent.parent / "build" / "web"
    if not (build / "main.dart.js").is_file():
        raise SystemExit("Build the Flutter web app first.")
    version = hashlib.sha256((build / "main.dart.js").read_bytes()).hexdigest()[:12]
    main_name = f"main-{version}.dart.js"
    bootstrap_name = f"bootstrap-{version}.js"
    page_name = f"preview-{version}.html"
    shutil.copyfile(build / "main.dart.js", build / main_name)
    bootstrap = (build / "flutter_bootstrap.js").read_text(encoding="utf-8")
    bootstrap = bootstrap.replace('"mainJsPath":"main.dart.js"', f'"mainJsPath":"{main_name}"')
    bootstrap = bootstrap.rsplit("\n_flutter.loader.load(", 1)[0] + "\n_flutter.loader.load();\n"
    (build / bootstrap_name).write_text(bootstrap, encoding="utf-8")
    page = (build / "index.html").read_text(encoding="utf-8")
    (build / page_name).write_text(page.replace("flutter_bootstrap.js", bootstrap_name), encoding="utf-8")
    handler = partial(PreviewHandler, directory=str(build))
    print(f"Rabbit Track preview at http://127.0.0.1:{port}/{page_name}", flush=True)
    ThreadingHTTPServer(("127.0.0.1", port), handler).serve_forever()
