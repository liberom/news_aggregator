# News Aggregator

A Rails 7 news aggregation application that allows users to browse, filter, and organize news articles by political leaning, country, and category. Features custom feeds, article saving, and RSS feed publishing.

## Features

- **Multi-Source News Aggregation**: Aggregates news from NewsAPI across multiple countries
- **Political Leaning Filtering**: Classify sources as left, center, or right-leaning
- **Custom Feeds**: Create personalized news feeds based on categories, countries, keywords, and political leanings
- **Article Management**: Save articles for later reading
- **RSS Publishing**: Subscribe to feeds via RSS readers
- **User Preferences**: Customize default news preferences
- **Responsive UI**: Bootstrap 5 with modern design

## Tech Stack

- **Framework**: Rails 7.2.3
- **Ruby Version**: 3.3.5
- **Database**: PostgreSQL (production), SQLite (development)
- **Frontend**: Bootstrap 5, Stimulus JS, Turbo
- **Background Jobs**: Sidekiq
- **API Integration**: NewsAPI (free tier)

## Getting Started

### Prerequisites

- Ruby 3.3.5
- Rails 7.2.3
- PostgreSQL (for production)
- Node.js 18+

### Local Development Setup

1. **Clone and install**:
   ```bash
   cd news_aggregator
   bundle install
   npm install
   ```

2. **Configure NewsAPI credentials**:
   ```bash
   EDITOR=nano rails credentials:edit
   ```
   Add:
   ```yaml
   news_api_key: your_newsapi_key_here
   ```
   Get your free key at https://newsapi.org

3. **Setup database**:
   ```bash
   rails db:create
   rails db:migrate
   ```

4. **Run development server**:
   ```bash
   bin/dev
   ```
   Visit http://localhost:3000

## Deployment to Render

### Quick Start

1. Push code to GitHub
2. Go to https://dashboard.render.com
3. Create new Web Service from GitHub repo
4. Render will auto-detect it's a Rails app
5. Set environment variable: `NEWS_API_KEY=your_key`
6. Deploy

### Configuration Files

- `render.yaml` - Render-specific configuration
- `Procfile` - Web/worker/release commands

## Key Files & Locations

### Models
- `app/models/user.rb` - User with Devise authentication
- `app/models/article.rb` - News articles with political leaning enum
- `app/models/feed.rb` - Custom feeds with filtering
- `app/models/feed_preference.rb` - User preferences

### Controllers
- `app/controllers/dashboard/` - Authenticated user interface
- `app/controllers/feeds_controller.rb` - RSS feed endpoint
- `app/controllers/home_controller.rb` - Public homepage

### Services
- `app/services/news_api_service.rb` - NewsAPI integration with source classification

### Jobs
- `app/jobs/fetch_news_job.rb` - Background job for fetching articles

### Views
- `app/views/dashboard/` - User dashboard and feeds
- `app/views/feeds/show.rss.builder` - RSS feed template

## Usage

### Creating a Feed

1. Go to Dashboard → Feeds → Create New Feed
2. Configure:
   - Name
   - Category (optional)
   - Country (optional)
   - Keyword search (optional)
   - Political leaning preferences
3. Save

### Saving Articles

- Click "Save" on article cards
- Unsave from your saved articles list

### RSS Subscribe

Each feed has an RSS endpoint: `/feeds/{id}/rss`

## Database Schema

- **users**: Devise user accounts
- **articles**: News articles with political leaning and country
- **feeds**: Custom feeds with filtering rules
- **feed_preferences**: User's homepage preferences

## Political Leanings

Sources are classified as:
- **Left**: CNN, MSNBC, The Guardian, Huffpost, Vox
- **Center**: BBC, Reuters, AP, Bloomberg, Politico
- **Right**: Fox News, WSJ, National Review, Breitbart

## API Endpoints

- `GET /api/v1/articles` - List articles
- `POST /api/v1/articles/{id}/save` - Save article
- `GET /api/v1/feeds` - List feeds
- `POST /api/v1/feeds` - Create feed
- `GET /api/v1/preferences` - Get preferences
- `GET /feeds/{id}/rss` - RSS feed
