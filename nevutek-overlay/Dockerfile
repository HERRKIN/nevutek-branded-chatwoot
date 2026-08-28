# NevuTek — branded Chatwoot image (additive overlay).
#
# Rides the official prebuilt Chatwoot image and layers the NevuTek branding on
# top. Nothing in the Chatwoot source tree is edited, so upgrading is just
# bumping the tag below and rebuilding — no merge conflicts, ever.
#
# Build (context = repo root):
#   docker build -f nevutek-overlay/Dockerfile -t nevutek-chatwoot:v4.11.2 .
#
# To upgrade Chatwoot: change the tag on the FROM line, rebuild. Done.

FROM chatwoot/chatwoot:v4.11.2

# Brand assets (logos, favicons, manifest) overwrite Chatwoot's in the image.
COPY nevutek-overlay/public/ /app/public/

# Branding enforcement (DB seed) + black theme injector. New files only.
COPY nevutek-overlay/config/initializers/ /app/config/initializers/

# Super-admin console view overrides (title, header brand, body scope class).
COPY nevutek-overlay/app/ /app/app/
