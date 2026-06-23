import urllib.request
import json
import ssl

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

url = "https://api.elevenlabs.io/v1/text-to-speech/EXAVITQu4vr4xnSDxMaL/with-timestamps"
data = json.dumps({
    "text": "Once upon a time a little rabbit lived in a forest.",
    "model_id": "eleven_monolingual_v1"
}).encode("utf-8")

req = urllib.request.Request(url, data=data, headers={
    "xi-api-key": "sk_11cd0b54f0991670d4a16ccf2b6a368de0fc9a8eae8a61df",
    "Content-Type": "application/json"
})

try:
    response = urllib.request.urlopen(req, context=ctx)
    print("Success:", response.status)
except urllib.error.HTTPError as e:
    print("HTTP Error:", e.code, e.read().decode())
except Exception as e:
    print("Error:", e)
