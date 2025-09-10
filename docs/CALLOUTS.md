# Callouts and Popups

- Native callout: `showCalloutAt({ id, title, subtitle, coordinate })` to display a simple native callout.
- Handle `onCalloutPress({ id })` for selection.
- For custom popovers, use events `onTap`/`onLongPress` to render your own UI and call `hideCallout()` to dismiss native.
