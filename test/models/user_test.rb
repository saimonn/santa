require 'test_helper'

class UserTest < ActiveSupport::TestCase
  test "a user requires an email" do
    user = User.new(:password => 'password', :password_confirmation => 'password')
    assert_not user.valid?
  end

  test "a user requires a unique email" do
    user = User.new(:email => users(:one).email, :password => 'password', :password_confirmation => 'password')
    assert_not user.valid?
  end

  test "a user has assignments" do
    assert_equal 3, users(:one).assignments.count
  end

  test "a user has ideas" do
    assert_equal 3, users(:one).ideas.count
  end

  test "a user has assignment bans" do
    assert_equal 1, users(:one).assignment_bans.count
  end

  test "banned user ids include the user themselves" do
    assert_includes users(:one).banned_user_ids, users(:one).id
  end

  test "banned user ids add and remove assignment bans while keeping the self ban" do
    user = users(:one)

    user.banned_user_ids = [user.id, users(:two).id]
    user.save!
    assert_equal [user.id, users(:two).id].sort, user.assignment_bans.pluck(:assigned_to_id).sort

    user.banned_user_ids = []
    user.save!
    assert_equal [user.id], user.assignment_bans.pluck(:assigned_to_id)
  end

  test "new user is banned from gifting themselves" do
    user = User.create!(:email => 'selfban@user.com', :password => 'password', :password_confirmation => 'password')
    assert user.assignment_bans.exists?(:assigned_to_id => user.id)
  end

  test "banned user ids can be set on a new user" do
    user = User.new(:email => 'banned@user.com', :password => 'password', :password_confirmation => 'password')
    user.banned_user_ids = [users(:one).id]
    user.save!

    assert_equal [user.id, users(:one).id].sort, user.assignment_bans.pluck(:assigned_to_id).sort
  end

  test "self ban cannot be removed" do
    user = User.create!(:email => 'selfban@user.com', :password => 'password', :password_confirmation => 'password')
    ban = user.assignment_bans.find_by(:assigned_to_id => user.id)
    ban.destroy
    assert AssignmentBan.exists?(ban.id)
  end
end
