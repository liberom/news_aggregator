web: bundle exec puma -t 5:5 -w 1 -b tcp://0.0.0.0:$PORT
worker: bundle exec sidekiq -e production -c 5
release: bundle exec rails db:migrate
