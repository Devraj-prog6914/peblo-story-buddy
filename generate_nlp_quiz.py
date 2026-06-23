import json
import random
import re

file_path = "assets/data/stories.json"

def clean_word(word):
    # Remove punctuation but keep letters/numbers/hindi chars
    return ''.join(c for c in word if c.isalnum() or '\u0900' <= c <= '\u097F')

def generate_quizzes():
    with open(file_path, "r", encoding="utf-8") as f:
        data = json.load(f)

    for story in data["stories"]:
        # Extract all text
        full_text = " ".join([frame["text"] for frame in story["frames"]])
        
        # Split into sentences
        sentences = re.split(r'[.!?।]', full_text)
        sentences = [s.strip() for s in sentences if len(s.split()) >= 4]
        
        # Extract vocabulary pool from this story
        all_words = full_text.split()
        vocab_pool = set()
        for w in all_words:
            cw = clean_word(w)
            if len(cw) >= 4:
                vocab_pool.add(cw)
        vocab_pool = list(vocab_pool)
        
        # We need 5 questions
        if len(sentences) < 5:
            selected_sentences = (sentences * 5)[:5]
        else:
            selected_sentences = random.sample(sentences, 5)
            
        new_quiz = []
        
        for s in selected_sentences:
            words = s.split()
            candidates = []
            for w in words:
                cw = clean_word(w)
                if len(cw) >= 4:
                    candidates.append(w)
            
            if not candidates:
                candidates = words # Fallback
                
            target_raw = random.choice(candidates)
            target_clean = clean_word(target_raw)
            if not target_clean:
                target_clean = target_raw
                
            # Replace only the first occurrence to avoid removing multiple
            question_text = s.replace(target_raw, "____", 1) + "?"
            
            # Generate options
            options = [target_clean]
            attempts = 0
            while len(options) < 3 and attempts < 50:
                attempts += 1
                if vocab_pool:
                    distractor = random.choice(vocab_pool)
                    if distractor not in options:
                        options.append(distractor)
                else:
                    break
                    
            # Fallbacks if vocab pool is too small
            if len(options) < 3:
                fallbacks = ["magic", "friend", "happy", "जादू", "दोस्त", "खुश"]
                for fb in fallbacks:
                    if fb not in options:
                        options.append(fb)
                        if len(options) == 3:
                            break
                            
            random.shuffle(options)
            
            new_quiz.append({
                "question": question_text,
                "options": options,
                "answer": target_clean
            })
            
        story["quiz"] = new_quiz

    with open(file_path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        
    print("Successfully generated 5 distinct NLP quizzes for all stories!")

if __name__ == "__main__":
    generate_quizzes()
