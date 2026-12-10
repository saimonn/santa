require 'test_helper'

class UserJourneyTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @user = users(:one)
    sign_in @user
  end

  test "a user can browse the user list and open a profile" do
    get users_url
    assert_response :success
    assert_select 'a[href=?]', user_path(users(:two))

    get user_url(users(:two))
    assert_response :success
    assert_select '.profile-name', text: users(:two).first_name
  end

  test "a user sees public ideas for another user but not private ideas" do
    get user_ideas_url(users(:two))
    assert_response :success
    assert_select 'p', :text => /idea three/
    assert_select 'p', :text => /idea five/
    assert_select 'p', :text => /idea six/, :count => 0
  end

  test "a user cannot open another user's current assignment" do
    assert_raises(ActionController::RoutingError) do
      get user_assignment_url(users(:two), Time.zone.now.year)
    end
  end
end
