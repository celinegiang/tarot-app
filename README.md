# Tarot (Godot)

A dark, minimal tarot reading app made in Godot 4.

1. Choose what you're asking about: Love, Career, Self, or Other
2. Choose 1, 2, or 3 cards and press **Pick**
3. Your cards are drawn at random (no repeats) and flip over
4. Click any card to read a short meaning at the bottom, tailored to your topic

The 22 Major Arcana use original pixel art in the traditional style. The whole UI is built in code
(`main.gd`), and the art is stored as base64 in `art_data.gd`, so the project is plain text files only.

## Run it

Open Godot, click **Import**, choose this folder's `project.godot`, then press **F5**.

## Make a Windows .exe

In Godot: **Project > Export > Add... > Windows Desktop**, install the export templates if it asks,
then **Export Project**.
