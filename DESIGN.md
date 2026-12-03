# Vyra design contract

**Brief.** A calm, editorial fashion/home storefront. Feeling: warm, quiet, premium. Signature: warm stone paper surfaces with a single sand accent and a serif display face (Fraunces) over a clean sans (Plus Jakarta Sans).

## Tokens (lib/core/design_system)
- Color roles: `AppColors` (light/dark in `app_color/`). Ink `primary`, sand `accent`, paper `background`/`card`, `surfaceMuted`, `border`, `success`, `danger`. No raw colors in screens.
- Spacing `AppSpacing` (4/8/12/16/20/24/32/48; page = 20). Radius `AppRadius` (8/12/16/20/28/pill; cards 16, sheets 28). Shadows `AppShadows` (card, soft, bar). Cards also carry a hairline border so they read in dark mode.
- Type `AppTypography`: Fraunces for display/title large, Plus Jakarta Sans elsewhere. **Arabic** (`AppTheme.light/dark(arabic: true)`, wired from the locale in `app.dart`) uses Cairo with zero letter spacing.
- Motion `AppAnimations` (120/180/280/420/560 ms, easeOutCubic; emphasized only for confirmations), `AppPressable`, `AppPageRoute`, fly-to-cart, double-tap like.

## Rules
- RTL: use `AlignmentDirectional` / `EdgeInsetsDirectional` / `start`/`end`; never `left`/`right` for layout.
- Navigation bar indicator is a pill tinted with the accent; sheets always show a drag handle.
- Every UI change that adds a token or pattern updates this file.

## Checks
`flutter analyze` and `flutter test`.
