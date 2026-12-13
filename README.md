# Tarot

A dark, minimal tarot reading desktop app (Electron).

1. Choose what you're asking about: Love, Career, Self, or Other
2. Choose 1, 2, or 3 cards and press **Pick**
3. Your cards are drawn at random (no repeats) and flip over
4. Click any card to read a short meaning at the bottom, tailored to your topic

Uses the 22 Major Arcana with original pixel art in the traditional style.

## Run it

```
npm install
npm start
```

## Build a Windows app

```
pip install pillow
python build/make_icon.py
npm run dist
```

Produces a portable `.exe` and an installer in `dist/`. Pushing a tag like `v1.0.0` also builds them on GitHub Actions and attaches them to a release.
# Tarot

A dark, minimal tarot reading desktop app (Electron).

1. Choose what you're asking about: Love, Career, Self, or Other
2. Choose 1, 2, or 3 cards and press **Pick**
3. Your cards are drawn at random (no repeats) and flip over
4. Click any card to read a short meaning at the bottom, tailored to your topic

Uses the 22 Major Arcana with original minimalist line art.

## Run it

```
npm install
npm start
```

## Build a Windows app

```
pip install pillow
python build/make_icon.py
npm run dist
```

Produces a portable `.exe` and an installer in `dist/`. Pushing a tag like `v1.0.0` also builds them on GitHub Actions and attaches them to a release.
