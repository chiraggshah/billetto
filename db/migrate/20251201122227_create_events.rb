class CreateEvents < ActiveRecord::Migration[7.2]
  def change
    create_table :events do |t|
      t.string :billetto_id, null: false, index: { unique: true }
      t.string :title, null: false, index: true
      t.text :description
      t.string :state, default: 'draft', null: false
      t.string :image_link

      t.datetime :starts_at, null: false
      t.datetime :ends_at

      t.timestamps
    end
  end
end
