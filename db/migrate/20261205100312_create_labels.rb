class CreateLabels < ActiveRecord::Migration[8.1]
  def change
    # Labels are shared by everyone; each user attaches them to their own favorites.
    create_table :labels do |t|
      t.string :name, null: false
      t.references :user, foreign_key: { on_delete: :nullify } # who created it
      t.timestamps
    end
    add_index :labels, "lower(name)", unique: true, name: "index_labels_on_lower_name"

    create_table :rating_labels do |t|
      t.references :rating, null: false, foreign_key: { on_delete: :cascade }, index: false
      t.references :label, null: false, foreign_key: { on_delete: :cascade }
    end
    add_index :rating_labels, %i[rating_id label_id], unique: true
  end
end
