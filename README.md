# Tarot (Godot)

A vintage, romantic tarot reading app made in Godot 4.

1. Choose what you're asking about: love, career, self, or other
2. Choose 1, 2, or 3 cards and press **pick**
3. Your cards are drawn at random (no repeats) and flip over
4. Click any card to read a short meaning, tailored to your topic

All 22 Major Arcana have symbolic ink-style art on pale pink paper. Titles use the UnifrakturCook blackletter
font (SIL Open Font License, bundled in `fonts/`); other text uses Times New Roman.

## Run it

Open Godot, click **Import**, choose this folder's `project.godot`, then press **F5**.

## Make a Windows .exe

**Project > Export > Add... > Windows Desktop**, install the export templates if it asks, then **Export Project**.

## Regenerating the art

Card, window and divider images are drawn as SVG and rendered to PNG; the generator script is `tools/gen.py`
(needs Python with `playwright`).
