# Should I bring an umbrella today? for TRMNL

An illustrated umbrella recommendation with four layouts. Choose Spanish or English and set your location in TRMNL.

## Previews

Synthetic forecast on TRMNL OG. Each layout puts the answer and its phrase first, with current temperature and precipitation probability below.

| Bring an umbrella | Leave it at home |
| --- | --- |
| ![Rainy forecast in full view](media/preview_full.webp) | ![Dry forecast in full view](media/preview_full_dry.webp) |

| Half horizontal | Half vertical | Quadrant |
| --- | --- | --- |
| ![Rainy forecast in half horizontal view](media/preview_half_horizontal.webp) | ![Rainy forecast in half vertical view](media/preview_half_vertical.webp) | ![Rainy forecast in quadrant](media/preview_quadrant.webp) |

## Setup

1. Zip the **contents** of [src/](src/) so that `settings.yml` and the five Liquid files are at the root of the archive.
2. Open **Plugins → Private Plugin → Import new** and select the ZIP.
3. Choose a location and language, then refresh.

The illustrations load from [this repository](../media/). The plugin uses native polling and Liquid.

## Forecast

The recommendation uses ten hourly forecast intervals, starting with the hour in progress. It recommends an umbrella when one hour has at least a 50% chance of precipitation and 1 mm of rain, or when two consecutive rainy hours each reach 40% and together reach 1 mm. Rain and showers count toward the amount. Missing or stale forecast data shows **No data**.

Hourly precipitation probabilities come from [Open-Meteo](https://open-meteo.com/en/docs). They include precipitation such as snow. The recommendation uses liquid rain and showers.

On rainy screens the percentage applies to the time shown. On dry screens it is the highest hourly probability in the forecast window. When several scenes fit the forecast, the plugin picks a matching scene and illustration at random. Each scene has one phrase per language.
