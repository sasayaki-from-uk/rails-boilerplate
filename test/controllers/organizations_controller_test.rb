require "test_helper"

class OrganizationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    sign_in_as(@user)
  end

  test "should get index" do
    get organizations_url
    assert_response :success
    assert_select "h1", "Your Organizations"
  end

  test "should get new" do
    get new_organization_url
    assert_response :success
  end

  test "should create organization" do
    assert_difference -> { Organization.count }, 1 do
      post organizations_url, params: { organization: { name: "New Enterprise" } }
    end

    org = Organization.last
    assert_equal "New Enterprise", org.name
    assert org.owner?(@user)
    assert_redirected_to root_url
  end

  test "should switch active organization" do
    org_two = organizations(:personal_one)
    post switch_organization_url(org_two)

    assert_redirected_to root_url
    assert_equal org_two.id, session[:organization_id]
  end

  test "should update organization when admin" do
    org = organizations(:one)
    patch organization_url(org), params: { organization: { name: "Acme Updated" } }

    assert_redirected_to edit_organization_url(org)
    assert_equal "Acme Updated", org.reload.name
  end

  test "should prevent non-admin from updating organization" do
    sign_in_as(users(:two))
    org = organizations(:one) # user two is only member

    patch organization_url(org), params: { organization: { name: "Hacked Name" } }
    assert_redirected_to root_url
    assert_not_equal "Hacked Name", org.reload.name
  end
end

