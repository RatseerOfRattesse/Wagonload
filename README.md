# Wagonload
## Intro
A game with experimental worldgen and antique aesthetic. Wagonload plans to be an in-depth citybuilder set in sprawling and beautiful world generation of all climates. Currently generates a worley map and a voronoi map from a seed.

Inspired by the work of the Minecraft world generation community, specifically mods like Still Life, FreeTerraForged, etc. Also, of course, inspired by my many times gone hiking and the beautiful vistas of Lake O'hara, Yoho, Banff. I made this because I wanted to see more landscapes in less time. I can't be hiking every day and generating an MC world with a good worldgen mod takes longer than a hiking trip, so I wanted to create a game that could do that generation faster and is built around it. The city builder aspirations are mainly from my time playing Kingdoms and Castles and Nova Roma, as well as other management games.

## Usage
Download the .exe and .pck from the releases page, ensure they are in the same folder, then open the .exe to run.

## Methodology

Built in Godot and GDScript with assets made in Krita.

Reference from:
- https://www.youtube.com/watch?v=gwaxoPcVPgU
- https://godotshaders.com/snippet/voronoi/
- https://docs.godotengine.org/en/stable/

Gemini was consulted many times during development, mostly with making a compute shader which did not actually end up in the final product. A few times I slotted in only its code just to test if its logic even held up - this code should not be present anymore and was only put there temporarily for testing. You might be able to find some in the commit history. All reference from AI was later researched so I could understand the logic.

<img width="1920" height="1080" alt="Screenshot 2026-11-01 205443" src="https://github.com/user-attachments/assets/f518acab-810e-4ee8-bed4-87fb2285b39e" />

<img width="1920" height="1080" alt="Screenshot 2026-11-01 210605" src="https://github.com/user-attachments/assets/7d591ae1-66c6-447f-b155-ca78ee8d5e8d" />

