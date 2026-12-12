class Post < ApplicationRecord
  belongs_to :organization

  validates :title, :content, presence: true
end
