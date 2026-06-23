import requests

def download_file(url, path):
    headers = {'User-Agent': 'Mozilla/5.0'}
    r = requests.get(url, headers=headers)
    if r.status_code == 200:
        with open(path, 'wb') as f:
            f.write(r.content)
        print(f"Downloaded {path}")
    else:
        print(f"Failed to download {path}, status {r.status_code}")

# Cheering sound
download_file('https://actions.google.com/sounds/v1/crowds/kids_cheering.ogg', 'assets/audio/kids_cheering.ogg')

# Dancing kid GIF
download_file('https://media.giphy.com/media/l41YkxvU8c7J7Bba0/giphy.gif', 'assets/images/dancing_kid.gif')
