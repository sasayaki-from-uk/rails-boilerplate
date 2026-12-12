require "test_helper"

class InvitationTest < ActiveSupport::TestCase
  test "generates secure token and expiration on create" do
    org = organizations(:one)
    inviter = users(:one)

    invite = org.invitations.create!(
      invited_by: inviter,
      email: "invitee@example.com",
      role: "admin"
    )

    assert_not_nil invite.token
    assert invite.pending?
    assert_not invite.expired?
    assert_not invite.accepted?
  end

  test "accepting invitation creates membership and sets accepted_at" do
    invite = invitations(:pending_invite)
    user = User.create!(email_address: "brandnew@example.com", password: "password", password_confirmation: "password")

    assert_difference -> { invite.organization.memberships.count }, 1 do
      result = invite.accept!(user)
      assert result
    end

    invite.reload
    assert invite.accepted?
    assert invite.organization.member?(user)
  end

  test "cannot accept expired invitation" do
    invite = invitations(:expired_invite)
    user = users(:two)

    assert_no_difference -> { invite.organization.memberships.count } do
      result = invite.accept!(user)
      assert_not result
    end
  end
end

