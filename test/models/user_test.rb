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

  test "new user is banned from gifting themselves" do
    user = User.create!(:email => 'selfban@user.com', :password => 'password', :password_confirmation => 'password')
    assert user.assignment_bans.exists?(:assigned_to_id => user.id)
  end

  test "self ban cannot be removed" do
    user = User.create!(:email => 'selfban@user.com', :password => 'password', :password_confirmation => 'password')
    ban = user.assignment_bans.find_by(:assigned_to_id => user.id)
    ban.destroy
    assert AssignmentBan.exists?(ban.id)
  end
end
