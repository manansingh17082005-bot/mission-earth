# MISSION EARTH 🌍

**Small Actions. Real Impact.**

MISSION EARTH is a community-impact platform concept that encourages people to take practical action: clean shared spaces, prevent wastage, help others, protect nature and report road hazards through Road Guardian.

## Current release: v1 front-end preview

The current website includes:
- Responsive landing page and navigation
- Earth Missions overview
- Sustainable Development Goals overview
- Road Guardian map preview with illustrative markers
- Join, mission-submission and road-report preview dialogs
- Accessibility-minded reduced-motion support

### Important current limitations
This is a front-end preview. Forms do **not** create accounts, transmit reports, upload evidence, award points or contact authorities. The map markers are illustrative, not verified hazards. No AI camera detection is implemented yet.

## Run locally
Open `index.html` in a modern browser, or run a local static server:

```bash
python -m http.server 8000
```

Then open http://localhost:8000.

## Enable GitHub Pages
1. Open **Settings → Pages** in this repository.
2. Under **Build and deployment**, choose **Deploy from a branch**.
3. Select branch **main** and folder **/(root)**, then Save.
4. Wait for GitHub Pages to publish the site.

Expected site URL:
https://manansingh17082005-bot.github.io/mission-earth/

## Planned production architecture
- Frontend: React/Vite or progressively enhanced static frontend
- Auth and database: Supabase Auth + PostgreSQL
- Evidence: private object storage with signed upload URLs
- Server-side points ledger and moderation workflow
- Maps: Leaflet + OpenStreetMap (follow tile usage policy)
- Road AI: separate Python inference service; candidate detections require human verification
- Privacy: blur faces and vehicle plates, minimize raw video retention, never interact with a phone while driving

## Suggested development sequence
1. Enable hosting and review the front-end.
2. Configure Supabase project and secure authentication.
3. Add profiles, missions, submissions and moderator review.
4. Add auditable points, badges and leaderboards.
5. Add manual Road Guardian reports and duplicate matching.
6. Evaluate AI detection on a labelled dataset before dashcam integration.
7. Pilot with a small community and measure real outcomes.

## Safety and privacy
MISSION EARTH is not an emergency-response service. Road reports are informational and must be verified. Do not record or publish unnecessary personal data. Users must not operate a phone while driving. Child accounts and rewards require age-appropriate safeguards and legal review.

## License
No open-source license has been selected yet.