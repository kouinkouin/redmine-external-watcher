# frozen_string_literal: true

class CreateExternalWatchers < ActiveRecord::Migration[8.0]
  def change
    create_table :external_watchers do |t|
      t.integer :issue_id, null: false
      t.string :email, null: false
      t.timestamps
    end
    add_index :external_watchers, [:issue_id, :email], unique: true
  end
end
