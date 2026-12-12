require "test_helper"

class PostsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @post = posts(:one)
    sign_in_as(@user)
    post switch_organization_url(@post.organization)
  end

  test "should get index" do
    get posts_url
    assert_response :success
    assert_includes response.body, @post.title
  end

  test "should get new" do
    get new_post_url
    assert_response :success
  end

  test "should create post" do
  test "should create post scoped to current organization" do
    assert_difference("Post.count") do
      post posts_url, params: { post: { content: @post.content, title: @post.title } }
      post posts_url, params: { post: { content: "New content", title: "New Title" } }
    end

    assert_redirected_to post_url(Post.last)
    created_post = Post.last
    assert_equal @post.organization, created_post.organization
    assert_redirected_to post_url(created_post)
  end

  test "should show post" do
    get post_url(@post)
    assert_response :success
  end

  test "should get edit" do
    get edit_post_url(@post)
    assert_response :success
  end

  test "should update post" do
    patch post_url(@post), params: { post: { content: @post.content, title: @post.title } }
    assert_redirected_to post_url(@post)
  end

  test "should destroy post" do
    assert_difference("Post.count", -1) do
      delete post_url(@post)
    end

    assert_redirected_to posts_url
  end
end
