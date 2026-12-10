class CreateSelfAssignmentBans < ActiveRecord::Migration[5.0]
  def up
    execute <<-SQL
      INSERT INTO assignment_bans (user_id, assigned_to_id, created_at, updated_at)
      SELECT users.id, users.id, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
      FROM users
      WHERE NOT EXISTS (
        SELECT 1
        FROM assignment_bans
        WHERE assignment_bans.user_id = users.id
          AND assignment_bans.assigned_to_id = users.id
      )
    SQL
  end

  def down
    execute "DELETE FROM assignment_bans WHERE user_id = assigned_to_id"
  end
end
