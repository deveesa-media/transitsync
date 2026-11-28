# TransitSync manual test checklist

Run these checks on a physical phone where indicated. Record the device,
platform, and any failing step when reporting results.

## Navigation

- [ ] Open each bottom tab: Home, Map, Plan Trip, and Profile.
- [ ] Switch tabs after entering a search query and after panning/zooming the
      map; verify each tab retains its state.
- [ ] Open a secondary screen from a tab and use Back; verify it returns to the
      originating tab.
- [ ] Confirm the selected-tab animation is visible and the selected icon is
      clear.

## Theme and accessibility

- [ ] Check the light theme: deep emerald actions, warm neutral surfaces, and
      readable text.
- [ ] Check the dark theme and verify text, icons, chips, and map controls stay
      legible.
- [ ] Set the system text size to its largest setting and check for clipped
      controls or inaccessible actions.
- [ ] Set the app language to Arabic and verify right-to-left layout; repeat
      basic navigation in English, French, and Spanish.

## Map and offline tiles

- [ ] With the default configuration, open Map and verify the download control
      explains that no bulk-download provider is configured; it must not start
      a bulk download from the public OSM tile server.
- [ ] For an authorized provider only, configure the four `TRANSIT_TILE_*` /
      `TRANSIT_ALLOW_BULK_TILE_DOWNLOADS` dart-defines described in
      `PROGRESS.md`, then rebuild the app.
- [ ] Select a city and check that the estimate displays a tile count and
      approximate size before starting.
- [ ] Start a download, verify progress updates, then cancel and confirm the
      map remains usable.
- [ ] Start and finish a download for a small coverage area; verify completion.
- [ ] Enable airplane mode, reopen the downloaded area, and pan/zoom within
      the downloaded zoom range (10–15); confirm cached tiles appear.
- [ ] In airplane mode, move outside the downloaded area and confirm the UI
      does not imply those tiles are available offline.
- [ ] On web, verify the map still displays online; offline tile persistence
      is not supported there.

## Add a station

- [ ] Open the nearby-stations screen, choose “Help us add your station,” and
      verify the external OpenStreetMap note editor opens around the current
      coordinates at zoom 18.
- [ ] Verify the URL uses five decimal places and that a failed external launch
      shows a localized message.

## Location, language, and web smoke checks

- [ ] On a phone, grant location permission and verify nearby stations use the
      current location.
- [ ] Deny location permission and verify the app presents its supported
      manual-location path without crashing.
- [ ] Disable location services and verify the app explains the unavailable
      location and remains usable.
- [ ] With large system text and Arabic selected, check Home, Map, Plan Trip,
      Profile, and the map download controls for overflow or clipped text.
- [ ] On web, open the dashboard and verify it renders without a mobile-only
      plugin error.
