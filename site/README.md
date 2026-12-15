# OpenSkydive website

Run `npm ci`, `npm run build` and `npm run preview` from this directory with Node 24 and Python 3. The preview listens on http://127.0.0.1:4387/. Rebuild after edits.

The build outputs static home, demo and comparison pages for each language in the original Pages navigation. Edit the task and comparison copy in `content.js`. The native app headline, release link and preview limits come from each Pages home in `docs/`. Update all locales and the matching READMEs when publishing a new build. The localized overview metadata, FAQ, research links, attribution and the original English simulator come from `../docs/`. Keep the offline simulator usable by opening `docs/index.html` directly. The comparison follows the observations in [the project research](../docs/skydive.md). Review the table when that research changes.

The sky illustrations and task strip in `public/` were generated with OpenAI ImageGen using the [project banner](../docs/assets/openskydive.webp) as visual reference. The site serves Inter locally and ships its license.

Both sites share the homepage animation in `../docs/flight.js` and `../docs/flight.css`. ImageGen created the layers in `../docs/flight/` from `../docs/sky.webp`. The build copies these files and the two static WebP backgrounds into the site root. Keep image URLs relative to the script or stylesheet so Pages and offline copies work in any directory.

Move the pointer over the sky or scroll to see the diver bank and the vapor trails follow. The animation pauses offscreen. Reduced motion, data saver and failed layer downloads keep the static illustration.

The build adds `?v=<hash>` to local CSS and JavaScript URLs using the first 12 hex digits of each file’s SHA-256. Run `npm run build` after changing these assets and commit updated Pages HTML alongside them. The production demo uses its own hashes because the build rewrites asset paths.

## Hosting

Use the repository root as the Coolify Dockerfile build context on Coolify-US-1. Nginx listens on port 8080. Use `http://127.0.0.1:8080/healthz` for the container health check. Route both HTTPS hosts through Cloudflare to the verified US-1 ingress. The canonical host is `openskydive.run`. The www host redirects to the same path and query on the apex domain.

Keep GitHub Pages enabled on `main` at `/docs`. Leave the custom domain empty and keep `docs/CNAME` absent. Verify that https://ullrai.github.io/OpenSkydive/ and the localized footer links serve the original site without redirecting. Keep the old home pages’ canonical URLs on the main domain. Check HTTPS, www redirects, sitemap, 404 status and an old `/?task=theme#workspace` link after the switch.
