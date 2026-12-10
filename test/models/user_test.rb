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
end
