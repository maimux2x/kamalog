class CreateCoverPhotos < ActiveRecord::Migration[8.1]
  def change
    create_table :cover_photos do |t|
      t.references :piece, foreign_key: true, null: false
      t.references :photo, foreign_key: true, null: false

      t.integer :position, null: false

      t.timestamps

      t.index [:piece_id, :position], unique: true
    end
  end
end
