class CreateFeeds < ActiveRecord::Migration[7.2]
  def change
    create_table :feeds do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name
      t.string :query
      t.string :category
      t.string :country
      t.boolean :include_left
      t.boolean :include_center
      t.boolean :include_right
      t.boolean :is_default

    end
  end
end
