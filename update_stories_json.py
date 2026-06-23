import json
import urllib.parse

file_path = "assets/data/stories.json"
with open(file_path, "r", encoding="utf-8") as f:
    data = json.load(f)

for story in data["stories"]:
    title = story["title"]
    encoded_title = urllib.parse.quote(f"Pixar 3D cartoon {title}")
    img_url = f"https://image.pollinations.ai/prompt/{encoded_title}?width=400&height=300&nologo=true"
    
    # Update frames with unique pollinations image
    for frame in story["frames"]:
        frame["image"] = img_url
        
    # Update quiz to be an array of 3 questions
    original_quiz = story.get("quiz", {})
    if isinstance(original_quiz, dict) and "question" in original_quiz:
        q1 = original_quiz
        
        q2 = {
            "question": f"Did you enjoy reading about {title}?",
            "options": ["Yes, it was fun!", "No", "Maybe"],
            "answer": "Yes, it was fun!"
        }
        
        q3 = {
            "question": "What should we learn from this story?",
            "options": ["To be kind and brave", "To be mean", "Nothing"],
            "answer": "To be kind and brave"
        }
        
        story["quiz"] = [q1, q2, q3]
    elif isinstance(original_quiz, list):
        # Already a list, do nothing or ensure it has 3
        pass

with open(file_path, "w", encoding="utf-8") as f:
    json.dump(data, f, ensure_ascii=False, indent=2)

print("stories.json updated with unique Pollinations AI images and multi-question quizzes!")
