require 'test_helper'

class AssignmentBanTest < ActiveSupport::TestCase
  test "a ban belongs to the user who owns it" do
    ban = assignment_bans(:one)
    assert_equal users(:one), ban.user
  end

  test "a ban points at the user who cannot be assigned" do
    ban = assignment_bans(:one)
    assert_equal users(:one), ban.assigned_to
  end

  test "a user can ban another user" do
    ban = AssignmentBan.new(:user => users(:one), :assigned_to => users(:two))
    assert ban.save
  end

  test "a user cannot ban the same user twice" do
    ban = AssignmentBan.new(:user => users(:one), :assigned_to => users(:two))
    assert ban.save

    duplicate = AssignmentBan.new(:user => users(:one), :assigned_to => users(:two))
    assert_not duplicate.save
  end
end
