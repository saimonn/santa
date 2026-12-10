class AssignmentBan < ApplicationRecord
  belongs_to :user
  belongs_to :assigned_to, :class_name => "User"

  validates :assigned_to_id, :uniqueness => { :scope => :user_id }

  before_destroy :prevent_self_ban_destroy

  private
    def prevent_self_ban_destroy
      throw :abort if user_id == assigned_to_id
    end
end
