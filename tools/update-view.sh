#!/bin/bash
# Rebuilds the public view-only page (view/) from the app (index.html) and the
# private recipe storage. Run from anywhere; needs the gh command signed in as
# the storage's owner, and perl.
# usage: tools/update-view.sh <empty work folder>
set -euo pipefail
GH="${GH:-/c/Program Files/GitHub CLI/gh.exe}"
REPO=OFCUSA/My-recipes-data
HERE="$(cd "$(dirname "$0")/.." && pwd)"
W="${1:?give an empty work folder}"
V="$HERE/view"
mkdir -p "$W/recipes" "$W/translations" "$V/photos"

# 1. the page: the app itself, opened read-only with the recipes from data.json
perl -0pe '
  s{<link rel="manifest" href="manifest.json">\n}{<meta name="robots" content="noindex">\n} or die "manifest";
  s{url\("banner\.webp"\)}{url("../banner.webp")} or die "banner";
  s{</style>}{#bCats,#bImport,#bNew,#bSet,#sync{display:none!important}\n</style>} or die "style";
  s{m=`\$\{left\} recipe\$\{left===1\?" is":"s are"\} not translated yet\. Add your Claude API key in Settings & backup to translate\.`}{m="Recipes without a translation show as written."} or die "trs";
  s{("Recipe language":\[[^\n]*\],\n)}{$1"Recipes without a translation show as written.":["Le ricette senza traduzione appaiono come scritte.","Las recetas sin traducción se muestran como están escritas."],\n"The recipes could not be loaded. Check the internet connection and reload the page.":["Impossibile caricare le ricette. Controlla la connessione a internet e ricarica la pagina.","No se pudieron cargar las recetas. Revisa la conexión a internet y vuelve a cargar la página."],\n} or die "dict";
  s{/\* ---------- start ---------- \*/\n.*?\n\}\)\(\);\n}{/* ---------- start (view-only copy) ---------- */
readOnly=true;sample=null;sampleGone=true;
refresh();
(async()=>{
  try{
    const d=await (await fetch("data.json",{cache:"no-cache"})).json();
    if(Array.isArray(d.categories)&&d.categories.length)cats=d.categories.map(String);
    catsLoaded=true;
    for(const [id,f] of Object.entries(d.photos||{}))photoURL.set(id,"photos/"+f);
    Object.assign(saved,d.translations||{});
    recipes=d.recipes||[];recLoaded=true;trLoaded=true;
    refresh();
  }catch(e){
    \$("warn").innerHTML=`<div class="warn">The recipes could not be loaded. Check the internet connection and reload the page.</div>`;
  }
})();
}s or die "start";
' < <(tr -d "\r" < "$HERE/index.html") > "$V/index.html"

# 2. the recipes, categories and saved translations
tree=$("$GH" api "repos/$REPO/git/trees/main?recursive=1" --jq '.tree[]|select(.type=="blob")|.sha+" "+.path')
printf '%s\n' "$tree" | awk '{print $2}' | grep '^photos/' > "$W/photo-paths.txt" || true
printf '%s\n' "$tree" | while read -r sha path; do
  case "$path" in
    recipes/*.json|translations/*.json|categories.json)
      "$GH" api "repos/$REPO/git/blobs/$sha" -H "Accept: application/vnd.github.raw" > "$W/$path";;
  esac
done
perl "$HERE/tools/view-data.pl" "$W" "$V"

# 3. photos: add the new ones, remove the ones no recipe uses any more
while read -r path; do
  f="${path#photos/}"
  [ -s "$V/photos/$f" ] && continue
  sha=$(printf '%s\n' "$tree" | awk -v p="$path" '$2==p{print $1}')
  "$GH" api "repos/$REPO/git/blobs/$sha" -H "Accept: application/vnd.github.raw" > "$V/photos/$f"
done < "$W/needed.txt"
for f in "$V"/photos/*; do
  [ -e "$f" ] || continue
  grep -qxF "photos/$(basename "$f")" "$W/needed.txt" || rm -f -- "${f:?}"
done
echo "view updated: $(ls "$V/photos" | wc -l) photo files"
