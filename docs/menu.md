# Menu data notes

- 10 fictional restaurants in Riyadh, 141 items (13–15 each), every item with English and Arabic names.
- `ingredients` are explicit and lowercase. `allergens` were derived from the ingredients with a fixed
  ingredient → allergen map (e.g. `soy sauce` → soy + gluten, `tahini` → sesame, `pistachio cream` →
  tree_nut + dairy), so they always agree. `glutinous rice flour` (mochi) contains no gluten. Coconut is
  not treated as a tree nut.
- Vegan items contain no dairy, egg, fish, shellfish or honey. Vegetarian items contain no meat or fish.

## Dish family additions

The contract allows adding a `dish_family` only when none fits:

| Family | Why | Used by |
|---|---|---|
| `fried_chicken` | Chicken 65 is a fried chicken starter; no Indian or burger family fits | `tandoor-house/chicken-65` |
