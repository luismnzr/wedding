class CreateRsvps < ActiveRecord::Migration[7.2]
  def change
    create_table :rsvps do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.boolean :attending, null: false
      t.integer :party_size, null: false, default: 1
      t.text :dietary_notes
      t.text :message
      t.datetime :responded_at, null: false

      t.timestamps
    end

    add_index :rsvps, :attending
  end
end
