# Should I bring an umbrella today? for TRMNL

An illustrated umbrella recommendation with four layouts. Choose Spanish or English and set your location in TRMNL.

Layouts support TRMNL OG and TRMNL X in landscape and X in portrait. X uses larger questions, answers and weather readings for its intended viewing distance, following the [TRMNL X framework guide](https://trmnl.com/framework/docs/3.4/trmnl_x_guide/).

## Previews

The rainy Full previews use a forecast for Oban, Scotland. The other previews use sample forecasts. Each layout puts the answer and its phrase first.

| Bring an umbrella | Leave it at home |
| --- | --- |
| ![Rainy forecast in full view](media/preview_full.webp) | ![Dry forecast in full view](media/preview_full_dry.webp) |

| Half horizontal | Half vertical | Quadrant |
| --- | --- | --- |
| ![Rainy forecast in half horizontal view](media/preview_half_horizontal.webp) | ![Rainy forecast in half vertical view](media/preview_half_vertical.webp) | ![Rainy forecast in quadrant](media/preview_quadrant.webp) |

| TRMNL X Landscape |
| --- |
| ![Rainy forecast on TRMNL X](media/preview_trmnl_x.webp) |

## Setup

1. Zip the **contents** of [src/](src/) so that `settings.yml` and the five Liquid files are at the root of the archive.
2. Open **Plugins → Private Plugin → Import new** and select the ZIP.
3. Choose a location and language, then refresh.

The illustrations load from [this repository](../media/). The plugin uses native polling and Liquid.

## Forecast

The recommendation uses ten hourly forecast intervals, starting with the hour in progress. It recommends an umbrella when one hour has at least a 50% chance of precipitation and 1 mm of rain, or when two consecutive rainy hours each reach 40% and together reach 1 mm. Rain and showers count toward the amount. Missing or incomplete forecast data shows **No data**.

Hourly precipitation probabilities come from [Visual Crossing Weather](https://www.visualcrossing.com/). They include precipitation such as snow. A positive total counts as liquid rain only when its sole precipitation type is `rain`. Snow-only totals contribute zero liquid rain. Wet mixed, untyped or unsupported precipitation does not count towards a rain threshold. A separate qualifying rain interval can still produce **YES** with its local time range. Otherwise the screen shows **Uncertain forecast** and keeps the available temperature, humidity and wind readings without inventing a rain amount.

One native polling URL retrieves current conditions and today's and tomorrow's hours for the saved coordinates. TRMNL may retry a poll after a timeout; this configuration adds no retries. Visual Crossing timestamps accumulated precipitation at the end of the hour; the first interval ends at the next local hour. Epochs must remain consecutive across midnight and daylight saving changes. If the observation is at least 90 minutes old and the ten forecast hours are complete, the footer shows **Stale data** or **Datos antiguos** alongside the original local observation time. The recommendation still uses the hour in progress and the next nine hours. A failed native poll can empty the weather payload, which shows **No data**; there is no separate cache or automatic fallback.

The public refresh floor is 30 minutes. The sampled two-day forecasts returned 48 hourly rows but `queryCost: 1` per location (48 records/day at 30-minute polling); fewer fields reduce payload size, not necessarily record cost. Anonymous shared-IP limits can still apply.

On rainy screens the percentage applies to the time shown. On dry screens it is the highest hourly probability in the forecast window. Matching scenes and illustrations rotate by the local weekday; the short bilingual phrases rotate by the local day. The existing Friday and Saturday greetings still apply.

## Verify locally

The regression check renders the actual templates using the official `trmnl-liquid` library included with `trmnlp`. From the repository root, run:

```sh
ruby test/forecast_test.rb
```

If the library is not installed, `gem install trmnl-liquid -v 0.4.0` provides a Ruby 3.2+ compatible version. The check runs offline and covers the recommendation thresholds, mixed precipitation, missing and stale data, local hour boundaries, both languages, all four layouts and artwork references. Physical-device operation has also been confirmed by the author through a week of use on a TRMNL OG.

## Updating an existing copy

A normal recipe installation receives the author's markup and settings at its next refresh, while keeping its own location and language. This migration keeps the `lat_lon` and `language` field names. Updating this Git repository alone does not deploy the recipe.

A fork or ZIP-imported private plugin does not follow Git or recipe updates automatically. Copy `shared.liquid` and the polling URL, verb, headers, refresh interval/floor and attribution from `settings.yml`, keeping your existing custom-field values and any layout customizations. Remove any experimental transform script: this version consumes native polling data directly. [TRMNL explains installs and forks here](https://help.trmnl.com/en/articles/17434704-installing-community-recipes).
