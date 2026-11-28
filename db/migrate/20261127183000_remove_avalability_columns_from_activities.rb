class RemoveAvalabilityColumnsFromActivities < ActiveRecord::Migration[8.1]
  def change
    remove_column :activities, :avalability_start, :date
    remove_column :activities, :availability_end, :date
  end
end
