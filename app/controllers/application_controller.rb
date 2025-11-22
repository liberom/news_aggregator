require 'ostruct'

class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  def pagy(collection, **options)
    limit = options[:items] || options[:limit] || 12
    page = (params[:page] || 1).to_i
    offset = (page - 1) * limit
    total = collection.count
    paginated_items = collection.offset(offset).limit(limit)

    # Return a simple paginated response
    [OpenStruct.new(page: page, limit: limit, offset: offset, total: total, last_page: (total.to_f / limit).ceil), paginated_items]
  end
end
