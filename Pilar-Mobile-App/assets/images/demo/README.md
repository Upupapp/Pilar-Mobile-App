# Demo sample photos

Pictures the in-app demo backend (`lib/demo/`) shows on the Home banners, Balita
posts, events and the demo resident's profile. They are served as `asset:` URLs
(`lib/utils/app_image.dart`); a real build loads every picture from the server.

**No file here shows a real, identifiable person.** This repository is public
(see `CLAUDE.md`, Privacy).

| File | Source | Used for |
|---|---|---|
| `resident.jpg` | AI-generated (Figma AI, 2026-12-02): a synthetic face | Juan Dela Cruz's profile and Digital ID photo |
| `medical.jpg` | AI-generated | Medical mission event, post 103, banner 1 |
| `cleanup.jpg` | AI-generated | Coastal clean-up event, post 95 |
| `basketball.jpg` | AI-generated | Mayor's Cup event, post 108 |
| `jobfair.jpg` | AI-generated | Job fair event, post 107 |
| `relief.jpg` | AI-generated | Post 99 (flood relief) |
| `rain.jpg` | AI-generated | Post 102 (rainfall advisory) |
| `dokyu.jpg` | AI-generated | Banner 2 (Dokyu) |
| `paskuhan.jpg` | Owner-supplied sample photo (no people), enlarged and colour-corrected | Paskuhan event, post 101, banner 3 |

Resized to 1200 px wide (the portrait to 640 px), JPEG quality 82.
