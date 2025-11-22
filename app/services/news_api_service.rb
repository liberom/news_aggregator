class NewsApiService
  include HTTParty
  base_uri 'https://newsapi.org/v2'

  VALID_CATEGORIES = %w[business entertainment general health science sports technology].freeze
  COUNTRY_CODES = {
    'us' => 'United States',
    'gb' => 'United Kingdom',
    'ca' => 'Canada',
    'au' => 'Australia',
    'de' => 'Germany',
    'fr' => 'France',
    'in' => 'India',
    'jp' => 'Japan',
    'ru' => 'Russia',
    'br' => 'Brazil'
  }.freeze

  # Political leaning classification for news sources
  SOURCE_POLITICAL_LEANING = {
    # Left-leaning sources
    'cnn' => :left, 'bbc-news' => :center, 'the-guardian' => :left,
    'nbc-news' => :left, 'cbs-news' => :center, 'abc-news' => :center,
    'msnbc' => :left, 'huffpost' => :left, 'vox' => :left,
    'politico' => :center, 'axios' => :center, 'associated-press' => :center,
    'reuters' => :center, 'bloomberg' => :center,
    # Right-leaning sources
    'fox-news' => :right, 'the-wall-street-journal' => :right,
    'breitbart-news' => :right, 'national-review' => :right,
    'the-economist' => :center, 'financial-times' => :center,
    'the-new-york-times' => :left, 'the-washington-post' => :left,
    'the-telegraph' => :right, 'the-times' => :right,
    'usa-today' => :center, 'time' => :center, 'newsweek' => :center
  }.freeze

  def initialize(api_key = nil)
    @api_key = api_key || Rails.application.credentials.news_api_key
  end

  def fetch_articles_by_category(category, language = 'en', page = 1)
    return [] unless VALID_CATEGORIES.include?(category)

    response = self.class.get('/top-headlines', query: {
      category: category,
      language: language,
      page: page,
      pageSize: 20,
      apiKey: @api_key
    })

    parse_response(response)
  end

  def fetch_articles_by_country(country_code, page = 1)
    return [] unless COUNTRY_CODES.key?(country_code)

    response = self.class.get('/top-headlines', query: {
      country: country_code,
      page: page,
      pageSize: 20,
      apiKey: @api_key
    })

    parse_response(response, country_code)
  end

  def search_articles(query, language = 'en', sort_by = 'publishedAt', page = 1)
    response = self.class.get('/everything', query: {
      q: query,
      language: language,
      sortBy: sort_by,
      page: page,
      pageSize: 20,
      apiKey: @api_key
    })

    parse_response(response)
  end

  def search_articles_with_filters(query, filters = {})
    query_params = {
      q: query,
      language: filters[:language] || 'en',
      sortBy: filters[:sort_by] || 'publishedAt',
      page: filters[:page] || 1,
      pageSize: 20,
      apiKey: @api_key
    }

    query_params[:from] = filters[:from_date] if filters[:from_date]
    query_params[:to] = filters[:to_date] if filters[:to_date]

    response = self.class.get('/everything', query: query_params)
    parse_response(response)
  end

  private

  def parse_response(response, country = nil)
    # HTTParty returns a Response object, convert to hash
    data = response.is_a?(Hash) ? response : response.parsed_response

    unless data.is_a?(Hash)
      Rails.logger.error("NewsAPI returned non-hash response: #{data.inspect}")
      return []
    end

    if data['status'] != 'ok'
      Rails.logger.error("NewsAPI error: #{data['message']} (Code: #{data['code']})")
      return []
    end

    data['articles'].map do |article|
      {
        title: article['title'],
        description: article['description'],
        content: article['content'],
        url: article['url'],
        image_url: article['urlToImage'],
        source: article.dig('source', 'name'),
        author: article['author'],
        published_at: article['publishedAt'],
        political_leaning: classify_source(article.dig('source', 'id')),
        country: country || detect_country(article.dig('source', 'name'))
      }
    end
  end

  def classify_source(source_id)
    SOURCE_POLITICAL_LEANING.fetch(source_id, :center)
  end

  def detect_country(source_name)
    return 'us' unless source_name

    case source_name.downcase
    when /bbc|telegraph|times|independent|guardian/
      'gb'
    when /cbc|globe|national post/
      'ca'
    when /france|le monde|figaro/
      'fr'
    when /der spiegel|deutsche|dw/
      'de'
    when /express|times of india|hindustan/
      'in'
    when /japan times|nikkei|asahi/
      'jp'
    when /tass|russia|interfax/
      'ru'
    when /folha|globo|estado|brasil/
      'br'
    when /abc\.net|guardian australia|sydney morning/
      'au'
    else
      'us'
    end
  end
end
