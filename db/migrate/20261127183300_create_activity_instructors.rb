class CreateActivityInstructors < ActiveRecord::Migration[8.1]
  def change
    create_table :activity_instructors, id: :uuid do |t|
      t.references :activity_availability, null: false, foreign_key: true, type: :uuid
      t.references :user, null: false, foreign_key: true, type: :uuid

      t.timestamps
    end
    add_index :activity_instructors, [:activity_availability_id, :user_id], unique: true, name: "index_activity_instructors_on_availability_and_user"
  end
end
