class CreateArticles < ActiveRecord::Migration[7.2]
  def change
    create_table :articles do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title
      t.text :description
      t.text :content
      t.string :source
      t.string :url
      t.string :image_url
      t.datetime :published_at
      t.string :author
      t.string :country
      t.integer :political_leaning
      t.datetime :saved_at

    end
  end
end
