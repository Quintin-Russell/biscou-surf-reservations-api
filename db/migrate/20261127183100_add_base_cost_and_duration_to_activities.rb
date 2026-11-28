class AddBaseCostAndDurationToActivities < ActiveRecord::Migration[8.1]
  def change
    add_column :activities, :base_cost, :decimal, precision: 8, scale: 2, null: false
    add_column :activities, :duration, :decimal, precision: 5, scale: 2, null: false
  end
end
