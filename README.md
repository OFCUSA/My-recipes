# My recipes

A personal recipe book in a single web page (`index.html`).

## Features

- Categories: Pasta, Sauces, Meats, Fish, Desserts, Cured meats, Others — add or remove your own at any time.
- Each recipe has a name, category, servings, time, ingredients, method, notes, source and photos.
- **Import from a screenshot:** drop, choose or paste a photo of a recipe and Claude fills in the fields.
- **Import from a website:** paste the recipe page's text and Claude extracts the recipe.
- Search by name, ingredient or note.

## Where it runs

The page is built as a Claude artifact. Saving recipes, uploading photos and reading recipes with Claude use
the artifact platform's capabilities (`db`, `assets`, `sample`), so these features work only when the page
is opened as an artifact on claude.ai. Opened elsewhere, the page loads but cannot save or import recipes.
