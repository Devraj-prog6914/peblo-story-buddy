import json
import os
import urllib.parse
import urllib.request
import re
import concurrent.futures

JSON_PATH = "assets/data/stories.json"
THUMBNAILS_DIR = "assets/thumbnails"

if not os.path.exists(THUMBNAILS_DIR):
    os.makedirs(THUMBNAILS_DIR)

def split_into_sentences(text):
    # Split by ., !, ?, or Hindi Danda (।)
    # We use a regex that keeps the punctuation with the sentence
    sentences = re.split(r'(?<=[.!?।])\s+', text.strip())
    # Filter out empty strings
    return [s.strip() for s in sentences if s.strip()]

def download_thumbnail(story):
    story_id = story["id"]
    title = story["title"]
    safe_title = title.encode('ascii', 'ignore').decode('ascii')
    thumb_path = f"{THUMBNAILS_DIR}/{story_id}.jpg"
    
    encoded_title = urllib.parse.quote(f"Pixar 3D cartoon {title}")
    img_url = f"https://image.pollinations.ai/prompt/{encoded_title}?width=400&height=300&nologo=true"
    
    if not os.path.exists(thumb_path) or os.path.getsize(thumb_path) == 0:
        try:
            print(f"Downloading {safe_title}...")
            req = urllib.request.Request(img_url, headers={'User-Agent': 'Mozilla/5.0'})
            with urllib.request.urlopen(req) as response, open(thumb_path, 'wb') as out_file:
                out_file.write(response.read())
        except Exception as e:
            print(f"Failed to download {safe_title}: {e}")
    
    return story_id

import time

def process_stories():
    with open(JSON_PATH, "r", encoding="utf-8") as f:
        data = json.load(f)
        
    stories = data["stories"]
    
    print("Downloading thumbnails sequentially...")
    for story in stories:
        download_thumbnail(story)
        time.sleep(1)
        
    print("All thumbnails downloaded. Updating frames...")
    
    for story in stories:
        # Combine all existing frame text into one full text
        full_text = " ".join([f["text"] for f in story["frames"]])
        
        sentences = split_into_sentences(full_text)
        
        # If splitting failed or it's a very short text, ensure we have at least one sentence
        if not sentences:
            sentences = [full_text]
            
        new_frames = []
        for i, sentence in enumerate(sentences):
            if i == 0:
                # First frame uses local thumbnail
                new_frames.append({
                    "image": f"{THUMBNAILS_DIR}/{story['id']}.jpg",
                    "text": sentence
                })
            else:
                # Subsequent frames use Pollinations URL based on sentence + title context
                prompt_text = f"Pixar 3D cartoon style: {story['title']} - {sentence}"
                # Limit length of prompt
                if len(prompt_text) > 200:
                    prompt_text = prompt_text[:200]
                    
                encoded_prompt = urllib.parse.quote(prompt_text)
                img_url = f"https://image.pollinations.ai/prompt/{encoded_prompt}?width=600&height=400&nologo=true"
                
                new_frames.append({
                    "image": img_url,
                    "text": sentence
                })
                
        story["frames"] = new_frames
        
    with open(JSON_PATH, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        
    print("stories.json updated with dynamic frames and local thumbnails!")

if __name__ == "__main__":
    process_stories()
