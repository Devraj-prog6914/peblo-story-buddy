import json
import os
import urllib.parse
import urllib.request
import time

JSON_PATH = "assets/data/stories.json"
THUMBNAILS_DIR = "assets/thumbnails"

def download_thumbnail(story):
    story_id = story["id"]
    title = story["title"]
    safe_title = title.encode('ascii', 'ignore').decode('ascii')
    thumb_path = f"{THUMBNAILS_DIR}/{story_id}.jpg"
    
    encoded_title = urllib.parse.quote(f"Pixar 3D cartoon {title}")
    img_url = f"https://image.pollinations.ai/prompt/{encoded_title}?width=400&height=300&nologo=true"
    
    if not os.path.exists(thumb_path) or os.path.getsize(thumb_path) == 0:
        success = False
        attempts = 0
        while not success:
            attempts += 1
            try:
                print(f"Downloading {safe_title} (Attempt {attempts})...")
                req = urllib.request.Request(img_url, headers={'User-Agent': 'Mozilla/5.0'})
                with urllib.request.urlopen(req) as response, open(thumb_path, 'wb') as out_file:
                    out_file.write(response.read())
                success = True
                print(f"Successfully downloaded {safe_title}!")
            except Exception as e:
                print(f"Rate limited on {safe_title}. Waiting 5 seconds...")
                time.sleep(5) # Wait a solid 5 seconds for rate limits to reset
    
    return story_id

def process_stories():
    with open(JSON_PATH, "r", encoding="utf-8") as f:
        data = json.load(f)
        
    stories = data["stories"]
    
    print("Starting bulletproof thumbnail download...")
    for story in stories:
        download_thumbnail(story)
        time.sleep(1)
        
    print("ALL THUMBNAILS DOWNLOADED!")

if __name__ == "__main__":
    process_stories()
