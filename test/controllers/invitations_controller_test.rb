require "test_helper"

class InvitationsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @org = organizations(:one)
    sign_in_as(@user)
  end

  test "admin can invite new user" do
    assert_difference -> { @org.invitations.count }, 1 do
      assert_enqueued_emails 1 do
        post organization_invitations_url(@org), params: {
          invitation: { email: "colleague@example.com", role: "member" }
        }
      end
    end

    assert_redirected_to organization_memberships_url(@org)
  end

  test "admin can revoke invitation" do
    invite = invitations(:pending_invite)

    assert_difference -> { @org.invitations.count }, -1 do
      delete organization_invitation_url(@org, invite)
    end

    assert_redirected_to organization_memberships_url(@org)
  end

  test "user can view invitation page" do
    invite = invitations(:pending_invite)
    get invitation_url(invite.token)
    assert_response :success
    assert_select "h2", "You're Invited!"
  end

  test "user can accept invitation" do
    invite = invitations(:pending_invite)
    sign_in_as(users(:two))

    post accept_invitation_url(invite.token)

    assert_redirected_to root_url
    assert @org.member?(users(:two))
    assert invite.reload.accepted?
  end
end

