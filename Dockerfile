FROM ruby:2.3

RUN sed -i \
        -e 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g' \
        -e 's|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' \
        -e '/stretch-updates/d' \
        /etc/apt/sources.list \
    && apt-get update -o Acquire::Check-Valid-Until=false \
    && apt-get install -y --no-install-recommends --allow-unauthenticated \
        libsqlite3-dev nodejs sqlite3 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /usr/src/app
COPY Gemfile* ./
RUN gem install bundler -v 1.17.3 --no-document \
    && bundle install --jobs 4 --retry 3
COPY . .

EXPOSE 3000
CMD rails db:create db:migrate && rails assets:precompile && rails server -b 0.0.0.0
