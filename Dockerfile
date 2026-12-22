# Production image. Assumes @certifieddata/verify is published to npm.
# For local development before that publish, use `npm install && npm start`
# directly — the Dockerfile pins to a real npm version, not file:../verify.

FROM node:22-alpine@sha256:83d923b3c7447fd998cbada9d918d67f64efc7375a104f4ce681f0e8cd496400 AS build
WORKDIR /app
COPY package.json package-lock.json* ./
# @certifieddata/verify is a `file:../verify` dependency resolved from a sibling checkout (as in ci.yml).
# CI supplies that checkout through the named BuildKit context `verify` (pinned to a verify commit SHA):
#   docker buildx build --build-context verify=../verify .
# It is placed at /verify, where ../verify resolves from /app. verify's `prepare` script (tsc build) is
# dropped because dist/ is committed in certifieddata/verify and dev dependencies are not installed here.
COPY --from=verify dist /verify/dist
COPY --from=verify package.json /verify/package.json
RUN node -e "const fs=require('fs');const p=JSON.parse(fs.readFileSync('/verify/package.json','utf8'));delete p.scripts;fs.writeFileSync('/verify/package.json',JSON.stringify(p,null,2))" \
    && npm install --omit=optional
COPY tsconfig.json ./
COPY src ./src
COPY fixtures ./fixtures
RUN npm run build

FROM node:22-alpine@sha256:83d923b3c7447fd998cbada9d918d67f64efc7375a104f4ce681f0e8cd496400
WORKDIR /app
ENV NODE_ENV=production
ENV PORT=3000
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /verify /verify
COPY --from=build /app/dist ./dist
COPY --from=build /app/fixtures ./fixtures
COPY --from=build /app/package.json ./package.json
EXPOSE 3000
CMD ["node", "dist/server.js"]
