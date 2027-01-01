# syntax=docker/dockerfile:1
FROM ruby:4.1.0-alpine AS builder

# full system dependencies
RUN apk --update --no-cache add \
    build-base \
    gcc \
    git \
    linux-headers \
    make \
    postgresql-client \
    postgresql-dev \
    tzdata \
    vips \
    yarn \
    yaml-dev \
    && rm -rf /var/cache/apk/*

# bundle
WORKDIR /verkel
COPY Gemfile ./Gemfile
COPY Gemfile.lock ./Gemfile.lock
RUN bundle config set --local without 'development test'
RUN bundle config set --local deployment 'true'
RUN bundle install --jobs 20 --retry 5

# yarn
COPY package.json yarn.lock ./
RUN yarn install --check-files

# app & assets
COPY . ./
RUN RAILS_ENV=production SECRET_KEY_BASE=0 bundle exec rails assets:precompile
# Propshaft does not compress; Rails serves the .gz files next to the assets
RUN find public/assets -type f \( -name '*.js' -o -name '*.css' -o -name '*.svg' \) -exec gzip -k9 {} +
RUN rm -rf node_modules
RUN rm -rf tmp/* && mkdir tmp/pids
RUN rm -rf vendor/bundle/ruby/*/cache


FROM ruby:4.1.0-alpine

# system dependencies without stuff needed to build native extensions
RUN apk --update --no-cache add \
    postgresql-client \
    tzdata \
    vips \
    && rm -rf /var/cache/apk/*

WORKDIR /verkel
ENV RAILS_ENV=production
ENV RAILS_LOG_TO_STDOUT=1

COPY --from=builder /verkel /verkel
RUN bundle config --local path vendor/bundle
RUN bundle config --local without development:test:assets

# update system for security
RUN apk --update --no-cache upgrade && rm -rf /var/cache/apk/*

EXPOSE 3000

RUN chmod +x bin/docker-entrypoint.sh

ENTRYPOINT ["bin/docker-entrypoint.sh"]
CMD ["bundle", "exec", "puma", "-C", "config/puma.rb"]