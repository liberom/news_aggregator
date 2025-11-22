# News Aggregator - Quick Start Guide

Get up and running with News Aggregator in 5 minutes!

## Local Development Setup

### 1. Clone & Install (1 minute)

```bash
cd news_aggregator
bundle install
npm install
```

### 2. Setup Database (1 minute)

```bash
rails db:create
rails db:migrate
```

### 3. Add NewsAPI Key (1 minute)

Get your **free API key** at: https://newsapi.org

Edit credentials:
```bash
EDITOR=nano rails credentials:edit
```

Add this line:
```yaml
news_api_key: your_key_here
```

Exit (`Ctrl+X`, then `Y`, then `Enter`)

### 4. Start the Server (instant)

```bash
bin/dev
```

Visit: http://localhost:3000

## Using the App

### Create Your Account

1. Click **"Sign Up"**
2. Enter email and password
3. Click **"Create Account"**
4. You're automatically logged in!

### Set Your Preferences

1. Go to **Preferences** (top right menu)
2. Choose which political leanings to see
3. Select news categories you care about
4. Choose countries
5. Click **"Save Preferences"**

### Create a Custom Feed

1. Click **"Feeds"** → **"Create New Feed"**
2. Give it a name (e.g., "Technology News")
3. Optional: Pick a category, country, or keyword
4. Choose political leanings
5. Click **"Create Feed"**

### Read News

1. Go to **Dashboard**
2. Scroll through articles
3. See political leaning and country badges
4. Click **"Read Full Article"** to visit source
5. Click **"Save"** to keep articles

### Subscribe via RSS

1. Go to **"Feeds"**
2. Click **"RSS Feed"** on any feed
3. Copy the URL
4. Paste in Feedly, Apple News, or any RSS reader

## Need Help?

- **Setup issues?** Check `README.md`
- **Deploying?** Read `DEPLOYMENT.md`
- **Project details?** See `PROJECT_SUMMARY.md`
- **Full docs?** Open `README.md`

## Common Tasks

### Refresh News

```bash
# In Rails console
rails c
FetchNewsJob.perform_now(User.first.id)
```

### Create User via Console

```bash
rails c
User.create(email: 'test@example.com', password: 'password123', password_confirmation: 'password123')
```

### View Database

```bash
rails dbconsole
```

### Check Logs

```bash
tail -f log/development.log
```

### Reset Database

```bash
rails db:reset
# Re-runs: drop, create, migrate, seed
```

## Keyboard Shortcuts

- `Ctrl+C` - Stop Rails server
- `Ctrl+L` - Clear terminal

## Tips & Tricks

1. **Find News Faster**: Use keyword search in custom feeds
2. **Multiple Perspectives**: Create feeds for each leaning
3. **Save for Later**: Build reading lists by country/category
4. **RSS Subscribe**: Get updates without visiting the site
5. **Balanced View**: Set all leanings to "true" for diverse sources

## Troubleshooting

### Port 3000 Already In Use?

```bash
lsof -ti:3000 | xargs kill -9
```

Then start server again.

### Database Error?

```bash
rails db:drop db:create db:migrate
```

### CSS Not Loading?

```bash
npm run build:css
```

### NewsAPI Returns No Results?

1. Check your API key is correct
2. Visit https://newsapi.org to verify account
3. Check usage quota (free tier = 100 requests/day)

## Deployment (Next Steps)

Once you're happy with the app locally:

1. Push to GitHub
2. Follow `DEPLOYMENT.md`
3. Deploy to Render
4. Share your app with friends!

## Feature Overview

| Feature | How to Use |
|---------|-----------|
| **Browse News** | Dashboard home |
| **Filter by Leaning** | Click buttons or use Preferences |
| **Save Articles** | Click "Save" on any article |
| **Create Feeds** | Feeds → Create New Feed |
| **RSS Subscribe** | Feeds → RSS Feed (copy URL) |
| **View Saved** | Dashboard → filter saved articles |
| **Manage Feeds** | Feeds → Edit/Delete |
| **Change Preferences** | Preferences menu |

## File Structure (What's What)

```
news_aggregator/
├── app/          ← All your app code
├── config/       ← Configuration files
├── db/           ← Database setup
├── README.md     ← Full documentation
├── DEPLOYMENT.md ← How to deploy
└── bin/dev       ← Start development server
```

---

**Ready to start?**

```bash
bin/dev
```

Then visit http://localhost:3000

Happy aggregating! 📰
