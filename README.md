# Should I bring an umbrella today?

A little illustrated forecast for TRMNL. Get a clear yes or no, see when rain is most likely, and check the temperature on your way out.

<img width="150" alt="Works with TRMNL" src="https://trmnl.com/images/brand/badges/light/works-with-trmnl/trmnl-badge-works-with-light.svg" />

![Rainy-day umbrella recommendation on TRMNL OG](TRMNL/media/preview_full.webp)

Sample forecast. [All layout previews](TRMNL/README.md#previews).

## Settings

- **Location** defaults to Barcelona. Search for a city or enter coordinates.
- **Language** defaults to Spanish. English is also available.
- Weather comes from [Visual Crossing Weather](https://www.visualcrossing.com/) and refreshes every 30 minutes. No API key is required.

## Develop locally

Install [trmnlp](https://github.com/usetrmnl/trmnlp), then run from the repository root:

```sh
cd TRMNL
trmnlp serve
```

Templates and settings live in [TRMNL/src/](TRMNL/src/). See the [plugin guide](TRMNL/README.md) for private installation and forecast details.

[Questions or ideas?](https://github.com/taichikuji/trmnl-umbrella-today-plugin/issues) · [License](LICENSE)
