import requests

def download_file(url, path):
    headers = {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
    }
    r = requests.get(url, headers=headers)
    if r.status_code == 200:
        with open(path, 'wb') as f:
            f.write(r.content)
        print(f"Downloaded {path}")
    else:
        print(f"Failed to download {path}, status {r.status_code}")

# Cheering sound
download_file('https://www.myinstants.com/media/sounds/kids-cheering.mp3', 'assets/audio/kids_cheering.mp3')
