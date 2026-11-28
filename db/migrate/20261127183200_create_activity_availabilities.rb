class CreateActivityAvailabilities < ActiveRecord::Migration[8.1]
  def change
    create_table :activity_availabilities, id: :uuid do |t|
      t.references :activity, null: false, foreign_key: true, type: :uuid
      t.date :start_date, null: false
      t.date :end_date, null: false
      t.decimal :cost, precision: 8, scale: 2, null: false

      t.timestamps
    end
  end
end
