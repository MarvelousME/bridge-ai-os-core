
# run_server.py - simple static server for the demo site
import http.server, socketserver, webbrowser, os
PORT = 8000
DIRECTORY = os.path.dirname(__file__)

class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=DIRECTORY, **kwargs)

if __name__ == '__main__':
    print("Serving HTTP on port", PORT)
    with socketserver.TCPServer(('', PORT), Handler) as httpd:
        print(f"Open http://localhost:{PORT}/bridge-os-home.html")
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("Server stopped")
