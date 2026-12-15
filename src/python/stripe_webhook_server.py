from http.server import HTTPServer, BaseHTTPRequestHandler
import logging

class WebhookHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.send_header("Content-type", "text/plain")
        self.end_headers()
        self.wfile.write(b"M.O.N.D.A.Y. Sovereign Gateway ONLINE")
    
    def do_POST(self):
        content_length = int(self.headers.get('Content-Length', 0))
        post_data = self.rfile.read(content_length)
        self.send_response(200)
        self.send_header("Content-type", "application/json")
        self.end_headers()
        self.wfile.write(b'{"status": "received"}')

if __name__ == "__main__":
    server = HTTPServer(('localhost', 8000), WebhookHandler)
    logging.info("Stripe Webhook Server running on port 8000...")
    server.serve_forever()
