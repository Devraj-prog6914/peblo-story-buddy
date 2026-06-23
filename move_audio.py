import os
import shutil

src = 'u_5ctd89ak2s-kids-cheering-335547.mp3'
dest = 'assets/audio/kids_cheering.mp3'

os.makedirs('assets/audio', exist_ok=True)
if os.path.exists(src):
    shutil.move(src, dest)
    print("Moved successfully.")
else:
    print("File not found.")
