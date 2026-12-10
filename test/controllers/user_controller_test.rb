require 'test_helper'

class UserControllerTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:one)
  end

  test "signed out users are redirected to sign in" do
    get users_url
    assert_redirected_to new_user_session_url
  end

  test "signed in users can see all users" do
    sign_in @user
    get users_url
    assert_response :success
    assert_select 'a[href=?]', user_path(users(:two))
  end

  test "signed in users can see a profile" do
    sign_in @user
    get user_url(users(:two))
    assert_response :success
    assert_select '.profile-name', text: users(:two).first_name
  end

  test "the root path shows the signed in user's profile" do
    sign_in @user
    get root_url
    assert_response :success
    assert_select '.profile-name', text: @user.first_name
  end
end
