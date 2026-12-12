require "test_helper"

class PostTest < ActiveSupport::TestCase
  # test "the truth" do
  #   assert true
  # end
  
  test "should not save post without title" do
    post = Post.new
    post.content = "test"
    assert_not post.save, "Saved post without title"
  end
  test "should not save post without content" do
    post = Post.new
    post.title = "test"
    assert_not post.save, "Saved post without content"
  end
end
