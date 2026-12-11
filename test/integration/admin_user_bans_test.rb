require 'test_helper'

class AdminUserBansTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = AdminUser.create!(
      :email => 'admin@example.com',
      :password => 'password',
      :password_confirmation => 'password'
    )
    sign_in @admin
  end

  test "admin user form shows every ban as a checkbox" do
    user = users(:one)

    get edit_admin_user_path(user)

    assert_response :success
    assert_select 'label', /This user should avoid gifting these users:/
    User.find_each do |other|
      assert_select "input[type='checkbox'][name='user[banned_user_ids][]'][value='#{other.id}']"
    end
    assert_select "input[type='checkbox'][name='user[banned_user_ids][]'][value='#{user.id}'][checked]"
  end

  test "admin can update bans while keeping the self ban" do
    user = users(:one)

    patch admin_user_path(user), :params => {
      :user => { :banned_user_ids => [user.id, users(:two).id] }
    }

    assert_redirected_to admin_user_path(user)
    assert_equal [user.id, users(:two).id].sort, user.assignment_bans.reload.pluck(:assigned_to_id).sort
  end
end
