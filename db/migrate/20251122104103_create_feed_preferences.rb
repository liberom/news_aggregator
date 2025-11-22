class CreateFeedPreferences < ActiveRecord::Migration[7.2]
  def change
    create_table :feed_preferences do |t|
      t.references :user, null: false, foreign_key: true
      t.boolean :include_left
      t.boolean :include_center
      t.boolean :include_right
      t.text :categories
      t.text :countries

    end
  end
end
