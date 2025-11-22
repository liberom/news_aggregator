xml.instruct! :xml, version: '1.0'
xml.rss(version: '2.0',
        'xmlns:content' => 'http://purl.org/rss/1.0/modules/content/',
        'xmlns:atom' => 'http://www.w3.org/2005/Atom') do
  xml.channel do
    xml.title @feed.name
    xml.description "News feed: #{@feed.name}"
    xml.link feed_url(@feed, format: :html)
    xml.language 'en-us'
    xml.lastBuildDate Time.current.rfc2822

    @feed.articles.recent.limit(50).each do |article|
      xml.item do
        xml.title article.title
        xml.description article.description
        xml.link article.url
        xml.guid article.url
        xml.pubDate article.published_at.rfc2822
        xml.author article.author || article.source
        xml.source article.source

        xml.category do
          xml.text! article.political_leaning.humanize
        end

        xml.category do
          xml.text! article.country.upcase
        end

        if article.image_url
          xml.enclosure(url: article.image_url,
                        type: 'image/jpeg',
                        length: '0')
        end

        xml.content :encoded do
          xml.cdata! %{
            <p>#{article.description}</p>
            <p>#{article.content}</p>
            <p><strong>Political Leaning:</strong> #{article.political_leaning.humanize}</p>
            <p><strong>Country:</strong> #{article.country.upcase}</p>
            <p><strong>Source:</strong> #{article.source}</p>
            <a href="#{article.url}">Read Full Article</a>
          }
        end
      end
    end
  end
end
