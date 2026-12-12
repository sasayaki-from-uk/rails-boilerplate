require "test_helper"

class OrganizationTest < ActiveSupport::TestCase
  test "valid organization creates with slug" do
    org = Organization.new(name: "New Startup")
    assert org.valid?
    org.save!
    assert_equal "new-startup", org.slug
  end

  test "slug uniqueness is enforced with suffixes" do
    org1 = Organization.create!(name: "Test Group")
    org2 = Organization.create!(name: "Test Group")

    assert_equal "test-group", org1.slug
    assert_equal "test-group-1", org2.slug
  end

  test "identifies owner and admin correctly" do
    org = organizations(:one)
    user_one = users(:one)
    user_two = users(:two)

    assert org.owner?(user_one)
    assert org.admin?(user_one)
    assert org.member?(user_one)

    assert_not org.owner?(user_two)
    assert_not org.admin?(user_two)
    assert org.member?(user_two)
  end

  test "creates personal organization on user signup" do
    user = User.create!(email_address: "alice@company.com", password: "password", password_confirmation: "password")
    assert_equal 1, user.organizations.count
    personal_org = user.personal_organization
    assert_not_nil personal_org
    assert personal_org.personal?
    assert personal_org.owner?(user)
  end
end

