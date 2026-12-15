# My recipes

A personal recipe book that runs in any web browser.

**Open the app:** https://ofcusa.github.io/My-recipes/

## Features

- Categories: Pasta, Sauces, Meats, Fish, Desserts, Cured meats, Others — add or remove your own at any time.
- Each recipe has a name, category, servings, time, ingredients, method, notes, source and photos.
- **Quantity multiplier** (½×, 1×, 2×, 3×, 4× or any number) and conversion of weights to grams, pounds or ounces.
- **Import from a screenshot:** drop, choose or paste a photo of a recipe and Claude fills in the fields.
- **Import from a website:** enter the recipe's address and Claude opens the page and extracts the recipe.
- **English, Italian and Spanish:** flag buttons show every recipe in the chosen language. Translations are made once by Claude, then saved and synced. The original text is never changed.
- Search by name, ingredient or note.

## Where your data lives

Recipes and photos are kept in the browser of each device and, once a GitHub key is added in **Settings & backup**, synced through the private repository `OFCUSA/My-recipes-data` so every device shows the same recipes. Use **Settings & backup → Download backup**
regularly, and **Restore from backup** to move recipes to another device.

Screenshot and website import, and translating new or edited recipes, use Claude through your own Anthropic API key, entered in **Settings & backup**.
The key is kept only in that browser and sent only to Anthropic.

## Files

- `index.html` — the web app (GitHub Pages).
- `artifact/index.html` — the same app as a Claude artifact on claude.ai, where recipes are stored online by Claude.
