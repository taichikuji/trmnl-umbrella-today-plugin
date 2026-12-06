# Umbrella illustrations

The illustration should tell you two things at a glance: whether to bring an umbrella and how warmly to dress. Clothing carries the temperature cue. The scene backs up the plugin's **YES / NO**, rather than making you read the forecast first.

This guide records the proposed scene mapping and preserves the ImageGen prompts used for the 16 illustrations in this folder. The mapping below is a design reference, not the current behavior of the Liquid templates. Implementation is tracked in [issue #2](https://github.com/taichikuji/trmnl-umbrella-today-plugin/issues/2).

## Proposed scene mapping

Use the temperature and the chance of rain in the relevant forecast window. The umbrella recommendation takes precedence over the planned bands: a **NO** scene can show an umbrella left at home, but not one being used. For **YES**, prefer a scene with an umbrella in use.

| Temperature | 0–<20% · No umbrella | 20–<40% · Bring it just in case | 40–<60% · Bring it | 60–100% · Bring it, rain likely |
| --- | --- | --- | --- | --- |
| Below 5 °C | Missing: winter coat and scarf, no umbrella | Missing: winter drizzle with an umbrella | Missing: winter rain with an umbrella | Missing: winter rain with an umbrella |
| 5–<15 °C | `hazy-no-rain` | `sharing-umbrella` | `rain-walk` | `rain-walk` (fallback) |
| 15–<25 °C | `sunny-day`, `sunny-going-shopping`, `lake-sunny` | Missing: light rain in mid-season clothes | `st-jordi-rain` | `st-jordi-rain` (fallback; stronger-rain scene missing) |
| 25 °C and up | `summer-beach`, `summer-watermelon`; `summer-heat` for particularly hot days | `tiny-rain-flowers` | `sunny-rain` | `sunny-rain` (fallback); `house-heavy-rain` only for a forecast downpour |

Rain probability is not rain intensity. Use forecast rainfall amounts, when available, to distinguish a drizzle from a downpour. The porch scene (`house-heavy-rain`) uses shelter instead of an umbrella, so prefer an umbrella scene if the recommendation needs to be explicit. Keep `thundery-rain` and `windy-rain` in the library, but don't pick them just because the rain probability is high. `sunny-after-rain` can serve as a dry alternative without claiming that it has just rained.

Randomize only among scenes that fit the same conditions. Wind, humidity and calendar seasons are not selection axes in this first pass. Add snow artwork only for a forecast that actually indicates snow. Settle the layout with one dry and one rainy scene before wiring the full mapping or generating the missing art.

## Original ImageGen prompts

Start with the common prompt for the batch, then append the scene prompt. For reference-guided scenes, attach the original first illustration from Set 1 if you have it. The published equivalent is [`rain-walk.webp`](rain-walk.webp). The original PNG names below identify the exports; the WebP links point to the files in this repository.

### Set 1 · Cool and mild weather

**Common prompt**

```text
Use case: illustration-story. Draw a single original spot illustration for a coherent series about stepping out into the weather, for a monochrome e-paper display. A contemporary European newspaper weekend illustration, built from crisp black ink cut-paper silhouettes, softer rounded shapes and confident clean outer contours. Pure white (#ffffff) backdrop, solid near-black (#161616), and sparse flat light-gray accent shapes; no gradients, paper texture, halftone, decorative shading, shadow, or stipple. Friendly understated visual humor. The recurring protagonist is a short adult with a simple round face, dot eyes and short black rounded bob hair, an off-white raincoat with black collar and two big black buttons, solid black cropped trousers and chunky cream boots outlined in black. Their distinct umbrella is a broad simple dome, with alternating solid black and white panels and a black J-handle. Quiet neighborhood with a few iconic props instead of busy detail. Show the weather and the body language clearly at 145px wide, avoiding fine or crowded marks. Full-body subject(s) centered in one self-contained compact vignette on a landscape 3:2 canvas, generously surrounded by pure white on all four sides. Ground is implied only with a few short black strokes, and no scenery goes to an edge. Image only, no words, letters, borders, inset panels, logos or mockup.
```

**Reference instruction for scenes 02–08**

```text
Input image is the art direction and recurring character reference. Match the white coat, black collar, black bob, ink weight, clean gray accents and white background. Draw a new standalone composition with the specified action, weather and props. Only include the umbrella when the new scene calls for it. Keep the asset landscape 3:2.
```

#### 01. [`rain-walk.webp`](rain-walk.webp)

Original export: `01-cruzar-el-charco.png`.

```text
Scene: Steady rain. Full-body side view of the protagonist taking a jaunty step across a broad flat puddle under an open black-and-white umbrella. The umbrella above their head is the largest shape. A small simple bowed street lamp behind and a few short diagonal rain marks around the figure, with two rings at the puddle. Read instantly as a pleasant walk home in the rain.
```

#### 02. [`sharing-umbrella.webp`](sharing-umbrella.webp)

Original export: `02-compartir-el-paraguas.png`.

```text
New scene: Light rain in the neighborhood. Two people share one broad striped umbrella, drawn in full-body three-quarter view. The protagonist in the white raincoat leans the canopy toward a slightly taller neighbor in a black overcoat, with a shopping bag from which a baguette emerges. The lean of the umbrella and the neighbor's delighted expression tell the story. One simple doorstep and six spaced drops complete the vignette.
```

#### 03. [`windy-rain.webp`](windy-rain.webp)

Original export: `03-el-viento-tira.png`.

```text
New scene: Wind and rain. Seen in full-body profile, the protagonist leans hard into a gust, boots planted as she holds the tilted black-and-white umbrella in both hands. The canopy is intact, bent just a little by the wind, with a broad graphic silhouette. A scarf and three long sweeping curves blow horizontally along with a few diagonal raindrops. A simple low post on the pavement gives scale. Exaggerate the pose, keep the weather marks sparse.
```

#### 04. [`thundery-rain.webp`](thundery-rain.webp)

Original export: `04-esperar-a-que-escampe.png`.

```text
New scene: Thunderstorm. The protagonist crouches dry just inside a tiny open-sided neighborhood bus shelter, holding their folded striped umbrella vertically, looking out at heavy rain. A single bold flat zigzag lightning bolt just outside the shelter, six or seven heavy straight rain marks and a simple dark puddle immediately distinguish the storm. Show enough of the protagonist's face, white coat, and black bob. Shelter is just a broad roof and two slender uprights, and the scene breathes on pure white.
```

#### 05. [`sunny-day.webp`](sunny-day.webp)

Original export: `05-el-paraguas-se-queda.png`.

```text
New scene: A bright dry morning. The protagonist is stepping out through a freestanding rounded doorway toward a low simple sun. They carry a small tote and are looking ahead, with the familiar folded striped umbrella clearly visible behind them, propped against the door jamb on the indoor side. Keep the two silhouettes separated and the umbrella recognizable from its black J handle. One small potted plant. A cheerful moment of leaving home without an umbrella.
```

#### 06. [`sunny-going-shopping.webp`](sunny-going-shopping.webp)

Original export: `06-en-bici-al-parque.png`.

```text
New scene: Dry and sunny park weather. The protagonist rides an upright city bicycle past one round-canopy tree. They wear the same bright white jacket with a dark collar and hem and a black helmet that allows the distinctive bob silhouette and profile to show underneath. Side view, clear circles for both wheels, a small basket with baguette, a simple black-outlined sun above. No rain or wet pavement. Express easy movement with the figure, with sparse clean marks.
```

#### 07. [`hazy-no-rain.webp`](hazy-no-rain.webp)

Original export: `07-paseo-de-otono.png`.

```text
New scene: Dry overcast autumn morning. The protagonist in the familiar pale coat and chunky boots is paused beneath a mostly bare angular tree, raising an open hand to catch a single drifting maple leaf. Three more large simple leaves tumble nearby. One small, softly gray outline-free cloud and simple flat pavement marks. Read as an autumn walk, with no sun or rain. Let the black tree silhouette and the hand and leaf interaction lead the scene.
```

#### 08. [`sunny-after-rain.webp`](sunny-after-rain.webp)

Original export: `08-el-sol-tras-la-lluvia.png`.

```text
New scene: The sun is out after the rain, with dry air now. A small friendly black cat leans down to study its reflection in a broad, shallow light-gray puddle. The protagonist in the familiar white coat, chunky boots and bob kneels beside it, smiling. A simple half sun emerges from behind one small gray cloud, enough to signal the change. The two characters and the single puddle make an uncluttered affectionate scene. No falling rain.
```

### Set 2 · Warm weather

**Common prompt** (attach the reference from Set 1)

```text
Create one original illustration for the warm-weather companion series to the attached spot illustration. Use case: illustration-story. The attached image is the art direction and character reference only. Keep the same friendly adult protagonist: round face, dot eyes, tiny curved nose, short black bob that flips out on the left. Closely match the reference's thick rounded black ink contours, flat black shapes, pure white backdrop with one light-gray secondary value, simple facial features, and understated newspaper-comic charm. Her wardrobe visibly changes with the warmer weather: clothing as specified in the scene, bare forearms, lightweight casual pieces. Strictly no coat, raincoat, sweater, boots, scarf, hat unless scene requests it, pants that resemble the old raincoat outfit, or accessories copied automatically from the reference. If an open umbrella is specified it has the same graphic black-and-white striped canopy and J handle as the reference. Exactly one self-contained compact vignette on a landscape 3:2 canvas. Broad, bold forms that read on monochrome e-paper at 160 pixels wide. Leave white margins all around, use no more than a few main elements, and foreground the weather and the body language. Simple flat monochrome only, no texture, gradients, text, letters, labels, borders, panel divisions, or UI. Draw the new pose and the new environment rather than repeating the reference's rain, posture, building, street lamp or puddle.
```

#### 01. [`summer-heat.webp`](summer-heat.webp)

Original export: `01-calor-de-agosto.png`.

```text
Scene: A very hot, still, clear August afternoon in a Spanish town. Wearing a sleeveless light tank top, dark shorts and open sandals, the protagonist sits on a low stone step in a strip of shade cast by a simple plain café awning. She briskly fans her face with one bold, open semicircular hand fan. One big blazing sun with strong rays to the side and two short rising heat waves above the bare paving. Make the heat unmistakable. The shade is one flat pale-gray shape. No umbrella and no houses.
```

#### 02. [`lake-sunny.webp`](lake-sunny.webp)

Original export: `02-los-pies-en-el-lago.png`.

```text
Scene: A sunny summer day at a lake. In a simple white tee and black shorts, the protagonist sits barefoot on the end of one short wooden dock, her dangling toes just touching the water and making a ring. Show the lake as one broad flat-gray stretch with a few bright horizontal ripples and a low far shoreline, only one small sun above. Compose in profile, pulled back enough that this reads immediately as a lake, rather than a puddle, pool or beach. No umbrella.
```

#### 03. [`summer-beach.webp`](summer-beach.webp)

Original export: `03-paseo-por-la-orilla.png`.

```text
Scene: A breezy, sunny summer beach. The protagonist in a sleeveless white summer top and black knee-length shorts walks barefoot along the sandy shoreline, holding her two flip-flops loosely in one hand. Her short bob lifts a little in the sea breeze. Show a large simple curling wave and two lines of foam, with a bright sun. No trees, parasols or houses. The bare feet and the surf are the two big readable shapes.
```

#### 04. [`summer-watermelon.webp`](summer-watermelon.webp)

Original export: `04-sandia-en-el-patio.png`.

```text
Scene: A bright summer lunch outdoors. The protagonist wears a loose short-sleeve tee, shorts and flat sandals, seated sideways on a low step under the broad shadow of a single leafy vine. She laughs while taking a bite from a big, clearly recognizable watermelon wedge. Use the black seeds and curved rind to read at thumbnail scale, and limit the setting to the step, one vine and its flat gray shade. No umbrella, no sun icon, no extra props.
```

#### 05. [`st-jordi-rain.webp`](st-jordi-rain.webp)

Original export: `05-chaparron-de-sant-jordi.png`.

```text
Scene: A windy spring shower on Sant Jordi in Catalonia. The protagonist in a lightweight white blouse with sleeves rolled to the elbows, black calf-length skirt and low sneakers walks into the wind. She holds a single dark-covered book against her chest with one long-stem rose visibly laid diagonally across its front, and the familiar tilted striped umbrella in her other hand. A few diagonal rain marks and two wind sweeps convey a brief blustery shower. No buildings, stands, text or flags. Make the rose and the book bold silhouettes, easily visible against the light top.
```

#### 06. [`sunny-rain.webp`](sunny-rain.webp)

Original export: `06-lluvia-con-sol.png`.

```text
Scene: A warm late-spring sun shower in a plaza. Wearing a plain short-sleeved white tee, lightweight knee-length shorts and sneakers, the protagonist stands under an open black-and-white umbrella and holds a free palm out, curious, to feel the first few raindrops. A simple gray rain cloud partly covers a large shining sun at one side; the sun rays and widely spaced drops are both visible. Only two little paving strokes beneath her. Open relaxed posture, no walk, no puddle.
```

#### 07. [`house-heavy-rain.webp`](house-heavy-rain.webp)

Original export: `07-aguacero-en-el-porche.png`.

```text
Scene: A sudden hot coastal downpour. The protagonist in a sleeveless loose linen top, cropped shorts and sandals stands in side profile, dry under the clean overhang of a simple porch roof, watching a heavy sheet of rain fall from the eaves. One oversized banana leaf bends under the rain outside, and rain splashes beyond her toes. The porch is one roof edge and a low step, the banana leaf one graphic silhouette. No umbrella, no lightning, no extra buildings.
```

#### 08. [`tiny-rain-flowers.webp`](tiny-rain-flowers.webp)

Original export: `08-llovizna-entre-hortensias.png`.

```text
Scene: Warm early-summer drizzle beside one low, blooming hydrangea bush. Wearing a lightweight white short-sleeved summer dress with one black pocket and flat sandals, the protagonist bends to smell a large hydrangea flower while holding her striped umbrella tipped away behind her head. Show two or three distinctive round hydrangea flower heads and only a handful of vertical drops. Low asymmetric composition with an affectionate tiny gesture. No scenery other than the bush and a few ground marks.
```
