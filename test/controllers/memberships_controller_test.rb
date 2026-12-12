require "test_helper"

class MembershipsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @org = organizations(:one)
    sign_in_as(@user)
  end

  test "should get index" do
    get organization_memberships_url(@org)
    assert_response :success
    assert_select "h1", "Team Members"
  end

  test "admin can update member role" do
    membership = memberships(:membership_two_acme) # user two

    patch organization_membership_url(@org, membership), params: { membership: { role: "admin" } }
    assert_redirected_to organization_memberships_url(@org)
    assert_equal "admin", membership.reload.role
  end

  test "admin can remove a member" do
    membership = memberships(:membership_two_acme)

    assert_difference -> { @org.memberships.count }, -1 do
      delete organization_membership_url(@org, membership)
    end

    assert_redirected_to organization_memberships_url(@org)
  end

  test "non-admin cannot change roles" do
    sign_in_as(users(:two))
    membership = memberships(:membership_one_acme)

    patch organization_membership_url(@org, membership), params: { membership: { role: "member" } }
    assert_redirected_to organization_memberships_url(@org)
    assert_equal "owner", membership.reload.role
  end
end

