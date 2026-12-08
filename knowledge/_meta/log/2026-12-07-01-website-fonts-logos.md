# 2026-12-07 — Website: fonts, logos, photo edge

By Lolita with Claude. Website repo commits `fb09605` and the one after it.

- **Fonts changed** (Lolita's decision): titles in Source Serif 4, everything else in Inter.
  Instrument Serif, Archivo and Spline Sans Mono are gone, and so is the typewriter look of
  the small labels. Fonts are still stored with the site (`docs/vendor/fonts/`), not loaded
  from Google. CSS variables: `--display` (titles only), `--sans`, `--label`.
- **Data quirk of Inter:** equal-width figures (`tabular-nums`) also widen the hyphen, so the
  setting is applied only to number columns, not to the whole page.
- **Logos:** Alliance and CIRAD have no white background any more; the dark theme uses
  `img/logos/alliance-dark.png` (white lettering).
- **Photos** on Home, Methodology and Contributors run to the right edge of the window.

## Later the same day

- **Map tools** (commit after `026f822`): two buttons on the Explore map. Select (default): click a
  country to filter on it, or hold and drag a rectangle to zoom into it. Move: drag to pan, country
  clicks off. Touch screens have no tools and keep drag + tap.
- **Bug found and fixed:** since the speed fix of 4 Dec the points had a canvas of their own above the
  countries, and that canvas took every mouse event, so countries could not be hovered or clicked on
  the live site. Everything is on ONE canvas again; `restack()` in `app.js` keeps the order. The site
  checks (`verify2.js`) did not test a country click; worth adding if the script is kept.
- Home text justified; "(AE-Hub)" in brackets only in the top bar; data card on Explore never taller
  than the window.
