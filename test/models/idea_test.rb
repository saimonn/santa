require 'test_helper'

class IdeaTest < ActiveSupport::TestCase
  test "an idea requires a name" do
    idea = Idea.new(:user => users(:one), :created_by => users(:two))
    assert_not idea.valid?
  end

  test "an idea belongs to the user it is for" do
    idea = ideas(:one)
    assert_equal users(:one), idea.user
  end

  test "an idea tracks who created it" do
    idea = ideas(:two)
    assert_equal users(:two), idea.created_by
  end

  test "ideas are not private by default" do
    idea = Idea.new
    assert_equal false, idea.private
  end
end
