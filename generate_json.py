import json
import os
import urllib.parse

def get_image(keywords):
    # Using loremflickr which provides keyword-based placeholder images
    # Replacing spaces with commas for loremflickr format
    query = keywords.replace(" ", ",")
    return f"https://loremflickr.com/800/600/{query}?lock={abs(hash(keywords)) % 1000}"

categories_data = {
    "Adventure Stories": [
        ("The Lost Treasure Map", "A young explorer finds an old map in the attic. It shows the way to a hidden treasure. After crossing a wild river and a dark cave, they find a chest. It's filled with ancient gold coins!", "map,treasure", ["What was in the chest?", "Gold coins", "Old books", "Nothing", "Gold coins"]),
        ("The Magic Compass", "Leo buys a compass that points to what he wants most. He follows it into the thick jungle. The compass leads him to a lost city of crystal. He becomes the greatest adventurer.", "compass,jungle", ["Where did the compass lead?", "Lost city", "His home", "A desert", "Lost city"]),
        ("The Secret Cave", "Mia discovers a cave behind a waterfall. Inside, glowing mushrooms light the way. She finds a friendly dragon who was hiding. They become best friends and explore together.", "cave,waterfall", ["Who did Mia find?", "A dragon", "A bear", "A knight", "A dragon"]),
        ("The Jungle Explorer", "Tom wears his safari hat and enters the deep jungle. He swings on vines and meets talking monkeys. They guide him to the legendary Tree of Life. Tom promises to protect the jungle forever.", "jungle,explorer", ["Who guided Tom?", "Monkeys", "Parrots", "Lions", "Monkeys"]),
        ("The Hidden Island", "A sailor gets lost at sea in a big storm. He wakes up on an island not on any map. The island is full of friendly giant turtles. They help him build a boat to go home.", "island,turtle", ["Who helped the sailor?", "Giant turtles", "Dolphins", "Mermaids", "Giant turtles"]),
        ("The Time Travel Clock", "Sam finds a pocket watch that ticks backwards. He turns the dial and travels to the time of dinosaurs. A friendly T-Rex gives him a ride. He safely travels back just in time for dinner.", "clock,dinosaur", ["Who gave Sam a ride?", "A T-Rex", "A Pterodactyl", "A Triceratops", "A T-Rex"]),
        ("The Sky Castle Adventure", "A magic beanstalk grows into the clouds. Jack climbs it and finds a castle floating in the sky. The castle belongs to a nice giant who loves music. Jack plays the harp for him.", "castle,sky", ["Who lived in the castle?", "A nice giant", "A mean witch", "A king", "A nice giant"]),
        ("The Ocean Mystery", "A submarine dives deep into the Mariana Trench. The crew sees a glowing city under the water. Mermaids wave at them through the glass. They leave knowing the ocean's greatest secret.", "ocean,submarine", ["What did they see?", "A glowing city", "A giant squid", "A sunken ship", "A glowing city"]),
        ("The Mountain of Dreams", "Hikers climb the tallest peak in the world. At the top, the clouds form shapes of their dreams. They see castles, dragons, and flying ships in the sky. They climb down with happy hearts.", "mountain,clouds", ["What did the clouds form?", "Shapes of dreams", "Rain drops", "Snowflakes", "Shapes of dreams"]),
        ("The Robot Explorer", "A small robot named Rover lands on a new planet. He collects shiny purple rocks. He meets alien creatures who beep to say hello. Rover sends a happy picture back to Earth.", "robot,space", ["What did Rover collect?", "Purple rocks", "Green slime", "Red dirt", "Purple rocks"])
    ],
    "Animal Stories": [
        ("The Clever Rabbit", "A cruel lion ate an animal every day. The clever rabbit went to him late. He told the lion another king was in the well. The lion jumped in to fight his reflection and the animals were saved.", "rabbit,lion", ["How did the rabbit trick the lion?", "Reflection in well", "He ran away", "He hid", "Reflection in well"]),
        ("The Brave Little Turtle", "Timmy the turtle was very small. One day, a net caught his fish friends. Timmy used his sharp beak to bite the net. He freed everyone and became the hero of the pond.", "turtle,pond", ["How did Timmy free the fish?", "Bit the net", "Pulled the net", "Asked for help", "Bit the net"]),
        ("The Kind Elephant", "Ella the elephant had a very long trunk. A baby bird fell out of its nest. Ella gently picked it up and placed it back. The birds sang a beautiful song for her.", "elephant,bird", ["What fell out of the nest?", "A baby bird", "An egg", "An apple", "A baby bird"]),
        ("The Wise Owl", "Oliver the owl knew everything about the forest. When a storm broke the bridge, the animals were worried. Oliver showed them a secret path over the rocks. Everyone was safe thanks to him.", "owl,forest", ["What did Oliver show?", "A secret path", "A new bridge", "A hidden cave", "A secret path"]),
        ("The Friendly Lion", "Leo wasn't like other lions; he loved eating berries. The other animals were scared of him at first. Then Leo shared his berry collection with them. They all had a big fruit party together.", "lion,berries", ["What did Leo love eating?", "Berries", "Meat", "Grass", "Berries"]),
        ("The Singing Bird", "Bella the bird had a terrible voice but loved to sing. The frogs taught her how to croak in rhythm. Soon, she created a new style of forest music. All the animals danced to her unique songs.", "bird,singing", ["Who taught Bella to croak?", "Frogs", "Crickets", "Owls", "Frogs"]),
        ("The Lost Puppy", "A little puppy wandered too far from the farm. It started to get dark and cold. A wise old sheepdog found him and led him back. The puppy promised to never wander off again.", "puppy,farm", ["Who found the puppy?", "A sheepdog", "A cat", "A farmer", "A sheepdog"]),
        ("The Dancing Peacock", "Percy the peacock was shy about his feathers. When the rain came, he felt so happy he couldn't help it. He danced and opened his beautiful colorful tail. The whole jungle stopped to watch in awe.", "peacock,dancing", ["When did Percy dance?", "In the rain", "In the sun", "At night", "In the rain"]),
        ("The Helpful Ant", "Andy the ant was carrying a huge crumb. A grasshopper laughed at him for working so hard. When winter came, the grasshopper had no food. Andy shared his crumb, teaching him a lesson.", "ant,grasshopper", ["Who did Andy share food with?", "Grasshopper", "Beetle", "Spider", "Grasshopper"]),
        ("The Monkey and the Mango Tree", "Milo the monkey loved the mango tree across the river. He couldn't swim, so he asked the crocodile for a ride. The crocodile tried to trick him, but Milo was smarter. He got his mangoes safely.", "monkey,mango", ["Who gave Milo a ride?", "Crocodile", "Hippo", "Turtle", "Crocodile"])
    ],
    "Bedtime Stories": [
        ("The Moonlight Garden", "When the sun goes down, the moonlight garden blooms. Silver flowers open up to the stars. The fireflies dance around the glowing petals. It is the most peaceful place in the world.", "garden,moonlight", ["What color are the flowers?", "Silver", "Red", "Blue", "Silver"]),
        ("The Little Cloud", "A fluffy little cloud floated in the sky. He wanted to make someone happy. He found a dry patch of flowers and gave them a gentle rain. The flowers smiled as the cloud drifted to sleep.", "cloud,rain", ["What did the cloud do?", "Rained on flowers", "Made thunder", "Blocked the sun", "Rained on flowers"]),
        ("The Sleepy Dragon", "Drake the dragon couldn't breathe fire, he only breathed sleepy dust. When he yawned, the whole village felt cozy. The children loved when Drake came to visit at night. Everyone had sweet dreams.", "dragon,sleepy", ["What did Drake breathe?", "Sleepy dust", "Fire", "Ice", "Sleepy dust"]),
        ("The Star Friend", "A little star fell from the sky into a boy's room. The boy put it in a jar to keep it safe. They whispered secrets all night. In the morning, the boy let the star fly back home.", "star,sky", ["Where did the boy put the star?", "In a jar", "In a box", "Under his bed", "In a jar"]),
        ("The Magical Pillow", "Penny had a pillow made of soft goose feathers. Whenever she hugged it, she travelled to Dreamland. In Dreamland, the rivers were made of chocolate milk. She woke up smiling every morning.", "pillow,dream", ["What were rivers made of?", "Chocolate milk", "Water", "Juice", "Chocolate milk"]),
        ("The Dream Train", "At midnight, a silent train stops at the window. The conductor is a wise old owl. The train takes children to the land of happy dreams. It returns them softly before the sun rises.", "train,night", ["Who is the conductor?", "An owl", "A bear", "A cat", "An owl"]),
        ("The Rainbow Dream", "A little girl dreamed of sliding down a rainbow. She slid through the red, yellow, and blue colors. At the bottom, she landed in a pile of soft cotton candy. It was the sweetest dream ever.", "rainbow,dream", ["What did she land in?", "Cotton candy", "Snow", "Water", "Cotton candy"]),
        ("The Whispering Forest", "There is a forest where the trees whisper lullabies. The leaves rustle with a soft, shushing sound. The animals curl up in their cozy beds. The wind gently sings everyone to sleep.", "forest,night", ["What do the trees whisper?", "Lullabies", "Secrets", "Jokes", "Lullabies"]),
        ("The Little Teddy Bear", "Barnaby the teddy bear loved his owner very much. Every night, he kept the scary monsters away. He stood guard at the edge of the bed. When morning came, he went back to being a toy.", "teddy,bear", ["What did Barnaby keep away?", "Monsters", "Bugs", "Dogs", "Monsters"]),
        ("The Night Adventure", "A boy and his cat sneaked out to the roof. They watched the shooting stars streak across the sky. They made three wishes together. Then they crawled back into bed, feeling lucky.", "night,stars", ["How many wishes did they make?", "Three", "One", "Five", "Three"])
    ],
    "Fantasy Stories": [
        ("The Magic Kingdom", "In a kingdom above the clouds, everyone could fly. The king wore a crown of shining stars. They used magic wands to paint the sunrise. It was a place of endless wonder.", "kingdom,magic", ["What did the king wear?", "Crown of stars", "Gold crown", "No crown", "Crown of stars"]),
        ("The Fairy's Secret", "A tiny fairy had a secret hiding place inside a glowing flower. She kept lost buttons and shiny coins there. One day, a human girl found the flower. The fairy gave her a magical coin as a gift.", "fairy,flower", ["What did the fairy give the girl?", "A magical coin", "A button", "A wand", "A magical coin"]),
        ("The Dragon Who Wanted a Friend", "A large green dragon was very lonely in his cave. People were scared of him, but he just wanted to play. A brave little boy offered him a ball. They played catch all afternoon.", "dragon,friend", ["What did the boy offer the dragon?", "A ball", "Food", "A sword", "A ball"]),
        ("The Enchanted Forest", "The trees in the enchanted forest had purple leaves. The rivers flowed with sparkling silver water. A unicorn guarded the center of the forest. Only those with pure hearts could enter.", "forest,enchanted", ["What color were the leaves?", "Purple", "Green", "Red", "Purple"]),
        ("The Invisible Boy", "Max drank a strange potion and became invisible! He used his power to play funny pranks on his friends. But soon he missed being seen. He drank the antidote and gave his friends a big hug.", "boy,invisible", ["What did Max drink?", "A potion", "Water", "Milk", "A potion"]),
        ("The Magical Tree", "In the center of the village grew a tree with glowing fruit. Eating the fruit made you speak animal languages. A girl ate one and talked to the birds. She learned all the secrets of the sky.", "tree,magical", ["What did the fruit do?", "Speak to animals", "Make you fly", "Make you invisible", "Speak to animals"]),
        ("The Wizard's Little Helper", "A young wizard's apprentice was cleaning the tower. He accidentally mixed two wrong potions together. A tiny, friendly storm cloud popped out. It followed him around, raining glitter everywhere.", "wizard,magic", ["What popped out of the potion?", "A storm cloud", "A frog", "A rabbit", "A storm cloud"]),
        ("The Flying Horse", "A beautiful white horse had giant wings. It flew over the mountains and raced the eagles. A young warrior befriended the horse. Together, they protected the skies from danger.", "horse,flying", ["Who did the horse race?", "Eagles", "Dragons", "Birds", "Eagles"]),
        ("The Crystal Castle", "Deep in the ice mountains stood a castle of pure crystal. It was home to the Ice Queen. The castle sparkled like a diamond in the sun. Inside, the floors were smooth as glass.", "castle,crystal", ["Who lived in the castle?", "Ice Queen", "Snow King", "A Dragon", "Ice Queen"]),
        ("The Unicorn's Adventure", "A young unicorn lost its way in the dark woods. A glowing butterfly guided it through the trees. They crossed a bridge of light. The unicorn finally reunited with its family.", "unicorn,woods", ["Who guided the unicorn?", "A butterfly", "A bird", "A fairy", "A butterfly"])
    ],
    "Funny Stories": [
        ("The Silly Monkey", "A monkey found a pair of sunglasses in the jungle. He put them on and thought it was nighttime! He told all the animals to go to sleep. They laughed and took the glasses off him.", "monkey,funny", ["What did the monkey find?", "Sunglasses", "A hat", "A banana", "Sunglasses"]),
        ("The Talking Shoes", "Tim put on his sneakers, but they started talking! They complained about stepping in puddles. Tim had to apologize to his shoes all day. Finally, they agreed to just squeak instead.", "shoes,funny", ["What did the shoes complain about?", "Puddles", "Running", "Mud", "Puddles"]),
        ("The Lazy Lion", "The king of the jungle was too lazy to roar. He hired a parrot to roar for him. The parrot squawked instead of roaring! All the animals couldn't stop giggling.", "lion,lazy", ["Who did the lion hire to roar?", "A parrot", "A tiger", "A monkey", "A parrot"]),
        ("The Funny Robot", "A robot was built to clean the house. But a glitch made it dance to disco music instead. It spun around with the broom. The family ended up having a dance party.", "robot,dancing", ["What music did the robot dance to?", "Disco", "Rock", "Classical", "Disco"]),
        ("The Forgetful Wizard", "Wizard Bob forgot the spell to turn a frog back into a prince. He turned it into a teacup, then a clock, then a balloon! The frog got dizzy. Finally, Bob checked his spellbook and fixed it.", "wizard,frog", ["What was the frog turned into first?", "A teacup", "A clock", "A balloon", "A teacup"]),
        ("The Dancing Potato", "A potato in the kitchen suddenly sprouted legs. It put on a tiny top hat and started tap dancing. The carrots clapped along. It was the best show in the pantry.", "potato,funny", ["What did the potato wear?", "A top hat", "A scarf", "Boots", "A top hat"]),
        ("The Cat Who Became a Chef", "Whiskers the cat decided to cook dinner. He mixed tuna, milk, and catnip in a bowl. He served it to his owner with a proud meow. The owner politely ordered a pizza instead.", "cat,chef", ["What did the owner order?", "Pizza", "Fish", "Burger", "Pizza"]),
        ("The Magic Hat", "A magician pulled a rabbit out of his hat. But then the rabbit pulled a smaller magician out of a smaller hat! The audience was very confused. The rabbit took a bow.", "magician,rabbit", ["What did the rabbit pull out?", "A smaller magician", "A carrot", "A bird", "A smaller magician"]),
        ("The Sleepy Monster", "A monster tried to scare children under the bed. But it was so cozy down there, he fell asleep. He started snoring really loudly. The children had to wake him up to tell him to be quiet.", "monster,sleepy", ["Why did the monster fall asleep?", "It was cozy", "He was tired", "He was bored", "It was cozy"]),
        ("The Crazy Birthday Party", "At the party, the clown slipped on a banana peel. The cake flew into the air and landed on the dog's head! The dog happily ate the frosting. It was the funniest birthday ever.", "clown,party", ["Where did the cake land?", "On the dog's head", "On the floor", "On the clown", "On the dog's head"])
    ],
    "Indian Folk Tales": [
        ("The Clever Birbal", "Emperor Akbar asked his court how many crows were in the city. Everyone was silent except Birbal. He said there were exactly 50,589 crows. When asked how he knew, Birbal joked that Akbar should count them himself!", "india,palace", ["What bird did Akbar ask about?", "Crows", "Pigeons", "Peacocks", "Crows"]),
        ("The Honest Woodcutter", "A woodcutter dropped his iron axe into a deep river. A river god appeared holding a golden axe. The woodcutter said it wasn't his. Because of his honesty, the god gave him the golden axe too.", "woodcutter,river", ["What was the woodcutter's real axe made of?", "Iron", "Gold", "Silver", "Iron"]),
        ("The Panchatantra Adventure", "Four friends—a deer, a crow, a mouse, and a turtle—lived in the forest. A hunter trapped the turtle in a net. Working together, the friends distracted the hunter and chewed the net. They escaped safely.", "animals,forest", ["Which animal was trapped?", "The turtle", "The deer", "The mouse", "The turtle"]),
        ("The Wise Tenali Raman", "A thief was trying to steal from Tenali Raman's well. Tenali pretended to drop a trunk of treasure into it. The thief spent all night drawing water to reach it. The trunk only had heavy stones!", "india,village", ["What was actually in the trunk?", "Heavy stones", "Gold", "Silver", "Heavy stones"]),
        ("The Magical Drum", "A poor farmer found an old drum in the field. When he beat it, delicious food magically appeared. He shared the food with the whole village. Everyone was happy and never went hungry again.", "drum,india", ["What appeared when the drum was beaten?", "Food", "Money", "Water", "Food"]),
        ("The King and the Clever Farmer", "A king tested his people by placing a boulder on the road. Many walked around it, complaining. A farmer finally pushed it away and found gold underneath. The king rewarded him for taking action.", "king,farmer", ["What was under the boulder?", "Gold", "A map", "A sword", "Gold"]),
        ("The Golden Sparrow", "A magical golden sparrow visited a kingdom every year. It sang a song that made the crops grow. A greedy man tried to catch it, but it flew away. He learned to appreciate things from afar.", "sparrow,golden", ["What did the sparrow's song do?", "Made crops grow", "Made it rain", "Put people to sleep", "Made crops grow"]),
        ("The Talking Parrot", "A merchant bought a parrot that could speak five languages. Thieves broke into his house at night. The parrot yelled in all five languages! The thieves got scared and ran away.", "parrot,bird", ["How many languages could the parrot speak?", "Five", "Two", "Ten", "Five"]),
        ("The Brave Princess", "A fierce tiger was terrorizing a small village. The brave princess rode out on her horse with a bow. She didn't hurt the tiger, but guided it back to the deep jungle. The village was safe.", "princess,tiger", ["What did the princess use?", "A bow", "A sword", "A net", "A bow"]),
        ("The Village Mystery", "The village well suddenly dried up overnight. A wise old woman noticed large tracks nearby. They followed the tracks and found a playful elephant blocking the stream. They gently moved him, and the water returned.", "village,well", ["What was blocking the stream?", "An elephant", "A rock", "A tree", "An elephant"])
    ],
    "Moral Stories": [
        ("The Honest Rabbit", "Robbie the rabbit found a bag of carrots on the road. He was very hungry but knew they belonged to Mr. Pig. He returned them to the pig's farm. Mr. Pig rewarded him with a delicious carrot pie.", "rabbit,carrots", ["What did Robbie find?", "Bag of carrots", "Money", "Apples", "Bag of carrots"]),
        ("The Kind Little Boy", "A boy saw an old man struggling to carry a heavy bag. The boy ran over and helped him carry it home. The old man smiled and gave him a shiny coin. The boy felt happy in his heart.", "boy,helping", ["What did the old man give the boy?", "A shiny coin", "An apple", "A toy", "A shiny coin"]),
        ("The Power of Sharing", "Two sisters had one piece of cake left. They argued over who should get it. Their mother told them to cut it in half. They shared it and realized it tasted better together.", "cake,sharing", ["What did the sisters share?", "A piece of cake", "A toy", "An apple", "A piece of cake"]),
        ("The Truth Always Wins", "Leo broke a vase while playing inside. He was scared and blamed the dog. But he felt guilty and finally told his mother the truth. His mother forgave him because he was honest.", "boy,vase", ["Who did Leo blame first?", "The dog", "His brother", "The cat", "The dog"]),
        ("The Greedy Dog", "A dog had a bone and was crossing a bridge. He looked down and saw his reflection in the water. Thinking it was another dog with a bigger bone, he barked. His bone fell into the water and he had nothing.", "dog,bone", ["What did the dog lose?", "His bone", "His collar", "His toy", "His bone"]),
        ("The Helpful Friend", "A squirrel was busy gathering nuts for winter. A bird had a broken wing and couldn't find food. The squirrel shared his nuts with the bird. In spring, the bird flew high to find the best berries for the squirrel.", "squirrel,bird", ["What did the squirrel share?", "Nuts", "Berries", "Seeds", "Nuts"]),
        ("The Importance of Hard Work", "Three pigs built houses. The lazy pigs built with straw and sticks. The hard-working pig built with bricks. When the storm came, only the brick house stood strong.", "pigs,house", ["What material was the strongest?", "Bricks", "Straw", "Sticks", "Bricks"]),
        ("The Boy Who Learned Patience", "Tim planted a seed and watered it every hour. He was angry when it didn't grow immediately. His father explained that trees need time to grow. Tim waited patiently, and a beautiful sprout finally appeared.", "plant,sprout", ["What did Tim learn?", "Patience", "Math", "Reading", "Patience"]),
        ("The Two Best Friends", "A bear and a fox were best friends. They promised to always share their food. One day the bear found honey and ate it all. The fox was sad, so the bear apologized and they promised never to be selfish again.", "bear,fox", ["What did the bear eat all by himself?", "Honey", "Berries", "Fish", "Honey"]),
        ("The Gift of Kindness", "A poor shoemaker gave his last pair of shoes to a freezing beggar. The next morning, he found the finest leather on his table. Magical elves had rewarded his kindness. He was never poor again.", "shoemaker,shoes", ["Who rewarded the shoemaker?", "Elves", "The king", "A fairy", "Elves"])
    ],
    "Mystery Stories": [
        ("The Missing Toy Mystery", "Tommy couldn't find his favorite red toy car. He looked under the bed and behind the couch. He followed a trail of muddy paw prints. He found his dog happily sleeping with the car!", "toy,dog", ["Who took the toy car?", "The dog", "His sister", "His mom", "The dog"]),
        ("The Secret Door", "While playing hide and seek, Lily found a small door behind a bookshelf. She opened it and saw a hidden room full of dusty books. It was a secret library! She spent hours reading magical tales.", "door,library", ["What was behind the door?", "A secret library", "A garden", "A treasure", "A secret library"]),
        ("The Mystery of the Old House", "The kids in the neighborhood thought the old house was haunted. They heard strange noises at night. One brave boy peeked through the window. It was just a family of owls living in the attic!", "house,owl", ["What was making the noise?", "Owls", "Ghosts", "Rats", "Owls"]),
        ("The Hidden Treasure", "The twins found an old map folded inside a book. They followed the steps into their backyard. They dug under the big oak tree. They found a time capsule buried by their grandfather!", "map,treasure", ["What did they find?", "A time capsule", "Gold coins", "A toy box", "A time capsule"]),
        ("The Strange Footprints", "After it snowed, Sarah saw strange, huge footprints in her yard. She followed them carefully to the shed. She opened the door slowly. It was her dad wearing oversized snowshoes!", "snow,footprints", ["Who made the footprints?", "Her dad", "A bear", "A monster", "Her dad"]),
        ("The Vanishing Painting", "A famous painting vanished from the museum during the day! The detective noticed the frame was still there. He peeled the wallpaper behind it. The thief had painted over it to hide it!", "painting,museum", ["Where was the painting?", "Painted over", "Stolen", "In the trash", "Painted over"]),
        ("The Secret Forest Path", "The sign said 'Do Not Enter', but the path looked inviting. Jake walked down it and found glowing stones. The stones led to a beautiful, hidden waterfall. He kept it as his special secret place.", "forest,waterfall", ["What did Jake find?", "A hidden waterfall", "A cave", "A monster", "A hidden waterfall"]),
        ("The Mystery Box", "A wooden box was left on the porch with no name. When they opened it, a spring popped out! Inside was a cute puppy with a red ribbon. It was a surprise gift from their uncle.", "box,puppy", ["What was in the box?", "A puppy", "A toy", "A cake", "A puppy"]),
        ("The Little Detective", "Emily loved solving mysteries with her magnifying glass. Her brother's cookies went missing from the jar. Emily found cookie crumbs leading to the window. A sneaky squirrel had stolen the snack!", "detective,squirrel", ["Who stole the cookies?", "A squirrel", "Her brother", "The dog", "A squirrel"]),
        ("The Lost Magical Book", "The wizard library was missing its most powerful spell book. The young apprentice tracked a trail of glitter. The book was floating near the ceiling reading itself! He gently caught it with a net.", "book,magic", ["Where was the book?", "Floating near the ceiling", "Under the table", "Outside", "Floating near the ceiling"])
    ]
}

stories_json = []

for cat, stories_list in categories_data.items():
    for i, (title, content, keywords, quiz_data) in enumerate(stories_list):
        # Create 4 frames by splitting the content into sentences
        sentences = [s.strip() + "." for s in content.split(".") if s.strip()]
        
        frames = []
        for j, sentence in enumerate(sentences):
            frames.append({
                "image": get_image(f"{keywords},{title.split()[0]}"),
                "text": sentence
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

print(f"Generated stories.json with {len(stories_json)} specific stories!")
