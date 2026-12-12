class CreateOrganizationsAndMultiTenancy < ActiveRecord::Migration[8.0]
  def change
    create_table :organizations do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.boolean :personal, default: false, null: false

      t.timestamps
    end
    add_index :organizations, :slug, unique: true

    create_table :memberships do |t|
      t.references :user, null: false, foreign_key: true
      t.references :organization, null: false, foreign_key: true
      t.string :role, default: "member", null: false

      t.timestamps
    end
    add_index :memberships, [:user_id, :organization_id], unique: true

    create_table :invitations do |t|
      t.references :organization, null: false, foreign_key: true
      t.references :invited_by, null: false, foreign_key: { to_table: :users }
      t.string :email, null: false
      t.string :role, default: "member", null: false
      t.string :token, null: false
      t.datetime :expires_at, null: false
      t.datetime :accepted_at

      t.timestamps
    end
    add_index :invitations, :token, unique: true
    add_index :invitations, [:organization_id, :email]

    add_reference :posts, :organization, foreign_key: true
  end
end

