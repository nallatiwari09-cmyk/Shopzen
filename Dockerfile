FROM ruby:3.2-alpine

RUN apk add --update --no-cache \
  build-base \
  postgresql-dev \
  nodejs \
  yarn \
  tzdata \
  imagemagick \
  vips-tools && \
  rm -rf /var/cache/apk/*

WORKDIR /app

# Copy Gemfiles first so bundle install can use Docker cache effectively
COPY Gemfile Gemfile.lock ./
RUN bundle install --jobs 4 --retry 3

# Copy package.json and optionally yarn.lock (use wildcard so build doesn't fail if yarn.lock missing)
COPY package.json yarn.lock* ./
# If yarn.lock exists use frozen lockfile, otherwise run plain install
RUN if [ -f yarn.lock ]; then yarn install --frozen-lockfile || true; else yarn install || true; fi

COPY . .

# Precompile assets but don't fail build if it errors in dev images
RUN bundle exec rails assets:precompile || true

EXPOSE 3000

CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0"]