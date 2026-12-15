# Should I bring an umbrella today? for TRMNL

An illustrated umbrella recommendation with four layouts. Choose Spanish or English and set your location in TRMNL.

Layouts support TRMNL OG and TRMNL X in landscape and X in portrait. X uses larger questions, answers and weather readings for its intended viewing distance, following the [TRMNL X framework guide](https://trmnl.com/framework/docs/3.4/trmnl_x_guide/).

## Previews

The previews use sample forecasts. Each layout puts the answer and its phrase first.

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

Weather data by [Open-Meteo](https://open-meteo.com/) under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The probability includes snow. For each hour we add `rain` and `showers` in mm, even during sleet. Only `snowfall` (cm) determines whether snow is forecast. It never contributes to the liquid total.

One native GET requests current conditions and 12 hourly timestamps for the saved coordinates. [Hourly amounts](https://open-meteo.com/en/docs) cover the hour ending at each timestamp. We use the next ten consecutive endpoints and display times with the response’s UTC offset. A clock change within that window can shift the displayed local time until the offset updates.

At 90 minutes the observation time gets a **Stale data** or **Datos antiguos** label if ten forecast intervals remain available. An empty poll or incomplete window shows **No data**. The public refresh floor remains 30 minutes. Shared polling IPs can hit [rate limits](https://open-meteo.com/en/terms). TRMNL may retry a timeout. The plugin adds no retries or fallback requests.

On rainy screens the percentage applies to the time shown. On dry screens it is the highest hourly probability in the forecast window. Matching scenes and illustrations rotate by the local weekday; the short bilingual phrases rotate by the local day. The existing Friday and Saturday greetings still apply.

## Verify locally

The regression check renders the actual templates using the official `trmnl-liquid` library included with `trmnlp`. From the repository root, run:

```sh
ruby test/forecast_test.rb
```

If the library is not installed, `gem install trmnl-liquid -v 0.4.0` provides a Ruby 3.2+ compatible version. The check runs offline and covers the recommendation thresholds, mixed precipitation, missing and stale data, local hour boundaries, both languages, all four layouts and artwork references.

## Updating an existing copy

A normal recipe installation receives the author's markup and settings at its next refresh, while keeping its own location and language. This migration keeps the `lat_lon` and `language` field names. Pushing plugin source changes to main triggers the TRMNL publish workflow.

A fork or ZIP-imported private plugin does not follow Git or recipe updates automatically. Copy `shared.liquid` and the polling URL, verb, headers, refresh interval/floor and attribution from `settings.yml`, keeping your existing custom-field values and any layout customizations. Remove any experimental transform script: this version consumes native polling data directly. [TRMNL explains installs and forks here](https://help.trmnl.com/en/articles/17434704-installing-community-recipes).
