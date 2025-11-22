# News Aggregator - Deployment Guide

## Deployment to Render

This guide walks you through deploying the News Aggregator to Render.

### Prerequisites

- GitHub account with the repository pushed
- Render account (free tier available)
- NewsAPI API key (get free tier at https://newsapi.org)

### Step-by-Step Deployment

#### 1. Prepare Your Repository

Make sure your code is pushed to GitHub:

```bash
git add .
git commit -m "Initial News Aggregator commit"
git branch -M main
git remote add origin https://github.com/yourusername/news_aggregator.git
git push -u origin main
```

#### 2. Create Render Web Service

1. Go to https://dashboard.render.com
2. Click **"New +"** button
3. Select **"Web Service"**
4. Connect your GitHub account if not already connected
5. Select the `news_aggregator` repository
6. Configure:
   - **Name**: `news-aggregator` (or your preferred name)
   - **Environment**: `Ruby`
   - **Region**: Select closest to your users
   - **Branch**: `main`
   - **Build Command**: Leave blank (Render will auto-detect)
   - **Start Command**: `bundle exec puma -t 5:5 -w 1 -b tcp://0.0.0.0:$PORT`
   - **Plan**: Start with `Free` for testing, upgrade to `Standard` for production

#### 3. Create PostgreSQL Database

1. Click **"New +"** again
2. Select **"PostgreSQL"**
3. Configure:
   - **Name**: `news-aggregator-db`
   - **Database**: `news_aggregator_production`
   - **User**: `news_aggregator`
   - **Region**: Same as web service
   - **Plan**: `Free` tier is fine for starting

#### 4. Create Redis (Optional, for Sidekiq)

For background job processing:

1. Click **"New +"**
2. Select **"Redis"**
3. Configure:
   - **Name**: `news-aggregator-redis`
   - **Region**: Same as web service
   - **Plan**: `Free` tier

#### 5. Configure Environment Variables

On your Web Service settings page, add:

```
NEWS_API_KEY=your_newsapi_key_here
RAILS_ENV=production
RAILS_LOG_TO_STDOUT=true
DATABASE_URL=<auto-filled when database created>
REDIS_URL=<auto-filled when Redis created>
SECRET_KEY_BASE=<generate with: rails secret>
```

**Important**: Generate a SECRET_KEY_BASE locally:
```bash
rails secret
```
Copy the output and paste into Render dashboard.

#### 6. Link Database to Web Service

In the Web Service settings:

1. Go to **"Environment"** tab
2. Add reference to the database (Render does this automatically if database is in same account)
3. The `DATABASE_URL` should auto-populate

#### 7. Deploy

1. Click the **"Deploy"** button
2. Watch the build process in the logs
3. Once deployed, click the URL to test

### Post-Deployment Setup

Once the app is live:

1. **Create admin user**:
   ```bash
   # On Render shell
   rails console
   User.create(email: 'admin@example.com', password: 'securepassword123', password_confirmation: 'securepassword123')
   ```

2. **Fetch initial articles**:
   ```bash
   FetchNewsJob.perform_now(user.id)
   ```

### Troubleshooting Deployment

#### Build Fails with CSS Error

If the build fails with CSS bundling errors:

1. Check `cssbundling-rails` is in Gemfile
2. Ensure `render.yaml` doesn't have incorrect build command
3. Check the build logs for specific errors

**Solution**: Remove the `build:css` task from precompile if it's causing issues:

```ruby
# config/initializers/assets.rb
# Comment out CSS build if having issues
```

#### Database Migration Fails

If migrations fail:

1. Check `RAILS_ENV=production` is set
2. Verify `DATABASE_URL` is correct
3. Check logs for specific migration errors

**Solution**: Manually run migrations:
```bash
# Via Render shell
rails db:migrate RAILS_ENV=production
```

#### No Articles Appearing

If no articles load:

1. **Check NewsAPI key**: Verify it's valid and has free tier available
2. **Run FetchNewsJob manually**:
   ```bash
   # Via Render shell
   rails runner "FetchNewsJob.perform_now"
   ```
3. **Check API quota**: Visit https://newsapi.org/account to see usage

### Monitoring & Maintenance

#### View Logs

1. Go to Web Service dashboard
2. Click **"Logs"** tab
3. See real-time application logs

#### Scale Up

When traffic increases:

1. Upgrade **Plan** from Free → Standard → Pro
2. Adjust **Python Workers** or **Node Count** as needed
3. Consider upgrading database

#### Backup Database

Regular backups are important:

1. Enable **"Automated Backups"** in PostgreSQL settings
2. Set retention to at least 7 days
3. Can restore from backup if needed

### Custom Domain

1. Go to Web Service → **Settings**
2. Under **"Custom Domain"**, add your domain
3. Update DNS records to point to Render
4. Enable free SSL certificate

### Scheduled Jobs

To run FetchNewsJob periodically:

1. Create a **Cron Job** on Render:
   - Click **"New +"**
   - Select **"Cron Job"**
   - Configure:
     - **Name**: `news-fetcher`
     - **Command**: `rails runner "FetchNewsJob.perform_now"`
     - **Schedule**: `0 * * * *` (every hour)

### Security Checklist

- [ ] Change default admin credentials
- [ ] Enable HTTPS (automatic with Render)
- [ ] Set strong SECRET_KEY_BASE
- [ ] Never commit credentials to GitHub
- [ ] Use environment variables for all secrets
- [ ] Enable database backups
- [ ] Monitor error logs regularly
- [ ] Keep gems updated (`bundle outdated`)

### Cost Estimation

**Free Tier** (suitable for testing):
- Web Service: Free (512MB RAM, auto-sleep)
- PostgreSQL: Free (0.5 GB storage)
- Redis: Free (0.25 GB)
- **Total**: $0/month

**Standard Tier** (recommended for production):
- Web Service: $12/month
- PostgreSQL: $9/month
- Redis: $3/month
- **Total**: $24/month

### Rollback to Previous Version

If you need to rollback:

1. Go to Web Service → **Deployments**
2. Find the previous successful deployment
3. Click **"Deploy"** on that version
4. Render will re-run that build

### Useful Commands

Run these via Render Shell:

```bash
# Check Rails environment
rails env

# Create user
rails console
User.create(email: 'user@example.com', password: 'password123')

# Fetch news for specific user
rails runner "FetchNewsJob.perform_now(1)"

# Check database
rails dbconsole

# Clear cache
rails cache:clear
```

### Support

- **Render Docs**: https://render.com/docs
- **Rails Guides**: https://guides.rubyonrails.org
- **NewsAPI Docs**: https://newsapi.org/docs
- **Issue Tracker**: Check GitHub for reported issues

---

**Last Updated**: November 2025
