import json
import os
import random

# Mapping categories to the generated hero images
category_images = {
    "Adventure Stories": "assets/images/adventure_hero.png",
    "Animal Stories": "assets/images/animal_hero.png",
    "Bedtime Stories": "assets/images/bedtime_hero.png",
    "Fantasy Stories": "assets/images/fantasy_hero.png",
    "Funny Stories": "assets/images/funny_hero.png",
    "Indian Folk Tales": "assets/images/indian_hero.png",
    "Moral Stories": "assets/images/moral_hero.png",
    "Mystery Stories": "assets/images/mystery_hero.png"
}

# The rich descriptive fillers to reach ~130 words per story
intro_fillers = [
    "It was a brilliant morning in the magical world. The golden sun was shining brightly, casting a warm and cheerful glow over everything. Little birds chirped sweet melodies from the tall, swaying trees, welcoming a brand new day full of endless possibilities. The gentle breeze carried the fresh scent of blooming flowers across the valley.",
    "Once upon a time, in a land far away, a beautiful day was just beginning. Soft, fluffy clouds drifted lazily across the bright blue sky. A cool, refreshing wind whispered secrets through the leaves of the ancient, towering trees. Everywhere you looked, the world seemed peaceful, vibrant, and completely magical."
]

middle_fillers = [
    "As the journey continued, the path became winding and full of surprising sights. There were sparkling streams that danced over smooth stones and colorful butterflies fluttering in the warm air. Every step felt like a new discovery. Even when things seemed a little difficult, the excitement of the adventure kept spirits incredibly high.",
    "Hours passed, and the sun slowly began to move across the sky, painting it with shades of orange and pink. The scenery around them changed from dense woods to open, grassy meadows. Along the way, they noticed hidden wonders like tiny mushrooms glowing softly in the shade and curious little animals watching from afar."
]

climax_fillers = [
    "Suddenly, an unexpected twist occurred! The heart began to beat a little faster as a moment of true bravery and cleverness was needed. It was one of those rare, magical moments where anything felt possible. Taking a deep breath, our hero gathered all their courage to face what was right in front of them with a huge smile.",
    "Right at that very moment, a wonderful realization dawned. It wasn't just about completing the task, but about the joy of the journey itself. The air felt charged with excitement and a touch of magic. With newfound determination and a clever idea shining in their mind, they knew exactly what to do next to make things right."
]

conclusion_fillers = [
    "As the day finally came to a gentle close, a deep sense of happiness and peace settled over the land. The stars slowly started to twinkle in the dark velvet sky, one by one. It was a day that would be remembered forever, filled with great lessons, wonderful friendships, and a cozy feeling of being exactly where they belonged.",
    "And so, another incredible adventure wrapped up beautifully. The warm sunset gave way to a cool, comforting night, bringing a perfect end to the excitement. As everyone settled down to rest, they smiled, knowing that tomorrow would bring even more amazing stories to tell. Goodnight, sweet world, until the sun rises again."
]

# Read the existing categories_data from the old generate_json.py by importing it safely
with open('generate_json.py', 'r', encoding='utf-8') as f:
    content = f.read()

# We'll extract just the categories_data dict string and eval it
start_idx = content.find('categories_data = {')
end_idx = content.find('\nstories_json = []')
dict_str = content[start_idx:end_idx]

# Execute the dict definition locally to get categories_data
loc = {}
exec(dict_str, globals(), loc)
categories_data = loc['categories_data']

stories_json = []

for cat, stories_list in categories_data.items():
    hero_image = category_images[cat]
    
    for i, (title, content, keywords, quiz_data) in enumerate(stories_list):
        # We want to expand the story from ~4 sentences to ~8-10 sentences using our rich fillers
        base_sentences = [s.strip() + "." for s in content.split(".") if s.strip()]
        
        # Build an expanded story array
        expanded_sentences = []
        
        # Frame 1: Rich Intro + Base Sentence 1
        expanded_sentences.append(intro_fillers[i % len(intro_fillers)] + " " + base_sentences[0])
        
        # Frame 2: Base Sentence 2 + Rich Middle
        if len(base_sentences) > 1:
            expanded_sentences.append(base_sentences[1] + " " + middle_fillers[i % len(middle_fillers)])
            
        # Frame 3: Base Sentence 3 + Rich Climax
        if len(base_sentences) > 2:
            expanded_sentences.append(base_sentences[2] + " " + climax_fillers[i % len(climax_fillers)])
            
        # Frame 4: Base Sentence 4 + Rich Conclusion
        if len(base_sentences) > 3:
            expanded_sentences.append(base_sentences[3] + " " + conclusion_fillers[i % len(conclusion_fillers)])
        
        # Convert to frames pointing to the single local hero image
        frames = []
        for j, text in enumerate(expanded_sentences):
            frames.append({
                "image": hero_image,
                "text": text
            })
            
        story = {
            "id": f"{cat.lower().replace(' ', '_')}_{i+1}",
            "title": title,
            "category": cat,
            "language": "English",
            "duration": f"{(i % 3) + 2} min",
            "isFavorite": i == 0,
            "frames": frames,
            "quiz": {
                "question": quiz_data[0],
                "options": quiz_data[1:4],
                "answer": quiz_data[4]
            }
        }
        stories_json.append(story)

os.makedirs("assets/data", exist_ok=True)
with open("assets/data/stories.json", "w", encoding="utf-8") as f:
    json.dump({"stories": stories_json}, f, ensure_ascii=False, indent=2)

print(f"Generated stories.json with {len(stories_json)} expanded 60-second stories using local assets!")
