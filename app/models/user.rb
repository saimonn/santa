class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :registerable, :confirmable, :lockable, :timeoutable and :omniauthable
  devise :database_authenticatable, :recoverable,
         :rememberable, :trackable, :validatable

  has_many :assignments
  has_many :assignment_bans
  has_many :ideas
  accepts_nested_attributes_for :assignment_bans, allow_destroy: true
  accepts_nested_attributes_for :ideas, allow_destroy: true

  after_create :create_self_assignment_ban

  has_attached_file :avatar,
    styles: { large: "500x500>", medium: "300x300>", thumb: "100x100>" },
    default_url: "/images/:style/missing.png"
  validates_attachment_content_type :avatar, content_type: /\Aimage\/.*\z/

  private
    def create_self_assignment_ban
      assignment_bans.where(:assigned_to => self).first_or_create
    end
end
